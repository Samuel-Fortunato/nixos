#!/usr/bin/env python3
"""Reset Noctalia GUI overrides while preserving runtime-only settings."""

import json
import os
import subprocess
import sys
import tempfile
import tomllib
from pathlib import Path


SCREEN_CONTROL = "omerfuyar/screen-control"


def runtime_plugins(config_file, previous, internal, hyprctl):
    declared = tomllib.loads(config_file.read_text(encoding="utf-8"))["plugins"]["enabled"]
    if SCREEN_CONTROL not in declared:
        return None

    try:
        outputs = json.loads(subprocess.check_output(
            [hyprctl, "-j", "monitors", "all"], timeout=3, stderr=subprocess.DEVNULL,
        ))
        if not outputs:
            raise ValueError("No monitors reported")
        external = any(internal not in (output["name"], output.get("model")) for output in outputs)
    except (OSError, ValueError, KeyError, TypeError, subprocess.SubprocessError):
        # Outside a running Hyprland session, retain the last runtime choice.
        # If there is no previous choice, start disabled; the watcher reconciles later.
        external = SCREEN_CONTROL in previous.get("plugins", {}).get("enabled", [])

    return [plugin for plugin in declared if plugin != SCREEN_CONTROL or external]


def restore(settings_file: Path, config_file=None, internal=None, hyprctl=None) -> None:
    settings_file.parent.mkdir(parents=True, exist_ok=True)

    data = (
        tomllib.loads(settings_file.read_text(encoding="utf-8"))
        if settings_file.exists()
        else {}
    )

    wallpaper = data.get("wallpaper", {})
    lines = []

    if config_file is not None:
        plugins = runtime_plugins(config_file, data, internal, hyprctl)
        if plugins is not None:
            # Write the runtime choice atomically with the wallpaper overrides so
            # Noctalia never briefly starts Screen Control on the internal display.
            lines.extend(["[plugins]", f"enabled = {json.dumps(plugins)}", ""])

    def preserve(section: str, entry: dict) -> None:
        if not isinstance(entry, dict):
            return

        path = entry.get("path")
        if isinstance(path, str) and path:
            lines.extend([
                f"[{section}]",
                f"path = {json.dumps(path, ensure_ascii=False)}",
                "",
            ])

    for name in ("default", "last"):
        preserve(f"wallpaper.{name}", wallpaper.get(name))

    for monitor, entry in sorted(wallpaper.get("monitors", {}).items()):
        preserve(f"wallpaper.monitors.{json.dumps(monitor, ensure_ascii=False)}", entry)

    fd, temporary = tempfile.mkstemp(
        prefix=".settings.toml.",
        dir=settings_file.parent,
    )

    try:
        with os.fdopen(fd, "w", encoding="utf-8") as file:
            file.write("\n".join(lines))

        os.chmod(temporary, 0o600)
        os.replace(temporary, settings_file)
    finally:
        if os.path.exists(temporary):
            os.unlink(temporary)


if __name__ == "__main__":
    if len(sys.argv) == 5:
        restore(Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3], sys.argv[4])
    else:
        restore(Path(sys.argv[1]))
