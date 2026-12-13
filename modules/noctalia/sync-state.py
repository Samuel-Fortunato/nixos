#!/usr/bin/env python3
"""Merge changes from a GUI snapshot into a writable Git checkout."""

import os
import stat
import subprocess
import tempfile
from pathlib import Path


def atomic_write(path, content, mode=0o600):
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, name = tempfile.mkstemp(prefix=f".{path.name}.", dir=path.parent)
    try:
        with os.fdopen(fd, "wb") as file:
            file.write(content)
        os.chmod(name, mode)
        os.replace(name, path)
    finally:
        Path(name).unlink(missing_ok=True)


def sync(target, baseline, incoming, validate):
    """Use the last observed GUI state as the merge base, never Git HEAD."""
    if target.is_symlink() or not target.is_file():
        raise ValueError(f"Refusing to overwrite unmanaged file: {target}")
    current = target.read_bytes()
    if not baseline.exists():
        # Activation normally seeds this from the applied configuration.
        raise RuntimeError(f"Missing sync baseline: {baseline}; run home-manager switch")
    previous = baseline.read_bytes()
    if previous == incoming:
        return

    # The source header belongs to the repository, not to the GUI.
    if target.suffix == ".nix":
        header = b"".join(current.splitlines(keepends=True)[:3])
        if len(current.splitlines()) < 3 or not all(line.startswith(b"#") for line in current.splitlines()[:3]):
            raise ValueError(f"Unexpected configuration header in {target}")
        previous = header + b"".join(previous.splitlines(keepends=True)[3:])
        incoming = header + b"".join(incoming.splitlines(keepends=True)[3:])

    if previous == incoming:
        return

    if current == previous:
        merged = incoming
    elif current == incoming:
        merged = current
    else:
        with tempfile.TemporaryDirectory() as directory:
            paths = [Path(directory) / name for name in ("current", "base", "gui")]
            for path, content in zip(paths, (current, previous, incoming)):
                path.write_bytes(content)
            result = subprocess.run(
                ["git", "merge-file", "-p", *map(str, paths)],
                capture_output=True,
            )
            if result.returncode:
                raise RuntimeError(
                    f"GUI changes conflict with manual edits in {target}; "
                    "repository left unchanged"
                )
            merged = result.stdout

    if merged != current:
        with tempfile.NamedTemporaryFile(suffix=target.suffix, dir=target.parent) as tmp:
            tmp.write(merged)
            tmp.flush()
            validate(Path(tmp.name))
        if target.is_symlink() or target.read_bytes() != current:
            raise RuntimeError(f"{target} changed during synchronization")
        atomic_write(target, merged, stat.S_IMODE(target.stat().st_mode))
        print(f"Synced GUI changes to {target}")

    atomic_write(baseline, incoming)
