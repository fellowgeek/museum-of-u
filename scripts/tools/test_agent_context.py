"""Guard focused lookup and catalog drift detection without running the game."""

from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

import agent_context as context


class AgentContextTests(unittest.TestCase):
    def cli(self, *args, cwd=None):
        return subprocess.run(
            [sys.executable, str(context.ROOT / "scripts/tools/agent_context.py"), *args],
            cwd=cwd, capture_output=True, text=True, check=False,
        )

    def test_topics_are_isolated_and_work_outside_checkout(self):
        topics = context.sections((context.ROOT / context.CATALOG).read_text())
        self.assertEqual(self.cli(cwd="/").returncode, 0)
        for topic, body in topics.items():
            with self.subTest(topic=topic):
                result = self.cli(topic, cwd="/")
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertIn(body, result.stdout)
                for other in topics.keys() - {topic}:
                    self.assertNotIn(topics[other], result.stdout)

    def test_exact_lookup_uses_owner_not_cross_reference(self):
        result = self.cli("--test", "test_bug_capture.gd")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertTrue(result.stdout.startswith("Topic: diagnostics\n"))
        self.assertNotIn("test_museum_assets.gd", result.stdout)

    def test_unknown_and_conflicting_arguments_fail(self):
        for args in [("unknown",), ("--test", "test_unknown.gd"),
                     ("--test", "../test_bug_capture.gd"),
                     ("props", "--check"), ("--test", "test_settings.gd", "--check")]:
            with self.subTest(args=args):
                self.assertEqual(self.cli(*args).returncode, 2)

    def test_repository_catalog_is_complete(self):
        errors, _, count = context.check(context.ROOT, context.ROOT / context.CATALOG)
        self.assertEqual(errors, [])
        self.assertGreater(count, 0)

    def test_detects_drift_in_temporary_fixture(self):
        captures = context.ROOT / "captures"
        captures.mkdir(exist_ok=True)
        with tempfile.TemporaryDirectory(prefix="agent-context-check-", dir=captures) as temp:
            root = Path(temp)
            (root / "scripts/tools").mkdir(parents=True)
            (root / "docs").mkdir()
            test = root / "scripts/tools/test_example.gd"
            test.touch()
            guide = root / "docs/guide.md"
            guide.write_text("# Guide\n\n## Setup\n")
            catalog = root / context.CATALOG
            valid = ("# Catalog\n\n## example\nDescription.\n"
                     "| [test_example.gd](../scripts/tools/test_example.gd) | H | Check. |\n"
                     "[Setup](guide.md#setup)\n")
            catalog.write_text(valid)
            self.assertEqual(context.check(root, catalog)[0], [])
            extra = root / "scripts/tools/test_new.py"
            extra.touch()
            self.assertIn("Uncataloged test: test_new.py", context.check(root, catalog)[0])
            extra.unlink()
            test.unlink()
            self.assertIn("Stale test: test_example.gd", context.check(root, catalog)[0])
            test.touch()
            for bad, expected in [
                (valid.replace("#setup", "#missing"), "Missing heading:"),
                (valid.replace("guide.md", "absent.md"), "Missing path:"),
                (valid + "[Duplicate](../scripts/tools/test_example.gd)\n", "Duplicate test owner:"),
                (valid + "\n## example\nDuplicate topic.\n", "Topic headings must"),
                (valid + "\n## empty\n", "Empty topic:"),
            ]:
                with self.subTest(expected=expected):
                    catalog.write_text(bad)
                    self.assertTrue(any(e.startswith(expected) for e in context.check(root, catalog)[0]))


if __name__ == "__main__":
    unittest.main()
