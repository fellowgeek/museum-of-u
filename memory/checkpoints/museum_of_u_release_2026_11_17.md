---
type: Checkpoint
title: Museum of U branding, game removal and local release
key: checkpoints/museum_of_u_release_2026_11_17
namespace: default
description: Tracks the museum-only runtime, chosen U identity, upgrade compatibility,
  promoted macOS build and source validation.
tags:
- museum
- branding
- release
- migration
- verification
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-17T22:47:26Z'
created_at: '2026-11-17T22:47:26Z'
updated_at: '2026-11-17T22:47:26Z'
---

Erfan chose the first forest-green, ivory and terracotta design. The custom gallery-wall U has level top edges. It stands alone as the native app icon and replaces the final letter in the “Museum of” wordmark. The artwork and exact built-in ImageGen prompts live in assets/ui. Godot uses the wordmark for startup and the accessible title screen. Both platform export presets now name their application and executable Museum of U.

Product commit 2ecb4f52e14d762c1aa51c1671b81f8c27b0cef2 was fast-forwarded to local main from codex/museum-sculpture-collection. The original sibling checkout and its memory were preserved. The project now uses its museum wing streamer, gallery doors, footsteps, flashlight and XR hands. Inherited room generation, uninstantiated item physics, object sound pools, horror content, obsolete catalogs and test harnesses were removed. Settings schema 2 retains the four visitor settings tabs and selects visit layouts internally. The previous museum data directory, bundle identity, saved door journals, old launch settings and report replay remain compatible. README.md is shared with the download and the photo folder includes current artwork credits.

Source checks used Godot 4.7.2. The headless editor imported cleanly. MUSEUM_ALL_ANNEXES=1 covered 36 gallery configurations, saved storage doors and a 10,000-photo catalog. The asset harness checked 49 resources. The desktop and synthetic VR menu lifecycles, controller input, crouch clearance, hints, settings, window sizing, B/P capture and replay of existing report 029 passed. Source Metal captures verified the title and new-visit screens at 800 × 600 and 1600 × 900. Native fullscreen and F11/F interaction passed. Headless screenshot handling emitted its expected warnings. All 26 Python tests, shell syntax, catalog, staged diff, 430 source documentation links and 382 download links passed.

./build.sh macos --promote produced the local macOS release from clean product source. No exported application was launched. The upgrade retained 124 checked library, music, screenshot and report files, migrated the external settings and refreshed both early starter guides. Cleaned 373 additional inherited installation files from before this repository’s history. The original configuration remains under captures/releases/20261117T224244Z-g1tzwnht/rollback. Release cleanup reclaimed 2.24 GiB from captures and 1.98 GiB from stale imports. The remaining 39.5 MiB of captures holds museum evidence, logs and the prior settings. See captures/museum-of-u/upgrade.log, menu-review.jpg, individual check logs and macos-promotion.log.

Erfan owns the macOS playtest and physical headset/controller checks. Launch the new app, choose New visit and Start, then use Open photos folder and start another visit with a new JPEG. Windows export naming and icons are configured. The prior Windows archive remains pending a separately requested export. The repository has no remote. The published asset catalogs retain their existing open public-distribution conditions. Related records are implementation/museum_foundation and checkpoints/museum_wing_seams_and_sculptures_2026_11_17.
