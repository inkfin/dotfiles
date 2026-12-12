"""Unit tests for dot_local/scripts/executable_claude-bash-guard."""

from __future__ import annotations

import importlib.machinery
import importlib.util
import json
import subprocess
import sys
import unittest
from pathlib import Path

SCRIPT_PATH = (
    Path(__file__).resolve().parents[2]
    / "dot_local"
    / "scripts"
    / "executable_claude-bash-guard"
)


def load_guard():
    loader = importlib.machinery.SourceFileLoader("claude_bash_guard", str(SCRIPT_PATH))
    spec = importlib.util.spec_from_loader("claude_bash_guard", loader)
    assert spec is not None
    mod = importlib.util.module_from_spec(spec)
    loader.exec_module(mod)
    return mod


guard = load_guard()
TEST_HOME = "/data/home/finkzhang"


class TestBashGuard(unittest.TestCase):
    def assertBlocked(self, cmd: str) -> None:
        reason = guard.check_command(cmd, home_dir=TEST_HOME)
        self.assertIsNotNone(reason, f"Expected BLOCKED, but allowed: {cmd}")

    def assertAllowed(self, cmd: str) -> None:
        reason = guard.check_command(cmd, home_dir=TEST_HOME)
        self.assertIsNone(reason, f"Expected ALLOWED, but blocked ({reason}): {cmd}")

    def test_dangerous_rm_variants_blocked(self) -> None:
        cases = [
            "rm -rf /",
            "rm -fr /",
            "rm -r -f /",
            "rm -f -r /",
            "rm --recursive --force /",
            "rm -rf /*",
            "rm -rf ///",
            "rm -rf --no-preserve-root /",
            "rm -rf / tmp",
            "rm -rf tmp /",
            "rm -rf ~",
            "rm -fr ~/",
            "rm -rf ~/*",
            "rm -rf $HOME",
            "rm -rf ${HOME}",
            "rm -rf $HOME/*",
            "rm -rf ${HOME}/*",
            'rm -rf "$HOME"',
            f"rm -rf {TEST_HOME}",
            f"rm -rf {TEST_HOME}/",
            f"rm -rf {TEST_HOME}/*",
            "rm -rf /etc",
            "rm -rf /etc/*",
            "rm -rf /usr/",
            "sudo rm -fr /",
            "/bin/rm -rf /",
            "FOO=1 rm -rf ~",
            "ls && rm -rf /",
            "echo $(rm -rf ~)",
            "bash -c 'rm -fr /'",
            "sh -lc 'rm -rf $HOME'",
        ]
        for cmd in cases:
            with self.subTest(cmd=cmd):
                self.assertBlocked(cmd)

    def test_normal_rm_allowed(self) -> None:
        cases = [
            "rm -rf /data/home/finkzhang/.config/services",
            "rm -rf /data/home/finkzhang/.local/share/chezmoi/dot_config/services",
            "mv a b && rm -rf /data/home/finkzhang/.config/services",
            "rm -rf /tmp/build-cache",
            "rm -rf ~/tmp/foo",
            "rm -rf $HOME/.cache/foo",
            "rm -rf ${HOME}/Downloads/old",
            "rm -rf ./dist",
            "rm -rf /opt/my-app/tmp",
            "rm -rf /var/tmp/test",
            "rm /etc/hosts",  # non-recursive
            "echo 'rm -rf /'",
        ]
        for cmd in cases:
            with self.subTest(cmd=cmd):
                self.assertAllowed(cmd)

    def test_other_destructive_commands(self) -> None:
        self.assertBlocked("mkfs.ext4 /dev/sda1")
        self.assertBlocked("dd if=/dev/zero of=/dev/sda")
        self.assertAllowed("dd if=/dev/zero of=/dev/null bs=1M count=1")
        self.assertBlocked("chmod -R 777 /")
        self.assertAllowed("chmod -R 755 /tmp/demo")
        self.assertBlocked("shutdown -h now")
        self.assertBlocked("git push --force origin main")
        self.assertBlocked("git -C /repo push -f origin master")
        self.assertAllowed("git push --force origin feat/my-branch")
        self.assertAllowed("git push origin main")

    def test_cli_exit_codes(self) -> None:
        blocked_payload = json.dumps({"tool_name": "Bash", "tool_input": {"command": "rm -fr /"}})
        res = subprocess.run(
            [sys.executable, "-I", str(SCRIPT_PATH)],
            input=blocked_payload,
            text=True,
            capture_output=True,
        )
        self.assertEqual(res.returncode, 2)
        self.assertIn("claude-bash-guard", res.stderr)

        allowed_payload = json.dumps(
            {"tool_name": "Bash", "tool_input": {"command": "rm -rf /tmp/safe-dir"}}
        )
        res = subprocess.run(
            [sys.executable, "-I", str(SCRIPT_PATH)],
            input=allowed_payload,
            text=True,
            capture_output=True,
        )
        self.assertEqual(res.returncode, 0)


if __name__ == "__main__":
    unittest.main()
