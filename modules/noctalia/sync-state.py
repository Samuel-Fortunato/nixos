#!/usr/bin/env python3
"""Merge changes from a GUI snapshot into a writable Git checkout."""

import difflib
import errno
import fcntl
import json
import os
import stat
import subprocess
import sys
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


def validate_target(target):
    if target.is_symlink() or not target.is_file():
        raise ValueError(f"Refusing to overwrite unmanaged file: {target}")


def apply_delta(target, previous, incoming, validate):
    validate_target(target)
    current = target.read_bytes()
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


def pending_path(baseline):
    return baseline.with_name(baseline.name + ".pending.json")


def save_pending(path, previous, incoming):
    data = {"base": previous.decode("utf-8"), "incoming": incoming.decode("utf-8")}
    atomic_write(path, json.dumps(data, ensure_ascii=False).encode("utf-8"))


def sync(target, baseline, incoming, validate):
    # Use the last observed GUI state as the merge base, never Git HEAD.
    if not baseline.exists():
        raise RuntimeError(f"Missing sync baseline: {baseline}; run home-manager switch")
    with baseline.with_name(baseline.name + ".lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        validate_target(target)
        previous = baseline.read_bytes()
        if previous == incoming:
            return

        pending = pending_path(baseline)
        if pending.exists():
            # Activation can reset the GUI baseline. Preserve deferred edits
            # from an earlier baseline until they have been reviewed.
            data = json.loads(pending.read_bytes())
            if data["base"].encode("utf-8") == previous and data["incoming"].encode("utf-8") != incoming:
                save_pending(pending, previous, incoming)
            return
        if os.statvfs(target.parent).f_flag & os.ST_RDONLY:
            save_pending(pending, previous, incoming)
            return
        try:
            apply_delta(target, previous, incoming, validate)
        except OSError as error:
            if error.errno != errno.EROFS:
                raise
            save_pending(pending, previous, incoming)
            return
        atomic_write(baseline, incoming)


def review(action, target, baseline, nix_instantiate):
    pending = pending_path(baseline)
    if not pending.parent.exists():
        return
    with baseline.with_name(baseline.name + ".lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        if not pending.exists():
            return
        data = json.loads(pending.read_bytes())
        if action == "diff":
            sys.stdout.writelines(difflib.unified_diff(
                data["base"].splitlines(keepends=True),
                data["incoming"].splitlines(keepends=True),
                fromfile=f"{target.name} (base)",
                tofile=f"{target.name} (deferred)",
            ))
            return
        if os.statvfs(target.parent).f_flag & os.ST_RDONLY:
            raise RuntimeError("Configuration is locked. The deferred changes were kept.")

        def validate(path):
            if target.suffix == ".nix":
                subprocess.run([nix_instantiate, "--parse", path], check=True,
                               stdout=subprocess.DEVNULL)
            else:
                value = json.loads(path.read_bytes())
                if not isinstance(value, dict) or not isinstance(value.get("profiles"), dict):
                    raise ValueError("Invalid Screen Control profiles")

        # Apply the saved delta to Git while retaining the last observed GUI baseline.
        apply_delta(target, data["base"].encode("utf-8"), data["incoming"].encode("utf-8"), validate)
        pending.unlink()


if __name__ == "__main__":
    action, target, baseline, nix_instantiate = sys.argv[1:]
    if action not in {"diff", "apply"}:
        sys.exit("Usage: noctalia-deferred diff|apply")
    try:
        review(action, Path(target), Path(baseline), nix_instantiate)
    except (OSError, RuntimeError, ValueError, subprocess.SubprocessError) as error:
        sys.exit(f"Noctalia: {error}")
