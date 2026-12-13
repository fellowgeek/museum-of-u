#!/usr/bin/env python3
"""Prune recognized obsolete release payloads; dry-run by default. Never touches build/."""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[2]
RUN = re.compile(r'^\d{8}T\d{6}Z-[A-Za-z0-9_-]+$')
FILES = {
    'Museum of U.x86_64', 'Museum of U-Linux-x64.zip', 'Museum of U-Linux-x64.zip.sha256',
    'Museum of U.exe', 'Museum of U.pck', 'Museum of U-Windows-x64.zip', 'Museum of U-Windows-x64.zip.sha256',
    'Photo Museum.exe', 'Photo Museum.pck', 'Photo Museum-Windows-x64.zip', 'Photo Museum-Windows-x64.zip.sha256',
    'Backrooms.exe', 'Backrooms.pck', 'BackroomsVRLab.exe', 'BackroomsVRLab.pck',
    'Backrooms-Windows-x64.zip', 'Backrooms-Windows-x64.zip.sha256', 'Backrooms-VR-Lab-Windows-x64.zip',
}
PROTECTED = {'saves', 'screenshots', 'bug-reports', 'museum.settings.json', 'backrooms.settings.json', '.gdignore'}


def plan(root=ROOT, keep=0):
    if keep < 0:
        raise ValueError('Retention count must be nonnegative')
    base = root / 'captures/releases'
    if (root / 'captures').is_symlink() or base.is_symlink():
        raise ValueError('Refusing symlinked capture/release directory')
    if not base.exists():
        return [], []
    runs = sorted((p for p in base.iterdir() if RUN.fullmatch(p.name) and p.is_dir()
                   and not p.is_symlink()), reverse=True)
    tracked = set(subprocess.check_output(['git', 'ls-files', '-z'], cwd=root).decode().split('\0'))
    candidates = []
    for run in runs[keep:]:
        for folder, dirs, files in os.walk(run, followlinks=False):
            parent = Path(folder)
            dirs[:] = [d for d in dirs if not (parent / d).is_symlink() and d.lower() not in PROTECTED]
            payloads = [parent / name for name in files if name in FILES]
            for bundle in ('Backrooms.app', 'Photo Museum.app', 'Museum of U.app'):
                if bundle in dirs:
                    payloads.append(parent / bundle)
                    dirs.remove(bundle)
            for path in payloads:
                entries = [path, *path.rglob('*')] if path.is_dir() else [path]
                if any(p.is_symlink() or p.name.lower() in PROTECTED for p in entries):
                    continue
                relative = path.relative_to(root).as_posix()
                if any(t == relative or t.startswith(relative + '/') for t in tracked):
                    continue
                # Require every selected file to be ignored, including bundle contents.
                names = [str(p.relative_to(root)) for p in entries if p.is_file()]
                if not names:
                    continue
                result = subprocess.run(['git', 'check-ignore', '--stdin', '-z'], cwd=root,
                                        input=('\0'.join(names) + '\0').encode(), capture_output=True)
                ignored = set(result.stdout.decode().rstrip('\0').split('\0'))
                if result.returncode not in (0, 1) or not set(names).issubset(ignored):
                    continue
                candidates.append({'path': relative, 'bytes': sum(p.stat().st_size for p in entries if p.is_file())})
    return candidates, [p.relative_to(root).as_posix() for p in runs[:keep]]


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true', help='Delete the previewed class of obsolete payloads')
    parser.add_argument('--keep', type=int, default=0, help='Newest staged release runs to retain (default 0; build/ is always preserved)')
    args = parser.parse_args(argv)
    candidates, retained = plan(ROOT, keep=args.keep)
    manifest = {'applied': args.apply, 'retained_runs': retained, 'payloads': candidates,
                'bytes': sum(p['bytes'] for p in candidates)}
    # Retain the manifest before mutations; never prune complete evidence directories.
    if args.apply:
        destination = ROOT / 'captures/release-cleanup'
        if destination.is_symlink():
            raise ValueError('Refusing symlinked manifest directory')
        destination.mkdir(exist_ok=True)
        from datetime import datetime, timezone
        output = destination / (datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%S%fZ') + '.json')
        output.write_text(json.dumps(manifest, indent=2) + '\n')
        for entry in candidates:
            path = ROOT / entry['path']
            if path.is_dir():
                shutil.rmtree(path)
            else:
                path.unlink()
    print(json.dumps(manifest, indent=2))


if __name__ == '__main__':
    main()
