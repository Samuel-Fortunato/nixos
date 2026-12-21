"""Run inside a private user/mount namespace; never mount the real checkout."""

import datetime as dt
import errno
import importlib.util
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

from controller import Checkout, Controller, parse_window, window_end

SYNC = Path(__file__).parent.parent / "noctalia" / "sync-state.py"
spec = importlib.util.spec_from_file_location("sync_state", SYNC)
sync_state = importlib.util.module_from_spec(spec)
spec.loader.exec_module(sync_state)


class LockTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.directory = Path(self.temp.name) / "checkout"
        self.directory.mkdir()
        self.target = self.directory / "layouts.json"
        self.original = b'{"profiles": {"a": 1}}\n'
        self.target.write_bytes(self.original)
        (self.directory.parent / "checkout.home-manager").symlink_to(self.directory)
        self.checkout = Checkout(self.directory, shutil.which("mount"))
        self.checkout.set_readonly(True)
        self.addCleanup(subprocess.run, ["umount", self.directory], check=True)

        self.now = dt.datetime(2026, 12, 20, 20, 0).timestamp()
        self.elapsed = 100
        self.notices = []
        self.control = Controller(
            self.checkout, [parse_window("20:00-23:30")],
            self.notices.append, lambda: self.now, lambda: self.elapsed,
        )

    def advance(self, seconds):
        self.now += seconds
        self.elapsed += seconds
        self.control.tick()

    def test_timing_and_warning_delivery(self):
        self.assertFalse(self.control.request("unlock 91m")[0])
        self.assertTrue(self.control.request("unlock 90m")[0])
        self.assertFalse(self.control.request("unlock 30m")[0])
        self.advance(239)
        with self.assertRaises(OSError) as error:
            (self.directory.parent / "checkout.home-manager" / "layouts.json").write_text("blocked")
        self.assertEqual(error.exception.errno, errno.EROFS)
        self.advance(1)
        self.assertTrue(self.control.request("status")[0])
        self.target.write_bytes(self.original)
        self.advance(80 * 60)
        self.assertIn("Faltam 10 min", self.notices[-1])
        self.advance(5 * 60)
        self.assertIn("Faltam 5 min", self.notices[-1])
        self.advance(5 * 60)
        self.assertIn("Sessão terminada", self.notices[-1])
        self.assertIn("ro", self.checkout.inspect())

    def test_cancellation_and_restart(self):
        self.assertTrue(self.control.request("unlock 20m")[0])
        self.assertTrue(self.control.request("lock")[0])
        self.advance(240)
        self.assertIn("ro", self.checkout.inspect())
        self.control.request("unlock 20m")
        self.advance(240)
        self.assertIn("rw", self.checkout.inspect())
        # ExecStartPre uses this path on every service start.
        self.checkout.set_readonly(True)
        self.assertIn("ro", self.checkout.inspect())

    def test_write_handle_prevents_lock_and_is_retried(self):
        self.control.request("unlock 1m")
        self.advance(240)
        with self.target.open("ab"):
            self.advance(60)
            self.assertFalse(self.control.request("status")[0])
            self.assertIn("rw", self.checkout.inspect())
        self.advance(2)
        self.assertIn("ro", self.checkout.inspect())
        self.assertIn("Bloqueio reposto", self.notices[-1])

    def test_session_must_fit_in_one_window(self):
        self.advance(2 * 3600 + 1)
        self.assertFalse(self.control.request("unlock 90m")[0])
        self.assertTrue(self.control.request("unlock 30m")[0])
        self.now += 85 * 60
        self.advance(240)
        self.assertIsNone(self.control.active)
        self.assertIn("ro", self.checkout.inspect())
        self.assertIsNotNone(window_end([parse_window("23:00-24:00")], self.now, 0))
        for bad in ["24:00-24:00", "22:00-20:00", "23:00-24:09"]:
            with self.assertRaises(ValueError):
                parse_window(bad)

    def test_daily_window_opens_at_nine_and_closes_at_eleven(self):
        self.control.windows = [parse_window("09:00-23:00")]
        self.now = dt.datetime(2026, 12, 20, 8, 59, 59).timestamp()
        self.assertFalse(self.control.request("unlock 90m")[0])
        self.advance(1)
        self.assertTrue(self.control.request("unlock 90m")[0])
        self.control.request("lock")

        self.now = dt.datetime(2026, 12, 20, 22, 54).timestamp()
        self.assertFalse(self.control.request("unlock 3m")[0])
        self.assertTrue(self.control.request("unlock 2m")[0])
        self.advance(240)
        self.assertIn("rw", self.checkout.inspect())
        self.advance(119)
        self.assertIn("rw", self.checkout.inspect())
        self.advance(1)
        self.assertIn("ro", self.checkout.inspect())
        self.assertFalse(self.control.request("unlock 1m")[0])

    def test_noctalia_defers_until_explicit_apply(self):
        baseline = self.directory.parent / "layouts.json"
        baseline.write_bytes(self.original)
        pending = b'{"profiles": {"a": 2}}\n'
        sync_state.sync(self.target, baseline, pending, lambda _: None)
        self.assertTrue(sync_state.pending_path(baseline).is_file())
        self.assertEqual(self.target.read_bytes(), self.original)
        with self.assertRaisesRegex(RuntimeError, "locked"):
            sync_state.review("apply", self.target, baseline, "unused")
        self.checkout.set_readonly(False)
        sync_state.sync(self.target, baseline, pending, lambda _: None)
        self.assertEqual(self.target.read_bytes(), self.original)
        sync_state.review("apply", self.target, baseline, "unused")
        self.assertEqual(self.target.read_bytes(), pending)
        self.assertFalse(sync_state.pending_path(baseline).exists())
        self.assertEqual(baseline.read_bytes(), self.original)


if __name__ == "__main__":
    if os.getuid() != 0:
        raise SystemExit("Run with unshare --user --map-root-user --mount --propagation private.")
    unittest.main()
