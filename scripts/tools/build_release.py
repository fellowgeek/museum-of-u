#!/usr/bin/env python3
"""Export and package Museum of U releases using only the Python standard library."""
import argparse
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import plistlib
import re
import shutil
import struct
import subprocess
import sys
import tempfile
from urllib.parse import unquote
import uuid
import zipfile

ROOT = Path(__file__).resolve().parents[2]
RETIRED_GUIDE_ALIASES = {
    'settings.md': 'SETTINGS.md', 'settings_reference.md': 'SETTINGS_REFERENCE.md',
    'bug_capture.md': 'BUG_CAPTURE.md', 'controllers.md': 'CONTROLLERS.md',
}
BUNDLED_MUSIC = ('music1.mp3', 'music2.mp3')
LINK = re.compile(r'(!?)\[([^\]]+)\]\(([^)]+)\)')
RETIRED_PHOTO_DOCS = ('photos/README.md', 'photos/STARTER_ART.json')
EXPORT_KEY_ENV = 'GODOT_SCRIPT_ENCRYPTION_KEY'
EXPORT_KEY_FILE = Path.home() / 'Library/Application Support/Museum of U Release/encryption.key'
TEMPLATE_FILES = {'macos': 'macos.zip', 'windows': 'windows.exe', 'linux': 'linux.x86_64'}
DESKTOP_TARGETS = {
    'macos': ('macOS', 'macOS', 'Museum of U.app'),
    'windows': ('Windows', 'Windows Desktop', 'Museum of U.exe'),
    'linux': ('Linux', 'Linux', 'Museum of U.x86_64'),
}
MACOS_RELEASE_MEMBER = 'macos_template.app/Contents/MacOS/godot_macos_release.universal'


def sha256(path):
    digest = hashlib.sha256()
    with path.open('rb') as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b''):
            digest.update(block)
    return digest.hexdigest()


def write_json(path, value):
    path.write_text(json.dumps(value, indent=2) + '\n')


def check(condition, message):
    if not condition:
        raise RuntimeError(message)


def run_logged(command, log, cwd=ROOT, smoke=False, env=None):
    """Accept only the two known shutdown diagnostics during runtime smoke checks."""
    print(f'Running {log.name}', flush=True)
    with log.open('w') as output:
        try:
            result = subprocess.run(command, cwd=cwd, env=env, stdout=output,
                                    stderr=subprocess.STDOUT, timeout=1800 if not smoke else 120)
        except subprocess.TimeoutExpired as error:
            raise RuntimeError(f'Timed out; see {log}') from error
    text = log.read_text(errors='replace')
    diagnostics = [line.strip() for line in text.splitlines()
                   if re.search(r'\b(?:ERROR|WARNING):|SCRIPT ERROR|Parse Error|Shader Error|Traceback', line)]
    known = []
    unexpected = []
    for line in diagnostics:
        if smoke and re.fullmatch(
                r'(?:WARNING: \d+ ObjectDB instances were leaked at exit \(run with `--verbose` for details\)\.|'
                r'ERROR: \d+ resources still in use at exit \(run with --verbose for details\)\.)', line):
            known.append(line)
        else:
            unexpected.append(line)
    check(result.returncode == 0 and not unexpected,
          f'Command failed or reported unexpected diagnostics; see {log}: {unexpected}')
    return known


def local_target(text):
    target = text.strip('<>')
    if re.match(r'[a-zA-Z][\w+.-]*:', target):
        return None
    name, _, anchor = unquote(target).partition('#')
    return name, anchor


def rewrite_document(text, source, destination, package, root=ROOT):
    root = root.resolve()
    def replace(match):
        parts = local_target(match[3])
        if parts is None:
            return match[0]
        name, anchor = parts
        resolved = (source.parent / name).resolve() if name else source.resolve()
        try:
            relative = resolved.relative_to(root)
        except ValueError as error:
            raise RuntimeError(f'Document link escapes source checkout: {source}: {match[3]}') from error
        # A missing source link is an authoring error, not a source-only reference.
        check(resolved.exists(), f'Missing source document target: {source}: {match[3]}')
        bundled = package / relative
        if not bundled.exists():
            return f'{match[2]} (source checkout: `{relative.as_posix()}`)'
        link = Path(os.path.relpath(bundled, destination.parent)).as_posix()
        if anchor:
            link += '#' + anchor
        return f'{match[1]}[{match[2]}](<{link}>)'
    return LINK.sub(replace, text)


