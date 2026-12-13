---
type: Checkpoint
title: Endless museum galleries, sky windows and furnishings
key: checkpoints/museum_refinement_2026_11_12
namespace: default
tags:
- museum
- photos
- assets
- rendering
- checkpoint
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-12T17:54:00Z'
created_at: '2026-11-12T17:53:17Z'
updated_at: '2026-11-12T17:54:00Z'
---

Completed the requested museum refinement in commit 8481ab491d5b413cb39b00fd5091701a82cf1c33 (feat(museum): add endless galleries, sky windows and furnishings). User authorized larger statues, soil for trees, a sourced storage door, closet props, endless repeating photographs, rounded skylights, sky-facing windows and richer room detail. The original Backrooms checkout/memory remain untouched.

Runtime: every 66 m wing continues to another wing, with twelve filled positions when any accepted photos exist; assignments are (logical_wing*12+slot)%photo_count. Repeated frames share textures. At most three wings/36 frames/36 distinct textures reside. Empty catalogs still yield architecture. Physical origin shifts after 264 m; top-level VR origin moves with the player. Saves include integer museum_origin_wing and local pose; normalize threshold-crossing saves before _ready/spawn. Origin cannot shift below zero. Diagnostics show Endless. Realization timing history is capped at 64. Generator 60-museum-endless gates incompatible older geometry saves; files are retained.

Architecture: five real sky windows per wing (Arrival two, Court three), physical glass barriers, solid reveals, warm metal trim, white sills/cornices/pilasters; actual rounded skylight corners with 0.25 m thickness and 1.5/.75 m radii at 6/9 m ceilings. Larger bust (2.7x) and stone figure (1.65x). Raised white tree planter has Ground048 soil at .34 m with tree base buried .02 m. Gallery storage includes nine cartons, ladder, watering can and previously sourced terracotta pot. Paneled CC0 door has two-sided detail, 1.30 x 2.36 m overlapping leaf over 1.20 m opening, fitted extended jamb/header, shared desktop/VR targeting, saved state and obstruction sweeps. Final oblique closed-door GPU review corrected an initial visible side gap.

Sourced five free commercial-use CC0 assets, with originals under third_party_assets/museum and illustrated records docs/assets/museum/refinement.md/.json: BlenderKit Wood door (Free poly), Wooden Ladder and Watering Can Metal 01 (Poly Haven via BlenderKit), Cardboard Box SQ01 (SaschQuasch/Pawel Fieduna), ambientCG Ground048. Individually checked BlenderKit isFree/cc_zero, pinned versions, source and runtime hashes, license snapshots, actual Godot previews. Original Backrooms Royalty Free door not reused. Runtime triangles: door 1,208, ladder 8,492, carton 628, watering can 11,837; soil 2K at 1.4 m repeat. docs/museum_draft.md, README, asset catalogs/import guide and agent catalog updated.

Validation: Godot editor headless reimport; test_museum_draft.gd headless and GPU with --fixed-fps 60 -- --world-settings configs/balanced.json; photo orientation/ratio/limits, exposed-face overlap, all 12 rounded corners above/below, both-sided windows/arches/door closure, route clearance, door state/sweep, 10k-entry residency, one-photo shared repetition, empty catalog, logical wing 100,000, synthetic VR traversal/rebase. 64 final room/geometry GPU PNGs inspected, including oblique translated both-side opening views. Five assets passed test_museum_assets.gd headless/GPU; 13 asset views. test_menu_lifecycle.gd normal and VR_MENU_ONLY=1 passed, including loading a threshold-crossing saved origin at logical wing 100,000. No remaining script/engine errors; absent private settings warning expected in standalone menu/assets runs. agent_context.py --check: 13 topics/85 tests; Python compilation, source/path/diff and full provenance checksum checks passed.

Build: ./build.sh macos --promote exited 0; promoted macOS only. Logs captures/museum-refinement/build.log and captures/releases/20261112T175016Z-rz94yuho/{import,macos-export}.log. No --verify, exported-app launch, hash comparison or Windows export. User owns package/headset playtests. Promotion uses existing settings/user-photo preservation flow.

Cleanup after promotion: preview then apply clean_release_payloads.py; removed obsolete staged/rollback app payloads and task scratch, reclaiming 2,980,449,368 bytes. captures remains 301 MiB, task 33 MiB, preserving final source evidence, older pending player evidence and support/photo rollback copies. No build/player-data cleanup. User's four pre-existing sample/ deletions remain unstaged and untouched.

Limitations/next: photos rescan when restarting visit/app, no live watch; told Erfan to use Open photos folder (build/photos versus source photos). Rooms repeat; varied layouts/return loops still future. Cold realization ~1.2–1.5 s, warm ~65–90 ms synchronous, not VR performance acceptance. Ask Erfan to start New Game, inspect windows/rounds/sculptures/soil/closet, traverse multiple wings even with few images, and save/reload. Prior milestone commit cec08273f84e6971000e8cacc59d3c9cf25d8d55 supplied benches. Owning guides hold procedures; this checkpoint holds actual results.
