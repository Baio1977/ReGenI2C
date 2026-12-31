import os
import pathlib
import re
import subprocess
import tempfile
import textwrap
import unittest


ROOT = pathlib.Path(__file__).resolve().parents[1]


class UpdaterTests(unittest.TestCase):
    def run_update(self, fail_staged_move):
        source = (ROOT / "GenI2C" / "AppDelegate.swift").read_text()
        match = re.search(r'let script = """\n(.*?)\n\s*"""', source, re.S)
        self.assertIsNotNone(match)
        script = textwrap.dedent(match.group(1)).replace("/usr/bin/osascript", "osascript")
        with tempfile.TemporaryDirectory(prefix="geni2c-updater-test-") as temp:
            root = pathlib.Path(temp)
            commands = root / "bin"
            commands.mkdir()
            for name in ("open", "osascript"):
                command = commands / name
                command.write_text("#!/bin/sh\nexit 0\n")
                command.chmod(0o755)
            move = commands / "mv"
            move.write_text(
                '#!/bin/sh\n'
                'if [ "$FAIL_STAGE" = 1 ] && [ "$1" = "$STAGED" ]; then exit 1; fi\n'
                'exec /bin/mv "$@"\n'
            )
            move.chmod(0o755)
            current, staged, backup = (root / name for name in ("current", "staged", "backup"))
            current.mkdir()
            staged.mkdir()
            (current / "version").write_text("old")
            (staged / "version").write_text("new")
            env = dict(os.environ, PATH=str(commands) + os.pathsep + os.environ["PATH"],
                       FAIL_STAGE="1" if fail_staged_move else "0", STAGED=str(staged))
            result = subprocess.run(
                ["/bin/sh", "-c", script, "geni2c-updater", "99999999",
                 str(staged), str(current), str(backup)],
                env=env, capture_output=True, text=True, timeout=10,
            )
            if fail_staged_move:
                self.assertNotEqual(result.returncode, 0)
                self.assertEqual((current / "version").read_text(), "old")
                self.assertTrue(staged.exists())
            else:
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertEqual((current / "version").read_text(), "new")
                self.assertEqual((backup / "version").read_text(), "old")

    def test_success_keeps_backup(self):
        self.run_update(False)

    def test_failed_install_restores_original(self):
        self.run_update(True)


if __name__ == "__main__":
    unittest.main()