def package_documents(package, platform, settings, root=ROOT):
    shutil.copy2(root / 'configs/defaults.json', package / 'museum.settings.example.json')
    shutil.copy2(settings, package / 'museum.settings.json')
    if platform in ('windows', 'linux'):
        (package / 'configs').mkdir()
        for preset in (root / 'configs').glob('*.json'):
            shutil.copy2(preset, package / 'configs' / preset.name)
        return
    for directory in ('docs', 'configs'):
        shutil.copytree(root / directory, package / directory,
                        ignore=shutil.ignore_patterns('.DS_Store', '*.import', '__pycache__'))
    shutil.copy2(root / 'scripts/settings/settings_schema.gd', package / 'docs/settings_schema.gd')
    readme = root / 'README.md'
    (package / 'README.md').write_text(rewrite_document(readme.read_text(), readme, package / 'README.md', package, root))
    for directory in ('docs', 'configs'):
        for source in (root / directory).rglob('*.md'):
            destination = package / source.relative_to(root)
            destination.write_text(rewrite_document(source.read_text(), source, destination, package, root))


def verify_package(package, root=ROOT):
    links = 0
    for document in package.rglob('*.md'):
        for match in LINK.finditer(document.read_text()):
            parts = local_target(match[3])
            if parts is None:
                continue
            name, _ = parts
            target = (document.parent / name).resolve()
            check(target.is_relative_to(package.resolve()), f'Package link escapes release: {document}: {name}')
            check(target.exists(), f'Broken packaged link: {document}: {name}')
            links += 1
    for source in (root / 'configs').glob('*.json'):
        json.loads(source.read_text())
        check(source.read_bytes() == (package / 'configs' / source.name).read_bytes(),
              f'Preset mismatch: {source.name}')
    check((root / 'configs/defaults.json').read_bytes() ==
          (package / 'museum.settings.example.json').read_bytes(), 'Defaults reference mismatch')
    json.loads((package / 'museum.settings.json').read_text())
    return links


def verify_windows(executable):
    with executable.open('rb') as stream:
        check(stream.read(2) == b'MZ', 'Missing Windows executable signature')
        stream.seek(0x3c)
        stream.seek(struct.unpack('<I', stream.read(4))[0])
        check(stream.read(4) == b'PE\0\0', 'Missing PE signature')
        check(stream.read(2) == b'\x64\x86', 'Windows executable is not x86-64')
        stream.seek(18, 1)
        check(stream.read(2) == b'\x0b\x02', 'Windows executable is not PE32+')


def installed_support_files(build):
    """Recognize distributed support without removing a visitor's custom files."""
    manifest = build / 'BUILD_INFO.json'
    if not manifest.is_file() or manifest.is_symlink():
        return set()
    data = json.loads(manifest.read_text())
    if 'managed_support' in data:
        return {name for name, digest in data['managed_support'].items()
                if (build / name).is_file() and not (build / name).is_symlink()
                and sha256(build / name) == digest}

    # Early museum releases accumulated support from several source revisions.
    revision = data.get('commit', '')
    if not re.fullmatch(r'[0-9a-f]{40}', revision):
        return set()
    # Markdown links were rewritten in those releases. Recover path ownership
    # from Git, including multiple copies of the same file (such as .gdignore).
    documents = subprocess.run(['git', 'log', '--format=', '--name-only', revision, '--', 'docs'],
                               cwd=ROOT, text=True, capture_output=True)
    known = {name for name in documents.stdout.splitlines() if name.startswith('docs/')}
    historic_files = subprocess.run(['git', 'rev-list', '--objects', revision, '--', 'configs', *RETIRED_PHOTO_DOCS],
                                    cwd=ROOT, text=True, capture_output=True)
    for row in historic_files.stdout.splitlines():
        blob_id, _, name = row.partition(' ')
        path = build / name
        if name and path.is_file() and not path.is_symlink():
            contents = path.read_bytes()
            git_blob = b'blob ' + str(len(contents)).encode() + bytes(1) + contents
            if hashlib.sha1(git_blob).hexdigest() == blob_id:
                known.add(name)
    return known


def supported_settings(values, schema):
    result = {}
    for key, value in values.items():
        if key in schema:
            if isinstance(value, dict) and isinstance(schema[key], dict):
                value = supported_settings(value, schema[key])
            result[key] = value
    return result


