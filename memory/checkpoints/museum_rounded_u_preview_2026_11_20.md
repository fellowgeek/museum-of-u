---
type: Checkpoint
title: Museum of U rounded branding and macOS release
key: checkpoints/museum_rounded_u_preview_2026_11_20
namespace: default
description: Approved fully rounded U artwork installed and promoted in the macOS
  build.
tags:
- museum
- branding
- release
- verification
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-20T15:02:24Z'
created_at: '2026-11-20T14:51:22Z'
updated_at: '2026-11-20T15:02:24Z'
---

Erfan reviewed the first edge fillet, then requested a fully rounded right upright with no flat ledge and approved the second preview. The accepted crest rises above the left upright by 12.11 px in the 1024 × 1024 icon and 1.88 px in the 640 × 108 transparent wordmark. The fitted ImageGen contour joins the original diagonal and outer side tangentially. Decoded image checks found all 1,400 icon and 66 wordmark pixel edits confined to the cap. Compare the previews at `captures/branding-rounded-u-v2/comparison.png`.

Product commit `a0c1a4e5ff4cefd61ec4398059dda2064d4420ec` updates `assets/ui/museum-logo.png`, `museum-icon.png`, `museum-icon.icns` and `museum-icon.ico`. The existing startup splash, title menu and both export presets use those paths. `DESIGN.md` and `assets/ui/README.md` describe the geometry and image edit prompt. Source checks passed for the exact approved PNG bytes before cleanup, 10 ICNS representations, 7 ICO representations, doc links, staged diff, Godot 4.7.2 `--headless --editor --quit-after 100`, `--headless -s scripts/tools/test_menu_system.gd` and Metal `-s scripts/tools/capture_menu_system.gd`. Title images at 800 × 600 and 1600 × 900 were reviewed in `captures/branding-rounded-u-v2/source/`. A temporary source fixture confirmed the splash and icon paths and imported sizes. The boot window could not be captured for visual review. The temporary splash hold override was removed before export.

`./build.sh macos --promote` succeeded from the clean product commit. Run `captures/releases/20261120T150111Z-48i24l77/` has import and export logs, with the promotion log in `captures/branding-rounded-u-v2/`. Erfan owns verification of the launch splash, title logo and Finder/Dock icon in `build/Museum of U.app`. Windows ICO source is ready. The existing Windows package is still the prior [Deep Woods Windows build](museum_windows_deep_woods_2026_11_18.md). No exported app was launched. [Original identity checkpoint](museum_of_u_release_2026_11_17.md).

Previewed and applied `python3 scripts/tools/clean_release_payloads.py --apply` after promotion. Removed 1,238,198,196 bytes of app payloads and cleared task scratch. `captures/` remains about 91 MiB for current and prior evidence plus release support files including settings and documentation.
