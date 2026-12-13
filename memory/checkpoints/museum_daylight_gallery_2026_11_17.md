---
type: Checkpoint
title: Daylight gallery and external soundtrack preview
key: checkpoints/museum_daylight_gallery_2026_11_17
namespace: default
description: A separately branched macOS preview of park-facing galleries, an external
  soundtrack and simplified desktop/VR menus is ready for Erfan’s broad feedback.
tags:
- museum
- daylight
- rendering
- architecture
- audio
- vr
- release
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-17T18:41:10Z'
created_at: '2026-11-17T18:41:10Z'
updated_at: '2026-11-17T18:41:10Z'
---

Erfan requested a researched visual redesign on a separate branch, source screenshot iteration, a quiet looping external MP3, retained VR and a broad player review. The completed design and macOS release use codex/daylight-gallery at c1c456a0c76740be0c20372796fc0828a131b0a7. Main was left at 72e3bd7. Generator 65 and the public route, photo slots, camera inputs and existing museum interactions are preserved.

Design and files. scripts/museum/gallery_plan.gd, gallery_builder.gd, museum_geometry.gd, window_grasses.gd, museum_manager.gd, museum_effects.gd, museum_world.gd and scenes/museum/museum.tscn implement 6/9 m laminated-looking curved oak roof ribs, boarded soffits, bronze glazing bars, deep park-facing openings in picture-free rooms, modeled grass beds, terracotta sculpture walls, sage garden battens, stone plinths and warm perimeter lighting. Actual sunlight aligns with the park sky. A soft key plus a lantern projection on the four public floors keeps Max Frames readable with shadow maps off. The planar face builder now culls disjoint/enclosed clipped polygons before splitting and caches blockers per plane, avoiding exponential slivers at near-coincident garden trim. assets/shaders/museum_{marble,plaster,oak} and the two CC0 Poly Haven inputs are documented with creator, dimensions, checksums and source captures in docs/assets/museum/daylight.md. The lighting and window references were the Kimbell Art Museum and Fondation Beyeler. An animated standing visitor prototype looked mannequin-like up close and was omitted. Source model listing https://www.innerscene.com/tools/library/3d-parts/idle-standing-sam-3d-person-animated-1f9f1217. Its in-room evaluation is in captures/daylight-gallery/visitor.jpg.

External audio. The native whole-track MP3 loop finds music.mp3 beside the selected photos directory, including the normal release and both --photos argument forms. Music starts at 0.95× pitch/speed and −20 dB on an independent bus, continues while paused and honors saved gain/mute. photo_library.gd, game_settings.gd, settings_loader.gd, menu_settings.gd, settings_schema.gd, configs/defaults.json, export rules and release README cover compatibility, private media and setup. The title uses a real gallery capture. Desktop and VR retain Master/Music/Footsteps/Impacts. Inactive inherited effects/style/graphics controls were filtered from museum navigation. The in-game menu, docs and illustrated catalog were updated.

Actual checks. Godot 4.7.2 source editor reimport passed. Headless and Metal runs of test_museum_draft.gd each passed 13 plan, circulation and service cases across six footprints in both orientations plus the repeated first plan, retained 28 frame placements, exposed-face/collision checks, 3/6/9 m openings and roof joins, VR rebase and wing 100000, 10k bounded catalog and immutable launch settings. Source GPU captured 1,325 general views, 100 focused Balanced views and 24 Max Frames views. Reviewed baseline and several design passes including eye-level public rooms, both sides of windows, lantern sockets, roofs, translated cornices/baseboards, arches and service door joins. Current headless cold peaks were 1.62 s, warm after initial setup around 0.18–0.23 s. test_settings.gd, test_menu_system.gd, test_menu_lifecycle.gd on desktop and with VR_MENU_ONLY=1, and capture_menu_system.gd at 960×600/1600×900 passed. MUSEUM_MUSIC_REVIEW=1 used --photos=build/photos/ with the real external 187.97 s track and observed native loop wrap while paused. Default library tested the absent-file case. No script/renderer/assertion errors. Menu harnesses received the expected optional source startup settings-file fallback. Catalog 13 topics/85 tests, 14 release-tool unit tests, 303 changed-guide local links, asset checksums and scoped git diff checks passed.

Release and evidence. ./build.sh macos --promote succeeded from a clean feature commit with no export test; active settings, private photos and external soundtrack were retained. No Windows export. Player review on macOS and physical VR remains pending. Compare captures/daylight-gallery/comparison.jpg, full views in final/, Max Frames low-final.jpg, joins and the summary/commands in review.md. Release evidence is captures/releases/20261117T183723Z-gu5pyf0t/{BUILD_INFO.json,import.log,macos-export.log}. Post-promotion cleanup previewed/applied removal of two app payloads, pruned disposable QA and confirmed duplicate player-photo backups before deleting staging. Reclaimed 3.89 GiB in captures, leaving 11.55 MiB of visual evidence, logs and protected pose files. The next decision is Erfan’s reaction to atmosphere, photo readability, soundtrack and headset feel. Related records: checkpoints/museum_frames_trim_2026_11_14, checkpoints/museum_viewing_backstage_2026_11_14, implementation/museum_draft.