def promote(replacements, build, run):
    """Prepare merged support folders, then swap managed entries with rollback on failure."""
    build.mkdir(parents=True, exist_ok=True)
    check(not build.is_symlink(), 'Refusing promotion into a symlinked build directory')
    prepared = run / 'promotion'
    backup = run / 'rollback'
    prepared.mkdir()
    backup.mkdir()
    replacements = dict(replacements)
    # The running app owns album initialization. Updates leave portable libraries in place.
    for library in ('photos', 'Photos'):
        replacements.pop(library, None)
    legacy_settings = build / 'backrooms.settings.json'
    migrating_settings = 'museum.settings.json' in replacements and legacy_settings.is_file() and not (build / 'museum.settings.json').exists()
    if migrating_settings:
        check(not legacy_settings.is_symlink(), 'Refusing symlinked legacy settings')
        original = json.loads(legacy_settings.read_text())
        check(isinstance(original, dict), 'Legacy settings must be an object')
        if original.get('schema_version', 1) in (1, 2):
            defaults = json.loads((ROOT / 'configs/defaults.json').read_text())
            defaults['display']['resolution'] = 'native'  # The example inherits this per platform.
            current = supported_settings(original, defaults)
            if original.get('schema_version', 1) == 1 and isinstance(original.get('diagnostics'), dict):
                for flag in ('toggle_enabled', 'visible'):
                    old = 'sound_triggers_' + flag
                    if old in original['diagnostics']:
                        current.setdefault('diagnostics', {})['overlay_' + flag] = original['diagnostics'][old]
            current['schema_version'] = defaults['schema_version']
            write_json(prepared / 'museum.settings.json', current)
        else:
            shutil.copy2(legacy_settings, prepared / 'museum.settings.json')
    previous_support = installed_support_files(build)
    for name, source in replacements.items():
        target = build / name
        check(not target.is_symlink(), f'Refusing to replace symlink: {target}')
        if name == 'museum.settings.json' and migrating_settings:
            continue
        if source.is_dir():
            # Preserve extra presets/docs, including any user-created files.
            if target.is_dir() and name in ('docs', 'configs'):
                shutil.copytree(target, prepared / name, symlinks=True)
                # Refuse nested symlinks before overlaying managed files.
                check(not any(p.is_symlink() for p in (prepared / name).rglob('*')),
                      f'Refusing to overlay symlinked support files: {target}')
                for old in sorted((prepared / name).rglob('*'), reverse=True):
                    relative = old.relative_to(prepared)
                    if old.is_dir():
                        if not any(old.iterdir()):
                            old.rmdir()
                    elif str(relative) in previous_support and not (source / old.relative_to(prepared / name)).exists():
                        old.unlink()
                shutil.copytree(source, prepared / name, dirs_exist_ok=True)
            else:
                shutil.copytree(source, prepared / name, symlinks=True)
        else:
            shutil.copy2(source, prepared / name)
    retired = [old for old, new in (
        ('Photo Museum.app', 'Museum of U.app'),
        ('Photo Museum-Windows-x64.zip', 'Museum of U-Windows-x64.zip'),
        ('Photo Museum-Windows-x64.zip.sha256', 'Museum of U-Windows-x64.zip.sha256'),
        ('backrooms.settings.example.json', 'museum.settings.example.json'),
        ('Backrooms.app', 'Museum of U.app'),
        ('Backrooms-Windows-x64.zip', 'Museum of U-Windows-x64.zip'),
        ('Backrooms-Windows-x64.zip.sha256', 'Museum of U-Windows-x64.zip.sha256'),
    ) if new in replacements and (build / old).exists()]
    if 'Museum of U.app' in replacements and not (build / 'photos').is_symlink():
        retired.extend(name for name in RETIRED_PHOTO_DOCS if name in previous_support)
    if 'Museum of U.app' in replacements:
        for guide, alias in RETIRED_GUIDE_ALIASES.items():
            target = build / alias
            source = ROOT / 'docs' / guide
            if target.is_file() and not target.is_symlink():
                original = rewrite_document(source.read_text(), source, target, build, ROOT)
                if target.read_text(errors='replace') == original:
                    retired.append(alias)
        for name in BUNDLED_MUSIC:
            target = build / name
            track = ROOT / 'assets/audio/music' / name
            if target.is_file() and not target.is_symlink() and sha256(target) == sha256(track):
                retired.append(name)
    if migrating_settings:
        retired.append(legacy_settings.name)
    for name in retired:
        check(not (build / name).is_symlink(), f'Refusing legacy runtime symlink: {name}')
    swapped = []
    try:
        for name in retired:
            (backup / name).parent.mkdir(parents=True, exist_ok=True)
            os.replace(build / name, backup / name)
            swapped.append((name, True))
        for name in replacements:
            target = build / name
            existed = target.exists()
            if existed:
                os.replace(target, backup / name)
            swapped.append((name, existed))
            os.replace(prepared / name, target)
    except BaseException:
        for name, existed in reversed(swapped):
            target = build / name
            if target.is_dir():
                shutil.rmtree(target)
            else:
                target.unlink(missing_ok=True)
            if existed:
                os.replace(backup / name, target)
        raise
    print(f'Promoted built releases; rollback copies: {backup}', flush=True)


