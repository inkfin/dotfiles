import runpy
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch

SCRIPT = Path(__file__).resolve().parents[2] / "dot_local/scripts/executable_project-skill-copy"
module = runpy.run_path(str(SCRIPT))
install = module["install"]


class CopyTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.home = Path(temp.name) / "user home"
        self.root = Path(temp.name) / "游戏 project"
        self.root.mkdir()
        self.name = "blender-image-to-3d"
        self.src = self.home / ".agents/skills" / self.name
        self.src.mkdir(parents=True)
        (self.src / "SKILL.md").write_bytes(b"original")
        (self.src / "LICENSE").write_bytes(b"license")
        self.codex = self.root / ".agents/skills" / self.name
        self.claude = self.root / ".claude/skills" / self.name

    def test_portable_copies(self):
        install(self.home, self.root, self.name, "both")
        for dest in (self.codex, self.claude):
            self.assertFalse(dest.is_symlink())
            self.assertEqual((dest / "LICENSE").read_bytes(), b"license")
        (self.src / "SKILL.md").write_bytes(b"changed")
        self.assertEqual((self.codex / "SKILL.md").read_bytes(), b"original")

    def test_preserve_second_client(self):
        install(self.home, self.root, self.name, "claude")
        (self.claude / "SKILL.md").write_bytes(b"custom")
        with self.assertRaises(ValueError):
            install(self.home, self.root, self.name, "both")
        self.assertFalse(self.codex.exists())
        self.assertEqual((self.claude / "SKILL.md").read_bytes(), b"custom")

    def test_windows_reparse_point(self):
        info = SimpleNamespace(st_mode=0o040755, st_file_attributes=0x400)
        with patch.object(Path, "lstat", return_value=info), self.assertRaises(ValueError):
            module["check_path"](self.root)

    def test_parent_link(self):
        try:
            (self.root / ".claude").symlink_to(self.home, target_is_directory=True)
        except OSError:
            self.skipTest("Directory symlinks unavailable")
        with self.assertRaises(ValueError):
            install(self.home, self.root, self.name, "both")
        self.assertFalse(self.codex.exists())
