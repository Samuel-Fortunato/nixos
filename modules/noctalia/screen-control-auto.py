#!/usr/bin/env python3
"""Keep Screen Control active only when an external output is connected."""

import json
import os
import socket
import subprocess
import sys
import time
import tomllib
from pathlib import Path

PLUGIN = "omerfuyar/screen-control"


def enabled(path, fallback=()):
    if not path.exists():
        return fallback
    return tomllib.loads(path.read_text()).get("plugins", {}).get("enabled", fallback)


def reconcile(config, state, internal):
    declared = enabled(config)
    actual = enabled(state, declared)
    outputs = json.loads(subprocess.check_output(["hyprctl", "-j", "monitors", "all"]))
    if not outputs:
        return
    wanted = PLUGIN in declared and any(internal not in (output["name"], output.get("model")) for output in outputs)
    if wanted != (PLUGIN in actual):
        action = "enable" if wanted else "disable"
        subprocess.run(["noctalia", "msg", "plugins", action, PLUGIN], check=True)
        print(f"Screen Control: {action}", flush=True)


def main():
    config, state, internal = Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3]
    path = Path(os.environ["XDG_RUNTIME_DIR"]) / "hypr" / os.environ["HYPRLAND_INSTANCE_SIGNATURE"] / ".socket2.sock"
    with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as events:
        events.connect(str(path))
        events.settimeout(15)
        pending = b""
        refresh = True
        next_check = 0
        while True:
            if refresh or time.monotonic() >= next_check:
                try:
                    reconcile(config, state, internal)
                except (OSError, ValueError, subprocess.SubprocessError) as exc:
                    print(f"Screen Control reconciliation: {exc}", flush=True)
                refresh = False
                next_check = time.monotonic() + 15
            try:
                chunk = events.recv(65536)
                if not chunk:
                    return
                pending += chunk
                lines = pending.split(b"\n")
                pending = lines.pop()
                if any(line.startswith((b"monitoradded", b"monitorremoved", b"configreloaded")) for line in lines):
                    time.sleep(0.25)
                    refresh = True
            except socket.timeout:
                refresh = True


if __name__ == "__main__":
    main()
