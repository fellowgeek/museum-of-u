---
type: Checkpoint
title: Offline museum credits and photo-guide retirement
key: checkpoints/museum_credits_menu_2026_11_17
namespace: default
description: In-game notices, external starter packaging, focused validation and a
  promoted macOS release.
tags:
- museum
- credits
- licenses
- menu
- release
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-17T23:33:55Z'
created_at: '2026-11-17T23:33:55Z'
updated_at: '2026-11-17T23:33:55Z'
---

Museum of U now offers Credits & Licenses from its title and pause menus, including the shared VR menu. The source lives in scripts/ui/credits_menu.gd and scripts/ui/application.gd. Visitors can browse the artists, Godot’s MIT notice, individual components with their copyright statements and applicable full texts, the license index with a separately labeled Blendkit summary, and Godot XR Tools MIT/CC0. The reader uses the running engine and bundled local text. Both export presets explicitly include assets/ui/museum-contributors.txt and both upstream XR notices. Erfan identified the interaction recordings as AI-generated.

Removed the starter-photo README, credit manifest, matching Met catalog and its four duplicate thumbnails. The eight original images remain for Erfan to replace later. scripts/tools/build_release.py selects only Git-tracked supported photos, includes nested albums and retires prior distributed guides only when their contents match. Source/local album privacy, existing images and visitor-modified files are covered by release tests. The project quick start and menu, development and attribution guides were updated.

Product commit 3c8e48d789375b7bfe4a1aceadee1e1e18dbf26d was fast-forwarded from codex/museum-menu-credits into local main. Godot 4.7.2 headless test_menu_system, desktop test_menu_lifecycle and VR_MENU_ONLY=1 test_menu_lifecycle passed, including controller scrolling, ray/scroll input, return focus and paused visit preservation. All 102 component notices and the 19 engine license texts were reachable. The 16 Python release tests passed. Checked 49 active museum catalog entries, 363 packaged Markdown links, the agent catalog and the scoped Git diff. Source Metal screenshots at 800 × 600 and 1600 × 900 were inspected; see captures/menu-credits/credits-800.png and license-1600.png. Import and export logs reported no warnings or errors. ./build.sh macos --promote built a clean product revision; its export log lists all three notices. The external installation kept 91 images and both retired guides were removed. Build logs and metadata are under captures/releases/20261117T233205Z-mwrfro9e/. Capture cleanup reclaimed about 1.18 GiB from staging, rollback and scratch. About 41.5 MiB remains, primarily gallery review evidence. Erfan owns packaged macOS/physical headset playtesting. Public distribution under the Blendkit Royalty Free easy-extraction condition remains unverified. Related checkpoint checkpoints/museum_of_u_release_2026_11_17.
