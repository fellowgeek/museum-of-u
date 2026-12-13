# Develop Museum of U

Open `project.godot` in Godot 4.7.2 and run the project to start at the visitor menu. Install matching Godot export templates to make a build. Blender 5.2 is used for model conversion.

For a direct gallery visit, run `./launch.sh --source --preset balanced` from the project root. To use a separate test album, run `./launch.sh --source --preset balanced -- --photos "/absolute/path/to/album"`. An empty test album is populated with the bundled samples. Source and release runs otherwise share the same home library. If you create a portable album under the project root as `photos/` or `Photos/`, add an empty `.gdignore` inside it so Godot skips importing its images. [Library selection order](museum_draft.md#start-a-visit-and-add-photos)

## Release builds

For game or runtime-content changes, run `./build.sh macos --promote` after the relevant source checks. The packager stages under `captures/releases/`, exports **Museum of U.app** and promotes it into `build/`. For an explicitly requested Windows export, use `./build.sh windows --promote`. The resulting ZIP includes **Museum of U.exe**, its matching PCK, settings and presets. [Download quick start](../README.md) · [Windows installation](windows.md)

Use `./build.sh linux --promote` for the Linux x86-64 ZIP or `./build.sh all --promote` on macOS to stage and promote all three desktop platforms together. Extract the entire Linux ZIP and run `./"Museum of U.x86_64"` from the extracted folder.

Keep the distributable sample originals in the project’s `sample/` folder. Set their Godot import mode to **Keep File (exported as is)** so the app can copy them byte-for-byte. The built-in soundtrack is imported as two AudioStreamMP3 resources under `assets/audio/music/`. The app seeds an empty visitor library on startup and checks again when starting a visit. Local albums under `photos/` and visitor MP3s in the active library stay outside the resource pack. [Custom music setup](museum_draft.md#bring-your-own-music)

The November 17, 2026 macOS handoff includes the bundled-media changes recorded in `533e27a`. Its sample library and soundtrack are inside the app. The Windows guide describes an export made with the same content.

Promotion preserves visitor files beside the app, including portable photos, active settings, reports and screenshots. An older installation’s startup settings are transferred to `museum.settings.json`. Local macOS promotion keeps the quick start and guides beside the app. Windows and Linux ZIPs include the JSON presets and omit the checkout documentation. macOS promotion removes unchanged copies of the former top-level guides and loose tracks that exactly match the bundled soundtrack. **Credits & Licenses** lives inside the app and travels with a standalone macOS bundle. Existing installations retain their application data directory and bundle identifier. Each promotion has a rollback directory. Erfan owns post-build macOS and Windows playtesting.

### Encrypted release templates

The release presets encrypt the resource pack's directory and all resource files. The packager needs a release template built from the same Godot version as the editor, with the same nonzero 256-bit key in both the template and the exporter. Set `SCRIPT_AES256_ENCRYPTION_KEY` in the environment when compiling templates from Godot source. The packager reads `GODOT_SCRIPT_ENCRYPTION_KEY` or, by default, the hex key from `~/Library/Application Support/Museum of U Release/encryption.key` on the build machine. Keep the key private and outside Git.

| Platform | Local release template |
| --- | --- |
| macOS | `third_party_assets/export_templates/macos.zip` containing `macos_template.app/Contents/MacOS/godot_macos_release.universal`. Compile Apple Silicon and Intel release templates, then combine them with `lipo`. |
| Linux | `third_party_assets/export_templates/linux.x86_64`. Build the matching Godot source with `scons platform=linuxbsd target=template_release arch=x86_64` and the release key in the environment. |
| Windows | `third_party_assets/export_templates/windows.exe`, the x86-64 release template. Place any DLLs required by the template alongside it. |

Keep `third_party_assets/.gdignore` in the local authoring folder. The packager checks the key against the selected template before exporting. Normal source play uses the regular Godot editor. Native Windows startup verification of an encrypted export requires Windows. [Godot encryption guide](https://docs.godotengine.org/en/4.7/engine_details/development/compiling/compiling_with_script_encryption_key.html) · [macOS templates](https://docs.godotengine.org/en/4.7/engine_details/development/compiling/compiling_for_macos.html) · [Windows templates](https://docs.godotengine.org/en/4.7/engine_details/development/compiling/compiling_for_windows.html)

## Pruning obsolete release payloads

After a successful promotion, with no build active, run `python3 scripts/tools/clean_release_payloads.py` to preview disposable staged packages and rollback bundles. Use `--apply` to prune recognized payloads. The default retention is zero. The tool skips player-data directories, symlinks, tracked files and the live build. Keep source captures and logs needed for a playtest or unresolved defect.

## Source checks

Use `python3 scripts/tools/agent_context.py` to choose a focused test. Run the corresponding GDScript using `Godot --headless -s scripts/tools/<name>.gd`. Reimport changed art with `Godot --headless --editor --quit-after 100`. Use the source renderer for visual acceptance. Review the [test policy](testing.md) and [asset catalog](assets/museum/catalog.md) for geometry and licensing requirements.
