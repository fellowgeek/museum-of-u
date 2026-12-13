---
type: Checkpoint
title: Turning galleries and expanded museum collection
key: checkpoints/museum_playtest_expansion_2026_11_13
namespace: default
tags:
- museum
- playtest
- assets
- layouts
- cleanup
- checkpoint
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-14T02:55:56Z'
created_at: '2026-11-14T02:53:00Z'
updated_at: '2026-11-14T02:55:56Z'
---

Completed the implementation milestone in 8e97577c9a25bb74bdfd55a8bd219abd70abb8bb (feat(museum): add turning galleries and expand the art collection). Erfan requested corrected statue orientation, denser decoration, detailed benches, middle display walls/raised features, varied L/cross room plans, arches or planted courts instead of empty links, more sculptures/vases/art/plants, slotted-vase removal and cleanup. Follow-ups require actual room-to-room turns and BlenderKit sourcing. All eleven selected BlenderKit models were free and CC0; no subscription needed. Goal remains active pending Erfan's player confirmation.

Runtime: four rooms form a bent route per 42 m wing, using side-gallery and court portals. Three footprint combinations in both 180-degree orientations produce L, cross, stepped and broad rooms. No empty connecting halls. Each wing has 32 frames, including 12 on both sides of three freestanding walls; eight sculptures, three/four vases, five carved/sculptural benches, eleven potted plants and a central magnolia or palm. Low raised sculpture platforms are outside level walking routes. Explicit source-front directions orient sculpture toward viewing areas. Storage, windows and rounded 6/9 m skylights retained. Coplanar wall-face ownership removes duplicate exposed faces at mixed room boundaries. Generator 61-museum-turning-galleries requires New Game and preserves old save files. At most three wings/96 frames and distinct textures; origin shifts in 42 m increments beyond 168 m, including the top-level VR origin. Theoretical square-photo texture bound ~512 MiB. Synchronous wing creation ~1.2 s cold and 0.1–0.3 s warm remains a performance limitation.

Assets: horse_statue, abstract_sculpture, bear_sculpture, dali_bench, carved_bench, antique_ceramic_vase, ceramic_vase_02, potted_plant_01, potted_plant_04, court_palm, court_magnolia. Four Met Open Access artworks added to the eight-file starter allowlist. Exact licenses, versions, source/runtime hashes, adaptations and actual GPU previews: docs/assets/museum/playtest-expansion.md/.json and public-domain-art.md/.json. Originals/licenses remain third_party_assets/museum. Met policy verified through official browser page and per-object isPublicDomain API fields; direct HTML archival returned HTTP 429, recorded honestly. Horse morph targets initially restored miniature dimensions: removed unused morphs before transforms and added exact 1.8 m height assertion. Original source files preserved.

Cleanup: removed five superseded models (slotted vase, Marina/Loft benches, two sparse trees), 33 unused Backrooms texture/backdrop files, 17 obsolete report files and 69 documentation import sidecars; docs/.gdignore prevents recreation. Texture removal used both tracked source-name/path audit and transitive Godot resource dependencies, preserving dynamically named preset images. Shared legacy player/settings/VR/save and regression dependencies remain; no claim of complete legacy removal or commercial licensing clearance. Source payload removal 91,945,449 bytes. Superseded capture media/scratch removed 117,863,236 bytes. After successful promotion, clean_release_payloads.py preview then --apply removed 2,980,215,494 bytes. Total ~3.19 GB reclaimed. Captures retains ~563 MB (537 MiB): final source evidence, photo/support rollback copies (including personal photos), unresolved VR/pickup evidence and tracked poses. Active build/player data untouched; four pre-existing sample/ deletions remain unstaged.

Validation passed: Godot editor reimport; test_museum_assets.gd headless/GPU for 11 new imports and exact horse rerun; test_museum_draft.gd all six plans/orientations, turning capsule routes and both tree sides, 32 backed/spaced frames, facing/density, exposed planar overlaps, 6/9 m roof/window/arch closure, storage door state/sweep, 10k/single/empty catalogs, wing 100000, inter-wing clearance and synthetic VR rebase; normal and VR_MENU_ONLY=1 test_menu_lifecycle.gd; test_settings.gd; 12 test_build_release.py cases; source-only document packaging 477 links/config/photo checks; agent_context.py --check (13 topics/85 tests), Python compilation and scoped diff. Reviewed 146 initial room/join GPU views, 30 final horse-corrected views and 39 asset views; superseded room overviews pruned, final joins retained. Current logs contain no script/assertion failures. Missing private source settings warning is expected in standalone runs.

Release: ./build.sh macos --promote exited 0; macOS exported and promoted. Logs captures/museum-playtest/build.log and captures/releases/20261114T025300Z-j67tiur5/{import,macos-export}.log. No exported-app launch, --verify, hash comparison or Windows export. Erfan was asked aloud and through asynchronous input to start New Game, follow first three wings, inspect statue fronts/bench detail, walk around tree courts and display walls, judge turns/variety/density, then save/reload. Request B-report folder and action for failures; headset appearance/comfort/performance remain user-owned. Awaiting feedback, not marked verified or goal-complete. Related: checkpoints/museum_refinement_2026_11_12.
