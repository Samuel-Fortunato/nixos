#!/usr/bin/env python3
"""Restore and synchronize Screen Control's persistent monitor profiles."""

import json
import os
import runpy
import subprocess
import sys
import tempfile
from pathlib import Path


def read(path):
    data = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(data, dict) or not isinstance(data.get("profiles"), dict):
        raise ValueError(f"Invalid Screen Control profiles in {path}")
    return data


def snapshot(data):
    # Workspace-rule history and unconfirmed changes belong to the running plugin.
    return {"profiles": data["profiles"], "ruled": {}}


def write(path, data, mode=0o600):
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, temporary = tempfile.mkstemp(prefix=f".{path.name}.", dir=path.parent)
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as file:
            json.dump(data, file, ensure_ascii=False, indent=2, sort_keys=True)
            file.write("\n")
        os.chmod(temporary, mode)
        os.replace(temporary, path)
    finally:
        if os.path.exists(temporary):
            os.unlink(temporary)


def restore(source, target, systemctl):
    desired = snapshot(read(source))
    current = read(target) if target.exists() else None
    if current is not None and current["profiles"] == desired["profiles"]:
        return

    service = [systemctl, "--user"]
    active = subprocess.run(
        [*service, "is-active", "--quiet", "noctalia.service"],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    ).returncode == 0

    # Screen Control reads layouts only on startup and can otherwise overwrite them.
    if active:
        subprocess.run([*service, "stop", "noctalia.service"], check=True)
    try:
        current = read(target) if target.exists() else {}
        # Keep the plugin's history of workspace rules it has overridden.
        desired["ruled"] = current.get("ruled", {})
        write(target, desired)
    finally:
        if active:
            subprocess.run([*service, "start", "noctalia.service"], check=True)


def export(source, target, baseline, helper):
    if not source.exists():
        return
    data = read(source)
    if data.get("unkept"):
        return
    desired = snapshot(data)
    incoming = (json.dumps(desired, ensure_ascii=False, indent=2, sort_keys=True) + "\n").encode()
    runpy.run_path(str(helper))["sync"](target, baseline, incoming, read)


if __name__ == "__main__":
    action, source, target, *extra = sys.argv[1:]
    if action == "restore":
        restore(Path(source), Path(target), extra[0])
    elif action == "export":
        export(Path(source), Path(target), Path(extra[0]), Path(extra[1]))
    else:
        raise ValueError(f"Unknown action: {action}")
