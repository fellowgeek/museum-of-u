#!/usr/bin/env python3
"""Print task-specific context without opening runtime or test implementations."""

import argparse
from collections import Counter
from pathlib import Path
import re
import sys
from urllib.parse import unquote

ROOT = Path(__file__).resolve().parents[2]
CATALOG = Path("docs/agent_catalog.md")
TEST_NAME = re.compile(r"\btest_[a-z0-9_]+\.(?:gd|py)\b")
LINK = re.compile(r"\[[^\]]*\]\(([^)\s]+)\)")


def sections(text):
    """Only level-two headings define routable topics."""
    parts = re.split(r"^## ([a-z][a-z0-9-]*)\s*$", text, flags=re.MULTILINE)
    return {parts[i]: parts[i + 1].strip() for i in range(1, len(parts), 2)}


def heading_ids(text):
    counts = Counter()
    ids = set()
    for heading in re.findall(r"^#{1,6} (.+)$", text, re.MULTILINE):
        slug = re.sub(r"[^\w\s-]", "", heading.lower()).replace(" ", "-")
        number = counts[slug]
        counts[slug] += 1
        ids.add(f"{slug}-{number}" if number else slug)
    return ids


def check(root, catalog):
    """Check catalog structure and paths; never import or execute listed tests."""
    text = catalog.read_text()
    errors = []
    titles = re.findall(r"^## (.+)$", text, re.MULTILINE)
    topics = sections(text)
    if not titles or len(titles) != len(topics):
        errors.append("Topic headings must be unique lowercase identifiers.")
    for topic, body in topics.items():
        if not body:
            errors.append(f"Empty topic: {topic}")
    # Count link targets, not repeated labels or prose mentions.
    links = LINK.findall(text)
    listed = Counter(Path(url.split("#")[0]).name for url in links
                     if TEST_NAME.fullmatch(Path(url.split("#")[0]).name))
    actual = {p.name for p in (root / "scripts/tools").glob("test_*")
              if p.suffix in (".gd", ".py")}
    for name in sorted(actual - listed.keys()):
        errors.append(f"Uncataloged test: {name}")
    for name in sorted(listed.keys() - actual):
        errors.append(f"Stale test: {name}")
    for name, count in sorted(listed.items()):
        if count > 1:
            errors.append(f"Duplicate test owner: {name}")
    for url in links:
        if "://" in url or url.startswith("mailto:"):
            continue
        path, _, anchor = unquote(url).partition("#")
        target = (catalog.parent / path).resolve() if path else catalog
        if not target.exists():
            errors.append(f"Missing path: {url}")
        elif anchor and target.suffix == ".md":
            if anchor not in heading_ids(target.read_text()):
                errors.append(f"Missing heading: {url}")
    return errors, len(topics), len(actual)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("topic", nargs="?", help="Topic from the list printed with no arguments")
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--test", help="Exact test filename; print its catalog row only")
    group.add_argument("--check", action="store_true", help="Check catalog drift and local links")
    args = parser.parse_args()
    if args.topic and (args.test or args.check):
        parser.error("Select a topic, --test, or --check, not a combination.")
    catalog = ROOT / CATALOG
    topics = sections(catalog.read_text())
    if args.check:
        errors, topic_count, test_count = check(ROOT, catalog)
        if errors:
            print("\n".join(errors), file=sys.stderr)
            return 1
        print(f"Catalog OK: {topic_count} topics, {test_count} tests; paths and headings resolve.")
    elif args.test:
        name = args.test
        if not TEST_NAME.fullmatch(name):
            parser.error("--test requires an exact test_*.gd or test_*.py filename.")
        for topic, body in topics.items():
            for line in body.splitlines():
                if any(Path(url.split("#")[0]).name == name for url in LINK.findall(line)):
                    print(f"Topic: {topic}\n{line}")
                    print(f"Setup and related checks: python3 scripts/tools/agent_context.py {topic}")
                    return 0
        parser.error(f"Unknown test: {name}")
    elif args.topic:
        if args.topic not in topics:
            parser.error(f"Unknown topic {args.topic!r}; run without arguments to list topics.")
        print(f"# {args.topic}\n\n{topics[args.topic]}")
        print("\nSelect checks for the changed behavior; this is not a mandatory suite.")
        print("H=headless assertions; G=source GPU; A=real audio; D=diagnostic; P=Python.")
        print("Links are relative to docs/agent_catalog.md. Policy: docs/testing.md.")
        print("GDScript: /Applications/Godot.app/Contents/MacOS/Godot --headless -s scripts/tools/<test>.gd")
        print("Read special invocation notes before running; source GPU checks remain required for visuals.")
    else:
        print("Choose one topic: python3 scripts/tools/agent_context.py <topic>\n")
        for topic, body in topics.items():
            print(f"{topic:14} {body.splitlines()[0]}")
        print("\nOne test: --test test_name.gd | Catalog maintenance: --check")
    return 0


if __name__ == "__main__":
    sys.exit(main())
