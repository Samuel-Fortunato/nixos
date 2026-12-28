"""Regression tests for resolution-independent widget synchronization."""
import copy
import errno
import json
import os
import subprocess
import tempfile
from types import SimpleNamespace
from pathlib import Path
import runpy
import unittest
from unittest.mock import patch

exporter = runpy.run_path(str(Path(__file__).with_name("export-settings.py")))
normalize = exporter["normalize_widget_geometry"]


def snapshot(width=3840.0, height=2160.0, x=1920.0, y=1723.2):
    widget = dict(
        type="login_box", output="HDMI-A-2", cx=x, cy=y,
        placement_width=width, placement_height=height,
        box_width=720.0, box_height=196.0, rotation=0.0,
        settings={"background_opacity": 0.88},
    )
    return {
        section: {"widget": {"example": copy.deepcopy(widget)}}
        for section in ("desktop_widgets", "lockscreen_widgets")
    }


class GeometryTests(unittest.TestCase):
    def setUp(self):
        self.previous = snapshot()

    def test_resolution_changes(self):
        for width, height in ((1920, 1080), (2560, 1440),
                              (1920, 1200), (1080, 1920), (1600, 900)):
            with self.subTest(width=width, height=height):
                current = snapshot(width, height, width / 2, height * 1723.2 / 2160)
                normalize(current, self.previous)
                self.assertEqual(current, self.previous)

    def test_rounding_noise(self):
        current = snapshot(1920, 1080, 960.0001, 861.5999)
        normalize(current, self.previous)
        self.assertEqual(current, self.previous)

    def test_actual_move(self):
        current = snapshot(1920, 1080, 900, 850)
        normalize(current, self.previous)
        widget = current["lockscreen_widgets"]["widget"]["example"]
        self.assertAlmostEqual(widget["cx"], 1800)
        self.assertAlmostEqual(widget["cy"], 1700)
        self.assertEqual((widget["placement_width"], widget["placement_height"]), (3840, 2160))

    def test_widget_size_rotation_and_appearance(self):
        current = snapshot(1920, 1080, 960, 861.6)
        widget = current["desktop_widgets"]["widget"]["example"]
        widget.update(box_width=800.0, box_height=240.0, rotation=90.0)
        widget["settings"]["background_opacity"] = 0.5
        normalize(current, self.previous)
        self.assertEqual((widget["cx"], widget["cy"]), (1920, 1723.2))
        self.assertEqual((widget["box_width"], widget["box_height"], widget["rotation"]), (800, 240, 90))
        self.assertEqual(widget["settings"]["background_opacity"], 0.5)

    def test_output_move_new_widget_and_invalid_dimensions(self):
        current = snapshot(1920, 1080, 960, 861.6)
        widgets = current["desktop_widgets"]["widget"]
        widgets["new"] = copy.deepcopy(widgets["example"])
        widgets["example"]["output"] = "DP-1"
        current["lockscreen_widgets"]["widget"]["example"]["placement_width"] = 0
        expected = copy.deepcopy(current)
        normalize(current, self.previous)
        self.assertEqual(current, expected)

    def test_normalization_does_not_mutate_baseline(self):
        reference = copy.deepcopy(self.previous)
        normalize(snapshot(1920, 1080, 960, 861.6), self.previous)
        self.assertEqual(self.previous, reference)


class LockedExportTests(unittest.TestCase):
    def test_locked_checkout_defers_snapshot(self):
        # Model a read-only checkout without touching the actual lock or repository.
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            repo = root / "repo"
            repo.mkdir()
            target = repo / "config.nix"
            baseline = root / "config.nix"
            source = root / "settings.toml"
            previous = b"# first\n# second\n# third\n{}\n"
            target.write_bytes(previous)
            baseline.write_bytes(previous)
            source.write_text("[theme]\nmode = \"dark\"\n")
            real_mkstemp = tempfile.mkstemp
            real_statvfs = os.statvfs

            def checked_mkstemp(*args, **kwargs):
                if kwargs.get("dir") is not None and Path(kwargs["dir"]) == repo:
                    raise OSError(errno.EROFS, "Read-only file system")
                return real_mkstemp(*args, **kwargs)

            def locked_statvfs(path):
                if Path(path) == repo:
                    return SimpleNamespace(f_flag=os.ST_RDONLY)
                return real_statvfs(path)

            def command(args, **kwargs):
                if args[:3] == ["noctalia", "config", "export"]:
                    return subprocess.CompletedProcess(args, 0, stdout=source.read_text())
                if "--eval" in args:
                    return subprocess.CompletedProcess(args, 0, stdout="{}")
                return subprocess.CompletedProcess(args, 0)

            helper = Path(__file__).with_name("sync-state.py")
            with patch.object(tempfile, "mkstemp", side_effect=checked_mkstemp), \
                    patch.object(os, "statvfs", side_effect=locked_statvfs), \
                    patch.object(subprocess, "run", side_effect=command):
                exporter["main"](source, target, "Internal", baseline, helper)

            self.assertEqual(target.read_bytes(), previous)
            self.assertEqual(baseline.read_bytes(), previous)
            pending = json.loads(baseline.with_name("config.nix.pending.json").read_text())
            self.assertEqual(pending["base"], previous.decode())
            self.assertIn('"mode" = "dark"', pending["incoming"])


if __name__ == "__main__":
    unittest.main()