def find_godot(value):
    found = shutil.which(value)
    check(found is not None, f'Godot executable not found: {value}; use --godot or GODOT_BIN')
    return str(Path(found).resolve())


def encrypted_export_environment(platforms):
    key = os.environ.get(EXPORT_KEY_ENV)
    if key is None and EXPORT_KEY_FILE.is_file():
        key = EXPORT_KEY_FILE.read_text().strip()
    check(key is not None and re.fullmatch(r'[0-9a-fA-F]{64}', key) and int(key, 16),
          f'Provide a nonzero 256-bit hex key via {EXPORT_KEY_ENV} or {EXPORT_KEY_FILE}.')
    key_bytes = bytes.fromhex(key)
    for platform in platforms:
        template = ROOT / 'third_party_assets/export_templates' / TEMPLATE_FILES[platform]
        check(template.is_file(), f'Missing encrypted {platform} release template: {template}')
        if platform == 'macos':
            with zipfile.ZipFile(template) as archive:
                check(MACOS_RELEASE_MEMBER in archive.namelist(),
                      'The macOS template must contain a Universal 2 release binary.')
                # Each architecture has its own copy of Godot's 32-byte runtime key.
                match = archive.read(MACOS_RELEASE_MEMBER).count(key_bytes) >= 2
        else:
            match = key_bytes in template.read_bytes()
        check(match, f'The {platform} release template does not contain the configured key.')
    return dict(os.environ, **{EXPORT_KEY_ENV: key.lower()})


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('platform', choices=(*DESKTOP_TARGETS, 'all'))
    parser.add_argument('--godot', default=os.environ.get('GODOT_BIN') or (
        '/Applications/Godot.app/Contents/MacOS/Godot' if sys.platform == 'darwin' else 'godot'))
    parser.add_argument('--settings', type=Path, default=ROOT / 'configs/balanced.json',
                        help='Startup JSON for new packages (default: configs/balanced.json)')
    parser.add_argument('--promote', action='store_true', help='Promote built output into build/')
    parser.add_argument('--verify', action='store_true', help='Opt in to post-build package and startup verification')
    args = parser.parse_args(argv)
    check(args.platform not in ('macos', 'all') or sys.platform == 'darwin',
          'macOS exports require a macOS host; choose windows or linux on other hosts')
    native_host = {'macos': 'darwin', 'windows': 'win32', 'linux': 'linux'}
    check(not args.verify or native_host.get(args.platform) == sys.platform,
          'Startup verification requires a single native target.')
    settings = args.settings.resolve()
    check(settings.is_file(), f'Settings file not found: {settings}')
    check(isinstance(json.loads(settings.read_text()), dict), 'Startup settings must be a JSON object')
    godot = find_godot(args.godot)
    version = subprocess.check_output([godot, '--version'], text=True).strip()
    check(version.startswith('4.7.'), f'Expected Godot 4.7.x with matching export templates; got {version}')
    platforms = tuple(DESKTOP_TARGETS) if args.platform == 'all' else (args.platform,)
    export_environment = encrypted_export_environment(platforms)
    stage = ROOT / 'captures/releases'
    stage.mkdir(parents=True, exist_ok=True)
    run = Path(tempfile.mkdtemp(prefix=datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%SZ-'), dir=stage))
    print(f'Staging: {run}', flush=True)
    revision = subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip()
    dirty = bool(subprocess.check_output(['git', 'status', '--porcelain'], cwd=ROOT, text=True))
    run_logged([godot, '--headless', '--path', str(ROOT), '--editor', '--quit-after', '100'], run / 'import.log')
    replacements = {}
    for platform in platforms:
        label, preset, executable_name = DESKTOP_TARGETS[platform]
        package = run / f'Museum of U-{label}'
        package.mkdir()
        artifact = package / executable_name
        run_logged([godot, '--headless', '--path', str(ROOT), '--export-release', preset, str(artifact)],
                   run / f'{platform}-export.log', env=export_environment)
        if platform == 'linux':
            artifact.chmod(0o755)
        package_documents(package, platform, settings)
        pack = artifact.with_suffix('.pck')
        known, links = [], None
        manifest = {'generation_id': None, 'resolved_seed': None}
        if args.verify:
            if platform == 'macos':
                with (artifact / 'Contents/Info.plist').open('rb') as stream:
                    executable = artifact / 'Contents/MacOS' / plistlib.load(stream)['CFBundleExecutable']
                check(executable.is_file() and os.access(executable, os.X_OK), 'Missing executable macOS bundle')
                command = [str(executable)]
            else:
                if platform == 'windows':
                    verify_windows(artifact)
                pack = artifact.with_suffix('.pck')
                check(pack.is_file() and pack.stat().st_size > 0, f'Missing {label} resource pack')
                command = [str(artifact)]
            report = run / f'{platform}-settings.json'
            known = run_logged([*command, '--headless', '--quit-after', '120', '--',
                                '--world-settings', str(package / 'museum.settings.json'),
                                '--settings-report', 'user://release-build-' + uuid.uuid4().hex + '.json'],
                               run / f'{platform}-smoke.log', cwd=package, smoke=True)
            report_match = re.search(r'^SETTINGS manifest=(.+)$',
                                     (run / f'{platform}-smoke.log').read_text(), re.MULTILINE)
            check(report_match is not None, 'Startup did not emit a settings manifest')
            emitted_report = Path(report_match[1].strip())
            shutil.copy2(emitted_report, report)
            emitted_report.unlink()
            manifest = json.loads(report.read_text())
            check(not manifest['warnings'], f'Startup settings warnings: {manifest["warnings"]}')
            check(Path(manifest['source']).resolve() == package / 'museum.settings.json',
                  'Smoke test did not load the packaged settings')
            links = verify_package(package)
        payloads = [p for p in artifact.rglob('*') if p.is_file()] if platform == 'macos' else [artifact, pack]
        write_json(package / 'BUILD_INFO.json', {
            'platform': platform, 'commit': revision, 'dirty_checkout': dirty, 'godot': version,
            'built_at_utc': datetime.now(timezone.utc).isoformat(), 'startup_settings_sha256': sha256(settings),
            'resource_pack_encrypted': True,
            'verification': f'native {preset} headless startup' if args.verify else 'not run; user playtest pending',
            'graphics_and_controllers_tested': False, 'known_shutdown_diagnostics': known,
            'generation_id': manifest['generation_id'], 'resolved_seed': manifest['resolved_seed'],
            'packaged_file_links_checked': links,
            'managed_support': {p.relative_to(package).as_posix(): sha256(p)
                                for p in [*(package / 'docs').rglob('*'), *(package / 'configs').rglob('*')]
                                if p.is_file()},
            'runtime_sha256': {p.relative_to(package).as_posix(): sha256(p) for p in payloads},
        })
        if platform != 'macos':
            archive = run / f'Museum of U-{label}-x64.zip'
            with zipfile.ZipFile(archive, 'w', zipfile.ZIP_DEFLATED, compresslevel=6) as output:
                for path in sorted(package.rglob('*')):
                    if path.is_file():
                        output.write(path, path.relative_to(run))
            if args.verify:
                with zipfile.ZipFile(archive) as output:
                    check(output.testzip() is None, 'ZIP integrity check failed')
            archive.with_suffix('.zip.sha256').write_text(sha256(archive) + '  ' + archive.name + '\n')
            replacements[archive.name] = archive
        else:
            replacements.update({p.name: p for p in package.iterdir()})
        print(f'Built {platform}; post-build verification {"completed" if args.verify else "left to user"}; logs under {run}', flush=True)
    if args.promote:
        # Existing active settings and player data are never replacement targets.
        if (ROOT / 'build/museum.settings.json').exists():
            replacements.pop('museum.settings.json', None)
        promote(replacements, ROOT / 'build', run)
    print(f'Complete. {"Promoted to build/." if args.promote else "Staged only; build/ unchanged."} Output: {run}')


if __name__ == '__main__':
    try:
        main()
    except (RuntimeError, OSError, ValueError, KeyError, subprocess.SubprocessError, zipfile.BadZipFile) as error:
        print(f'Build failed: {error}', file=sys.stderr)
        sys.exit(1)
