"""Release safety regression tests. Run: python3 -m unittest discover -s scripts/tools -p test_build_release.py."""
import importlib.util
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
import clean_release_payloads as cleanup
import subprocess
import contextlib
import io

SPEC = importlib.util.spec_from_file_location('build_release', Path(__file__).with_name('build_release.py'))
build = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(build)


class ReleaseSafetyTests(unittest.TestCase):
    def test_museum_credits_include_the_distributed_assets_and_artists(self):
        notice = (build.ROOT / 'assets/ui/museum-contributors.txt').read_text()
        for manifest in (build.ROOT / 'docs/assets/museum').glob('*.json'):
            for asset in json.loads(manifest.read_text()).get('assets', []):
                if (build.ROOT / asset['runtime_path']).is_file():
                    with self.subTest(asset=asset['name']):
                        self.assertIn(asset['name'], notice)
                        for artist in asset['authors']:
                            self.assertIn(artist.strip(), notice)

    def test_promotion_leaves_the_portable_library_in_place(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            installed = root / 'build'
            incoming = root / 'incoming/photos'
            (installed / 'photos').mkdir(parents=True)
            incoming.mkdir(parents=True)
            (installed / 'photos/personal.jpg').write_bytes(b'private')
            (installed / 'photos/starter.png').write_bytes(b'user edit')
            (incoming / 'starter.png').write_bytes(b'default')
            (incoming / 'album').mkdir()
            (incoming / 'album/new.png').write_bytes(b'new starter')
            (installed / 'photos/album').mkdir()
            (installed / 'photos/album/mine.jpg').write_bytes(b'mine')
            (root / 'run').mkdir()
            build.promote({'photos': incoming}, installed, root / 'run')
            self.assertEqual((installed / 'photos/personal.jpg').read_bytes(), b'private')
            self.assertEqual((installed / 'photos/starter.png').read_bytes(), b'user edit')
            self.assertFalse((installed / 'photos/album/new.png').exists())
            self.assertEqual((installed / 'photos/album/mine.jpg').read_bytes(), b'mine')

    def test_fresh_package_has_no_external_photo_or_music_dependency(self):
        originals = [p for p in (build.ROOT / 'sample').rglob('*')
                     if p.suffix.lower() in ('.jpg', '.jpeg', '.png', '.webp')]
        self.assertTrue(originals)
        for original in originals:
            self.assertIn('importer="keep"', Path(str(original) + '.import').read_text(), original.name)
        for name in ('music1.mp3', 'music2.mp3'):
            track = build.ROOT / 'assets/audio/music' / name
            self.assertGreater(track.stat().st_size, 0)
            self.assertIn('importer="mp3"', Path(str(track) + '.import').read_text())
        with tempfile.TemporaryDirectory() as folder:
            package = Path(folder)
            build.package_documents(package, 'macos', build.ROOT / 'configs/defaults.json')
            self.assertFalse((package / 'photos').exists())
            self.assertFalse((package / 'sample').exists())
            self.assertFalse(list(package.glob('*.mp3')))
            self.assertEqual([path.name for path in package.glob('*.md')], ['README.md'])
            self.assertTrue((package / 'docs/controllers.md').is_file())
            self.assertGreater(build.verify_package(package), 0)

    def test_cleanup_defaults_to_no_staged_payloads_and_preserves_evidence(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            subprocess.run(['git', 'init', '-q', str(root)], check=True)
            (root / '.gitignore').write_text('captures/\n')
            runs = []
            for day in (1, 2, 3):
                run = root / f'captures/releases/202610{day:02}T000000Z-test'
                run.mkdir(parents=True)
                (run / 'Backrooms.pck').write_bytes(b'runtime')
                (run / 'evidence.png').write_bytes(b'image')
                (run / 'export.log').write_text('log')
                runs.append(run)
            app = runs[0] / 'Backrooms.app'
            (app / 'saves').mkdir(parents=True)
            (app / 'saves/save.json').write_text('player')
            (runs[0] / 'Backrooms.exe').symlink_to(runs[2] / 'Backrooms.pck')
            tracked = runs[0] / 'BackroomsVRLab.pck'
            tracked.write_bytes(b'tracked')
            subprocess.run(['git', 'add', '-f', str(tracked)], cwd=root, check=True)
            current = root / 'build/Backrooms.pck'
            current.parent.mkdir()
            current.write_bytes(b'current')
            found, retained = cleanup.plan(root, keep=2)
            self.assertEqual([p['path'] for p in found], [str((runs[0] / 'Backrooms.pck').relative_to(root))])
            self.assertEqual(len(retained), 2)
            with self.assertRaises(ValueError):
                cleanup.plan(root, keep=-1)
            found, retained = cleanup.plan(root)
            self.assertEqual(len(found), 3)
            self.assertEqual(retained, [])
            self.assertEqual(len(cleanup.plan(root, keep=1)[0]), 2)
            with patch.object(cleanup, 'ROOT', root), contextlib.redirect_stdout(io.StringIO()):
                cleanup.main(['--apply'])
            self.assertFalse((runs[0] / 'Backrooms.pck').exists())
            self.assertTrue((runs[0] / 'evidence.png').exists())
            self.assertTrue((runs[0] / 'export.log').exists())
            self.assertTrue((app / 'saves/save.json').exists())
            self.assertTrue(tracked.exists())
            self.assertFalse((runs[2] / 'Backrooms.pck').exists())
            self.assertEqual(current.read_bytes(), b'current')
            self.assertEqual(len(list((root / 'captures/release-cleanup').glob('*.json'))), 1)
            (runs[0] / 'Backrooms.pck').write_bytes(b'runtime')
            # Unignored files and symlinked traversal roots must also be refused.
            (root / '.gitignore').write_text('')
            self.assertEqual(cleanup.plan(root)[0], [])
            external = root / 'external'
            (root / 'captures').rename(external)
            (root / 'captures').symlink_to(external, target_is_directory=True)
            with self.assertRaises(ValueError):
                cleanup.plan(root)

    def test_default_build_leaves_package_verification_to_user(self):
        for platform, label, preset in (('windows', 'Windows', 'Windows Desktop'), ('linux', 'Linux', 'Linux')):
            with self.subTest(platform=platform), tempfile.TemporaryDirectory() as folder:
                root = Path(folder)
                settings = root / 'settings.json'
                settings.write_text('{}')
                environment = {build.EXPORT_KEY_ENV: 'ab' * 32}

                def export(command, log, **kwargs):
                    if '--export-release' in command:
                        artifact = Path(command[-1])
                        artifact.write_bytes(b'exported executable')
                        artifact.with_suffix('.pck').write_bytes(b'exported resources')
                    self.assertNotIn('--quit-after', command if '--editor' not in command else [])
                    return []

                with patch.object(build, 'ROOT', root), \
                     patch.object(build, 'find_godot', return_value='/godot'), \
                     patch.object(build, 'encrypted_export_environment', return_value=environment), \
                     patch.object(build.subprocess, 'check_output', side_effect=['4.7.2', 'revision', '']), \
                     patch.object(build, 'run_logged', side_effect=export) as calls, \
                     patch.object(build, 'package_documents'), \
                     patch.object(build, 'verify_windows', side_effect=AssertionError('Unexpected Windows verification')), \
                     patch.object(build, 'verify_package', side_effect=AssertionError('Unexpected package verification')), \
                     patch.object(build.zipfile.ZipFile, 'testzip', side_effect=AssertionError('Unexpected ZIP verification')):
                    build.main([platform, '--settings', str(settings)])
                self.assertEqual(calls.call_count, 2)  # Import and main-game export only.
                self.assertNotIn('env', calls.call_args_list[0].kwargs)
                self.assertEqual(calls.call_args_list[1].args[0][-2], preset)
                self.assertEqual(calls.call_args_list[1].kwargs['env'], environment)
                self.assertNotIn(environment[build.EXPORT_KEY_ENV], calls.call_args_list[1].args[0])
                self.assertEqual([p.name for p in root.rglob('*.zip')], [f'Museum of U-{label}-x64.zip'])
                self.assertFalse(list(root.rglob('*vr-lab*')))
                manifest_path = next(root.glob(f'captures/releases/*/Museum of U-{label}/BUILD_INFO.json'))
                manifest = build.json.loads(manifest_path.read_text())
                self.assertEqual(manifest['verification'], 'not run; user playtest pending')
                self.assertTrue(manifest['resource_pack_encrypted'])
                self.assertIsNone(manifest['generation_id'])
                self.assertIsNone(manifest['packaged_file_links_checked'])
                if platform == 'linux':
                    with build.zipfile.ZipFile(next(root.rglob('*.zip'))) as archive:
                        mode = archive.getinfo('Museum of U-Linux/Museum of U.x86_64').external_attr >> 16
                        self.assertTrue(mode & 0o111)
                        self.assertIn('Museum of U-Linux/Museum of U.pck', archive.namelist())

    def test_encrypted_exports_require_keyed_templates(self):
        key = 'ab' * 32
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            templates = root / 'third_party_assets/export_templates'
            templates.mkdir(parents=True)
            key_file = root / 'key'
            key_file.write_text(key.upper() + '\n')
            with patch.object(build, 'ROOT', root), patch.object(build, 'EXPORT_KEY_FILE', key_file), \
                 patch.dict(build.os.environ, clear=True):
                with self.assertRaisesRegex(RuntimeError, 'Missing encrypted windows release template'):
                    build.encrypted_export_environment(('windows',))
                windows_template = templates / 'windows.exe'
                windows_template.write_bytes(b'unkeyed template')
                with self.assertRaisesRegex(RuntimeError, 'does not contain the configured key'):
                    build.encrypted_export_environment(('windows',))
                windows_template.write_bytes(bytes.fromhex(key))
                mac_template = templates / 'macos.zip'
                with build.zipfile.ZipFile(mac_template, 'w') as archive:
                    archive.writestr(build.MACOS_RELEASE_MEMBER, bytes.fromhex(key))
                with self.assertRaisesRegex(RuntimeError, 'does not contain the configured key'):
                    build.encrypted_export_environment(('macos',))
                with build.zipfile.ZipFile(mac_template, 'w') as archive:
                    archive.writestr(build.MACOS_RELEASE_MEMBER, bytes.fromhex(key) * 2)
                environment = build.encrypted_export_environment(('macos', 'windows'))
                self.assertEqual(environment[build.EXPORT_KEY_ENV], key)
                self.assertNotIn(build.EXPORT_KEY_ENV, build.os.environ)
                with patch.dict(build.os.environ, {build.EXPORT_KEY_ENV: '00' * 32}):
                    with self.assertRaisesRegex(RuntimeError, 'nonzero 256-bit hex key'):
                        build.encrypted_export_environment(('windows',))

    def test_export_presets_encrypt_all_resources_with_custom_templates(self):
        text = (build.ROOT / 'export_presets.cfg').read_text()
        for number, filename in enumerate(build.TEMPLATE_FILES.values()):
            preset = text.split(f'[preset.{number}]', 1)[1]
            settings = preset.split(f'[preset.{number}.options]', 1)[0]
            self.assertIn('encryption_include_filters="*"\n', settings)
            self.assertIn('encrypt_pck=true\n', settings)
            self.assertIn('encrypt_directory=true\n', settings)
            options = preset.split(f'[preset.{number}.options]', 1)[1].split('\n[preset.', 1)[0]
            self.assertIn(f'custom_template/release="res://third_party_assets/export_templates/{filename}"\n', options)

    def test_cleanup_recognizes_museum_payloads(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            subprocess.run(['git', 'init', '-q', str(root)], check=True)
            (root / '.gitignore').write_text('captures/\n')
            run = root / 'captures/releases/20261114T000000Z-test'
            run.mkdir(parents=True)
            app = run / 'Museum of U.app'
            app.mkdir()
            (app / 'runtime').write_bytes(b'app')
            for name in ('Museum of U.exe', 'Museum of U.pck', 'Museum of U-Windows-x64.zip'):
                (run / name).write_bytes(b'payload')
            self.assertEqual(len(cleanup.plan(root)[0]), 4)
            (app / 'saves').mkdir()
            (app / 'saves/player.json').write_text('private')
            self.assertEqual(len(cleanup.plan(root)[0]), 3)

    def test_renamed_app_retires_legacy_bundle(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            installed, stage = root / 'build', root / 'stage'
            installed.mkdir(); stage.mkdir()
            (installed / 'Backrooms.app').mkdir()
            (installed / 'Backrooms.app/runtime').write_text('old')
            (installed / 'backrooms.settings.json').write_text('private')
            (stage / 'Museum of U.app').mkdir()
            (stage / 'Museum of U.app/runtime').write_text('new')
            build.promote({'Museum of U.app': stage / 'Museum of U.app'}, installed, stage)
            self.assertFalse((installed / 'Backrooms.app').exists())
            self.assertEqual((stage / 'rollback/Backrooms.app/runtime').read_text(), 'old')
            self.assertEqual((installed / 'Museum of U.app/runtime').read_text(), 'new')
            self.assertEqual((installed / 'backrooms.settings.json').read_text(), 'private')

    def test_museum_upgrade_migrates_settings_and_preserves_custom_support(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            installed, stage = root / 'build', root / 'stage'
            (installed / 'Photo Museum.app').mkdir(parents=True)
            (stage / 'Museum of U.app').mkdir(parents=True)
            for group in ('configs', 'photos'):
                (installed / group).mkdir()
            (stage / 'configs').mkdir()
            legacy = {'schema_version': 1, 'display': {'resolution': '1280x720'},
                      'audio': {'music': {'gain_db': -9.0}}, 'retired_option': True, 'diagnostics': {'sound_triggers_visible': True}}
            build.write_json(installed / 'backrooms.settings.json', legacy)
            build.write_json(stage / 'museum.settings.json', {'schema_version': 2})
            obsolete = installed / 'configs/retired.json'
            custom = installed / 'configs/edited.json'
            guide = installed / 'photos/README.md'
            credits = installed / 'photos/STARTER_ART.json'
            obsolete.write_text('distributed')
            custom.write_text('original preset')
            guide.write_text('previous guide')
            credits.write_text('previous credits')
            build.write_json(installed / 'BUILD_INFO.json', {'managed_support': {
                p.relative_to(installed).as_posix(): build.sha256(p) for p in (obsolete, custom, guide, credits)}})
            custom.write_text('personal changes')
            credits.write_text('personal collection notes')
            build.promote({p.name: p for p in stage.iterdir()}, installed, stage)
            self.assertTrue((installed / 'Museum of U.app').is_dir())
            self.assertTrue((stage / 'rollback/Photo Museum.app').is_dir())
            self.assertFalse((installed / 'backrooms.settings.json').exists())
            self.assertEqual(json.loads((stage / 'rollback/backrooms.settings.json').read_text()), legacy)
            self.assertEqual(json.loads((installed / 'museum.settings.json').read_text()), {
                'schema_version': 2, 'display': legacy['display'], 'audio': legacy['audio'],
                'diagnostics': {'overlay_visible': True}})
            self.assertFalse(obsolete.exists())
            self.assertEqual(custom.read_text(), 'personal changes')
            self.assertFalse(guide.exists())
            self.assertEqual(credits.read_text(), 'personal collection notes')

    def test_windows_and_linux_ship_settings_without_checkout_docs(self):
        for platform in ('windows', 'linux'):
            with self.subTest(platform=platform), tempfile.TemporaryDirectory() as folder:
                package = Path(folder)
                settings = build.ROOT / 'configs/defaults.json'
                build.package_documents(package, platform, settings)
                self.assertFalse((package / 'docs').exists())
                self.assertFalse(list(package.rglob('*.md')))
                self.assertFalse(list(package.glob('START_VR*.bat')))
                self.assertEqual((package / 'museum.settings.json').read_bytes(), settings.read_bytes())
                build.verify_package(package)
        self.assertIn('openxr/enabled.windows=true', (build.ROOT / 'project.godot').read_text())

    def test_promotion_preserves_player_data_and_custom_presets(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            installed = root / 'build'
            installed.mkdir()
            (installed / 'backrooms.settings.json').write_text('custom settings')
            (installed / 'screenshots').mkdir()
            (installed / 'screenshots/player.png').write_bytes(b'player data')
            (installed / 'configs').mkdir()
            (installed / 'configs/custom.json').write_text('custom preset')
            (installed / 'configs/balanced.json').write_text('old preset')
            (installed / 'Backrooms.app').mkdir()
            (installed / 'Backrooms.app/old').write_text('old runtime')
            stage = root / 'stage'
            stage.mkdir()
            (stage / 'configs').mkdir()
            (stage / 'configs/balanced.json').write_text('new preset')
            (stage / 'Backrooms.app').mkdir()
            (stage / 'Backrooms.app/new').write_text('new runtime')
            build.promote({'Backrooms.app': stage / 'Backrooms.app', 'configs': stage / 'configs'}, installed, stage)
            self.assertEqual((installed / 'backrooms.settings.json').read_text(), 'custom settings')
            self.assertEqual((installed / 'screenshots/player.png').read_bytes(), b'player data')
            self.assertEqual((installed / 'configs/custom.json').read_text(), 'custom preset')
            self.assertEqual((installed / 'configs/balanced.json').read_text(), 'new preset')
            self.assertFalse((installed / 'Backrooms.app/old').exists())
            self.assertEqual((stage / 'rollback/Backrooms.app/old').read_text(), 'old runtime')

    def test_promotion_retires_only_unchanged_guide_aliases_and_bundled_music(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            installed = root / 'build'
            stage = root / 'stage'
            installed.mkdir()
            (stage / 'Museum of U.app').mkdir(parents=True)
            source = build.ROOT / 'docs/controllers.md'
            copy = installed / 'CONTROLLERS.md'
            copy.write_text(build.rewrite_document(source.read_text(), source, copy, installed))
            custom_guide = installed / 'SETTINGS.md'
            custom_guide.write_text('Personal display notes')
            track = build.ROOT / 'assets/audio/music/music1.mp3'
            (installed / track.name).write_bytes(track.read_bytes())
            custom_track = installed / 'music2.mp3'
            custom_track.write_bytes(b'personal music')
            build.promote({'Museum of U.app': stage / 'Museum of U.app'}, installed, stage)
            self.assertFalse(copy.exists())
            self.assertFalse((installed / track.name).exists())
            self.assertEqual((stage / 'rollback/CONTROLLERS.md').read_text(),
                             build.rewrite_document(source.read_text(), source, copy, installed))
            self.assertEqual(custom_guide.read_text(), 'Personal display notes')
            self.assertEqual(custom_track.read_bytes(), b'personal music')

    def test_partial_promotion_failure_restores_all_replaced_entries(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            installed = root / 'build'
            stage = root / 'stage'
            installed.mkdir()
            stage.mkdir()
            for name in ('first', 'second'):
                (installed / name).write_text('old ' + name)
                (stage / name).write_text('new ' + name)
            replace = build.os.replace
            def fail(source, target):
                if Path(source) == stage / 'promotion/second':
                    raise OSError('simulated disk failure')
                return replace(source, target)
            with patch.object(build.os, 'replace', side_effect=fail):
                with self.assertRaisesRegex(OSError, 'simulated'):
                    build.promote({name: stage / name for name in ('first', 'second')}, installed, stage)
            for name in ('first', 'second'):
                self.assertEqual((installed / name).read_text(), 'old ' + name)

    def test_promotion_refuses_nested_symlinks_before_touching_installation(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            installed = root / 'build'
            stage = root / 'stage'
            (installed / 'configs').mkdir(parents=True)
            (stage / 'configs').mkdir(parents=True)
            external = root / 'external.json'
            external.write_text('keep')
            (installed / 'configs/balanced.json').symlink_to(external)
            (stage / 'configs/balanced.json').write_text('replace')
            with self.assertRaisesRegex(RuntimeError, 'symlinked'):
                build.promote({'configs': stage / 'configs'}, installed, stage)
            self.assertEqual(external.read_text(), 'keep')
            self.assertTrue((installed / 'configs/balanced.json').is_symlink())

    def test_missing_links_fail_and_source_only_links_become_explicit(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            package = root / 'package'
            package.mkdir()
            source = root / 'guide.md'
            source.write_text('guide')
            (root / 'source.gd').write_text('source')
            output = package / 'guide.md'
            text = build.rewrite_document('[Code](source.gd)', source, output, package, root)
            self.assertEqual(text, 'Code (source checkout: `source.gd`)')
            with self.assertRaisesRegex(RuntimeError, 'Missing source'):
                build.rewrite_document('[Missing](missing.md)', source, output, package, root)

    def test_alias_links_resolve_from_package_root(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            package = root / 'package'
            (root / 'docs').mkdir()
            (package / 'docs').mkdir(parents=True)
            source = root / 'docs/settings.md'
            source.write_text('settings')
            (package / 'docs/settings.md').write_text('settings')
            text = build.rewrite_document('[Local](#heading)', source, package / 'SETTINGS.md', package, root)
            self.assertEqual(text, '[Local](<docs/settings.md#heading>)')

    def test_zero_exit_with_script_error_still_fails(self):
        with tempfile.TemporaryDirectory() as folder:
            with self.assertRaisesRegex(RuntimeError, 'unexpected diagnostics'):
                build.run_logged([build.sys.executable, '-c', 'print("SCRIPT ERROR: bad")'],
                                 Path(folder) / 'fake.log')

    def test_known_shutdown_diagnostics_only_allowed_for_smoke(self):
        with tempfile.TemporaryDirectory() as folder:
            command = [build.sys.executable, '-c',
                       'print("ERROR: 3 resources still in use at exit (run with --verbose for details).")']
            log = Path(folder) / 'fake.log'
            self.assertEqual(len(build.run_logged(command, log, smoke=True)), 1)
            with self.assertRaises(RuntimeError):
                build.run_logged(command, log)


if __name__ == '__main__':
    unittest.main()
