"""Read the existing Noctalia GTK export and stream only validated colours."""
import json
import os
import re
import select
import struct
import sys
from pathlib import Path

PALETTE = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config") / "gtk-3.0/noctalia-live.css"
ROLES = {
    "surface": "window_bg_color",
    "text": "window_fg_color",
    "panel": "headerbar_bg_color",
    "accent": "accent_bg_color",
    "onAccent": "accent_fg_color",
    "error": "error_bg_color",
}

def read_palette(path=PALETTE):
    try:
        css = path.read_text()
    except OSError:
        return None
    colors = dict(re.findall(r"^@define-color\s+(\w+)\s+(#[0-9a-fA-F]{6})\s*;", css, re.M))
    if not all(name in colors for name in ROLES.values()):
        return None
    return {role: colors[name].lower() for role, name in ROLES.items()}

def send(message):
    data = json.dumps(message, separators=(",", ":")).encode()
    sys.stdout.buffer.write(struct.pack("=I", len(data)) + data)
    sys.stdout.buffer.flush()

def main():
    previous = None
    while True:
        palette = read_palette()
        if palette is not None and palette != previous:
            send(palette)
            previous = palette
        # Chrome closes stdin on disconnect. Ignore all incoming bytes;
        # the host exposes no command execution or arbitrary file access.
        readable, _, _ = select.select([sys.stdin.fileno()], [], [], 1.0)
        if readable and not os.read(sys.stdin.fileno(), 4096):
            return

if __name__ == "__main__":
    try:
        main()
    except BrokenPipeError:
        pass
