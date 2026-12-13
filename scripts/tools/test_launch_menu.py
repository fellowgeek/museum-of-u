"""Launcher regression checks; never execute a game package."""
import contextlib
import importlib.util
import io
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch

spec = importlib.util.spec_from_file_location('launcher', Path(__file__).with_name('launch_menu.py'))
launcher = importlib.util.module_from_spec(spec)
spec.loader.exec_module(launcher)


class LauncherTests(unittest.TestCase):
    def run_menu(self, args, inputs=()):
        with patch.object(launcher, 'engine', return_value=(['/stub engine'], 'stub')), patch.object(launcher.os, 'execv') as execute, patch('builtins.input', side_effect=inputs), contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
            status = launcher.main(args)
            return status, execute

    def test_menu_and_forwarded_arguments(self):
        _, execute = self.run_menu([], ['1'])
        self.assertIn(str(launcher.ROOT / 'configs/balanced.json'), execute.call_args.args[1])
        _, execute = self.run_menu(['--preset', 'balanced', '--seed', '0000', '--', '--photos', '/my album'])
        self.assertEqual(execute.call_args.args[1][-4:], ['--photos', '/my album', '--seed', '0'])
        for _, _, preset, _ in launcher.PLAY:
            self.assertTrue((launcher.ROOT / 'configs' / (preset + '.json')).is_file())

    def test_cancel(self):
        for inputs in (['999', 'q'], [EOFError()], [KeyboardInterrupt()]):
            status, execute = self.run_menu([], inputs)
            self.assertEqual(status, 0)
            execute.assert_not_called()

    def test_seed_bounds(self):
        for value in ('-2147483648', '2147483647', '0'):
            self.assertEqual(launcher.seed(value), value)
        for value in ('2147483648', '-2147483649', '1.0', '+2', '9' * 5000, '１２'):
            with self.assertRaises(launcher.argparse.ArgumentTypeError):
                launcher.seed(value)

    def test_invalid_preset(self):
        for name in ('../defaults', 'does-not-exist'):
            status, execute = self.run_menu(['--preset', name])
            self.assertEqual(status, 1)
            execute.assert_not_called()

    def test_engine_preference_and_source(self):
        with tempfile.TemporaryDirectory(prefix='launcher space ') as tmp:
            root = Path(tmp)
            app = root / 'build/Museum of U.app/Contents/MacOS/Museum of U'
            app.parent.mkdir(parents=True)
            app.write_text('stub')
            app.chmod(0o755)
            with patch.object(launcher, 'ROOT', root), patch.dict(launcher.os.environ, {'GODOT_BIN': '/custom godot'}), patch.object(launcher.shutil, 'which', return_value='/custom godot'):
                self.assertEqual(launcher.engine()[0], [str(app)])
                self.assertEqual(launcher.engine(True)[0], ['/custom godot', '--path', str(root)])
                app.unlink()
                self.assertEqual(launcher.engine()[0][0], '/custom godot')
            with patch.object(launcher.os, 'access', return_value=False), patch.object(launcher.shutil, 'which', return_value=None):
                with self.assertRaises(ValueError):
                    launcher.engine(True)

    def test_shell_from_other_directory(self):
        result = subprocess.run(['bash', str(launcher.ROOT / 'launch.sh'), '--list'], cwd='/tmp', capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('balanced', result.stdout)
        self.assertNotIn('\033', result.stdout)


if __name__ == '__main__':
    unittest.main()
