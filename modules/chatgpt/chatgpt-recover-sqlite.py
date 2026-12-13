"""Recover ChatGPT's hot SQLite rollback journal before a cold launch."""
import contextlib
import fcntl
import os
from pathlib import Path
import shutil
import sqlite3
import sys
import tempfile


def app_is_running():
    for process in Path("/proc").iterdir():
        if not process.name.isdecimal():
            continue
        try:
            if process.stat().st_uid == os.getuid():
                if (process / "comm").read_text().strip().lower() in {
                    "chatgpt", "codex"
                }:
                    return True
        except (FileNotFoundError, ProcessLookupError, PermissionError):
            continue
    return False


def query(database, mode, sql):
    with contextlib.closing(sqlite3.connect(
        database.as_uri() + "?mode=" + mode, uri=True, timeout=1
    )) as connection:
        return connection.execute(sql).fetchall()


def recover(database):
    journal = database.with_name(database.name + "-journal")
    if not journal.is_file() or app_is_running():
        return
    if not database.is_file() or database.is_symlink() or journal.is_symlink():
        raise RuntimeError("unexpected database or journal path")

    # Serialize recovery attempts made by concurrent launcher invocations.
    lock = database.parent / ".chatgpt-sqlite-recovery.lock"
    with os.fdopen(os.open(lock, os.O_CREAT | os.O_RDWR | os.O_NOFOLLOW, 0o600), "r+") as handle:
        fcntl.flock(handle, fcntl.LOCK_EX)
        if not journal.is_file() or app_is_running():
            return
        try:
            query(database, "ro", "PRAGMA schema_version")
            return  # A journal file alone does not mean recovery is needed.
        except sqlite3.Error as error:
            if error.sqlite_errorcode != sqlite3.SQLITE_READONLY_ROLLBACK:
                raise

        if app_is_running():
            return
        backup = Path(tempfile.mkdtemp(
            prefix="chatgpt-sqlite-recovery-", dir=database.parent
        ))
        for source in (database, journal):
            destination = backup / source.name
            shutil.copyfile(source, destination)
            destination.chmod(0o600)

        if app_is_running():
            return
        # SQLite performs the rollback itself; never remove a journal manually.
        if query(database, "rw", "PRAGMA integrity_check") != [("ok",)]:
            raise RuntimeError(f"database integrity check failed; backup: {backup}")
        if query(database, "ro", "PRAGMA integrity_check") != [("ok",)]:
            raise RuntimeError(f"read-only verification failed; backup: {backup}")
        print(f"ChatGPT: recovered SQLite rollback; backup: {backup}", file=sys.stderr)


if __name__ == "__main__":
    try:
        codex_home = Path(os.environ.get("CODEX_HOME") or Path.home() / ".codex")
        recover(codex_home.absolute() / ".codex-global-state.sqlite")
    except (OSError, sqlite3.Error, RuntimeError) as error:
        # Preserve normal application startup and surface unexpected errors.
        print(f"ChatGPT: SQLite recovery failed: {error}", file=sys.stderr)
        sys.exit(1)
