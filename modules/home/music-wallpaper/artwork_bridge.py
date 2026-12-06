#!/usr/bin/env python3
"""Chrome native messaging host; accept only public artwork URLs."""
import json
import os
import struct
import sys
import tempfile
import time
from pathlib import Path
from urllib.parse import urlsplit


def valid_url(value):
    if not isinstance(value, str) or len(value) > 4096:
        return False
    try:
        url = urlsplit(value)
        host = url.hostname or ""
        return (url.scheme == "https" and not url.username and not url.password
                and url.port in (None, 443)
                and (host.endswith(".googleusercontent.com")
                     or host.endswith(".ggpht.com")
                     or host in {"i.ytimg.com", "img.youtube.com"}))
    except ValueError:
        return False


def write_message(message):
    if not isinstance(message, dict):
        return False
    title, artist, urls = (message.get(k) for k in ("title", "artist", "urls"))
    if not isinstance(title, str) or not title or len(title) > 1024:
        return False
    if not isinstance(artist, str) or len(artist) > 1024 or not isinstance(urls, list):
        return False
    urls = list(dict.fromkeys(url for url in urls[:30] if valid_url(url)))
    if not urls:
        return False
    runtime = Path(os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}"))
    directory = runtime / "noctalia-music-wallpaper"
    directory.mkdir(mode=0o700, parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(mode="w", dir=directory, delete=False) as handle:
        json.dump({"title": title, "artist": artist, "urls": urls, "time": time.time()}, handle)
        temporary = Path(handle.name)
    temporary.replace(directory / "youtube-artwork.json")
    return True


def main():
    source, output = sys.stdin.buffer, sys.stdout.buffer
    while header := source.read(4):
        if len(header) != 4:
            return
        size, = struct.unpack("=I", header)
        if size > 65536:
            return
        try:
            ok = write_message(json.loads(source.read(size)))
        except (OSError, ValueError, TypeError):
            ok = False
        response = json.dumps({"ok": ok}).encode()
        output.write(struct.pack("=I", len(response)) + response)
        output.flush()


if __name__ == "__main__":
    main()
