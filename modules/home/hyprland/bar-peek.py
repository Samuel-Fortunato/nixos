"""Reconcile Noctalia bar visibility from Hyprland's ordered state snapshots."""
import fcntl
import json
import os
from pathlib import Path
import subprocess
import time

RUNTIME = Path(os.environ["XDG_RUNTIME_DIR"])
DISPLAY = os.environ["WAYLAND_DISPLAY"]
BASE = RUNTIME / f"noctalia-bar-peek-v2-{DISPLAY}"
REQUEST = Path(f"{BASE}.request")
STATE = Path(f"{BASE}.json")
SOCKET = RUNTIME / f"noctalia-{DISPLAY}.sock"
ANIMATION = 0.22  # Noctalia's normal slide animation is 200 ms.


def msg(*args):
    return subprocess.run(
        ["noctalia", "msg", *args], check=True, capture_output=True,
        text=True, timeout=2,
    ).stdout


def status():
    return json.loads(msg("status"))


def request():
    lines = REQUEST.read_text().splitlines()
    mode, held, pending, action, token = lines[0].split()
    monitors = {name: flag == "1" for name, flag in
                (line.split() for line in lines[1:])}
    return mode, held == "1", pending == "1", action, token, monitors


def sync():
    mode, held, pending, action, token, monitors = request()
    sock = SOCKET.stat()
    identity = f"{sock.st_dev}:{sock.st_ino}"
    try:
        data = json.loads(STATE.read_text())
    except (OSError, ValueError):
        data = {}
    if data.get("socket") != identity:
        data = {"socket": identity, "panel_token": "-", "monitors": {}}

    def save():
        tmp = STATE.with_suffix(".tmp")
        tmp.write_text(json.dumps(data))
        tmp.replace(STATE)

    panel = status()
    open_request = action == "open" and token != data["panel_token"]
    if action == "close" and token != data["panel_token"]:
        msg("panel-close", "control-center")
        data["panel_token"] = token
        save()
        panel = status()

    keep_revealed = held or pending or panel["panelOpen"] or open_request
    bars = data["monitors"]
    for removed in bars.keys() - monitors.keys():
        del bars[removed]

    # Noctalia may recreate a bar surface on configuration reload while
    # keeping its IPC socket alive. A new surface starts visible with its
    # configured reservation enabled; do not inherit stale runtime toggles.
    layers = json.loads(subprocess.check_output(
        ["hyprctl", "-j", "layers"], text=True, timeout=2))
    surfaces = {
        name: (surface["address"], level)
        for name, output in layers.items()
        for level, group in output["levels"].items()
        for surface in group if surface["namespace"] == "noctalia-bar-default"
    }

    for name, fullscreen in monitors.items():
        if name not in surfaces:
            bars.pop(name, None)
            continue
        address, level = surfaces[name]
        suppressed = mode == "hidden" or fullscreen
        want_shown = not suppressed or keep_revealed
        if name not in bars or bars[name].get("surface") not in (None, address):
            bars[name] = {
                "shown": True, "reserved": True,
                "changed": 0.0,
            }
        bar = bars[name]
        bar["surface"] = address
        bar["layer"] = "overlay" if level == "3" else "auto"
        save()

        def set_value(key, value, *args):
            if bar[key] == value:
                return
            msg(*args, "default", name)
            bar[key] = value
            if key == "shown":
                bar["changed"] = time.monotonic()
            save()

        # Keep the layer stable even across fullscreen entry. Otherwise the
        # compositor can stop presenting the top layer before the slide
        # finishes, and the next promotion exposes its stale frame.
        set_value("layer", "overlay", "bar-layer-set", "overlay")
        if not want_shown:
            set_value("shown", False, "bar-hide")
        set_value("reserved", not suppressed, "bar-reserve-toggle")
        if want_shown:
            set_value("shown", True, "bar-show")

    if open_request:
        # Attach only after the actual reveal animation has settled.
        remaining = max((ANIMATION - (time.monotonic() - b["changed"])
                         for b in bars.values() if b["shown"]), default=0.0)
        time.sleep(max(0.0, remaining))
        if request()[4] == token:
            msg("panel-open", "control-center")
            data["panel_token"] = token
    save()


if __name__ == "__main__":
    try:
        with Path(f"{BASE}.lock").open("a") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)
            sync()
    except (FileNotFoundError, subprocess.TimeoutExpired):
        pass  # Shell startup/restart is retried on the next layer event.
    except (subprocess.CalledProcessError, ValueError, OSError) as exc:
        print(f"noctalia-bar-peek: {exc}", file=__import__("sys").stderr)
        raise SystemExit(1)
