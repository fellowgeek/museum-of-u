---
type: Checkpoint
title: Museum circulation and atmosphere
key: checkpoints/museum_circulation_atmosphere_2026_11_14
namespace: default
description: Reports 6–9 addressed in macOS 08fd95e; source validation complete, player
  feedback pending.
tags:
- museum
- playtest
- circulation
- lighting
- release
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-14T14:41:08Z'
created_at: '2026-11-14T14:41:08Z'
updated_at: '2026-11-14T14:41:08Z'
---

Implemented and promoted 08fd95eb26ba2c167e2d2ed5d12c582274dc4f3a (feat(museum): improve circulation and gallery atmosphere). Erfan resumed the goal and reported crowded furniture in report 006, bench/plinth contact in 007, empty walls in 008, and a wall-facing bench in 009, all generator 62, seed 1439618353. Also requested atmosphere/shaders/shadows, clearer partitions, better trim, planted seating connectors and sculpture-only spaces. During source review Erfan noticed upper frames touching the ceiling; this was corrected before commit/build. Goal remains active pending the new player review.

Layout: generator 63-museum-circulation-atmosphere requires New Game and retains prior saves/data. Existing three footprints/two orientations, 3 m grid, 42 m stride and 168 m rebasing remain. Two picture galleries each contain 22 frames, with eight total on both sides of two shortened 5.4 m contrasting teal partitions. Sculpture Hall is devoted to eight separated sculptures without pictures, benches or plants. Garden Lounge is a connecting planted court with four tree-facing benches and no sculptures/pictures. Total per wing: 44 pictures, twelve sculptures, three ceramic displays, six carved benches, fifteen plants and one tree. The gallery seats face a sculpture or partition picture. Actual transformed model/plinth bounds are used by tests for >=1.25 m gaps between benches and other furnishings; capsule loops check all seats, both partitions and every Sculpture Hall plinth. Explicit view targets/front direction and clear sight rays prevent wall-facing seating. Earlier cardinal-statue/root-contact fixes remain covered.

Artwork: lower perimeter pictures fit 2.4 x 1.85 m; partition art 2.15 x 1.5 m; upper art 2.4 x 1.5 m. Eye-level candidates fill before the smaller upper row. Upper centers lowered from the first source trial's 4.5 m to 4.15 m, leaving 0.93 m to a 6 m ceiling and 0.54 m beneath the lowest cornice tier; regression asserts at least 0.85 m ceiling clearance. Frames/labels have nonoverlap checks. Resident limit is three wings/132 frames and textures (~704 MiB theoretical square-photo bound).

Presentation: project-authored limewash shader uses restrained local-space variation; floor remains the sourced honed marble with darker/warmer tint. Lower global ambient (0.36) and room fills (0.28), filmic tone mapping, softened sunlight and nine supported spotlights per wing improve contrast. Five local lights cast shadows, with shadow fade at 18 m and light fade 20–28 m. Sun shadow distance is 60 m; biases adjusted after source review. Subtle standard fog density 0.0008 respects the fog switch; volumetric fog stays off. SSAO and Sun/local shadows honor existing settings including VR Max Frames. Track bars and individual housings have visible supports outside skylights. Continuous baseboards stop at openings; stepped cornices run on both room-facing sides at their respective 6/9 m ceiling heights. Shared legacy ambient/settings code remains unchanged. No new sourced assets or license changes; prior Royalty Free public-distribution extraction-protection condition remains unresolved.

Validation: Godot editor import passed. test_museum_draft.gd headless and full source GPU (--fixed-fps 60 -- --world-settings configs/balanced.json; MUSEUM_DRAFT_CAPTURE_DIR=res://captures/museum-circulation) passed six plan/orientation cases, furnishing clearances/meaningful views/room roles, upper-frame spacing, cardinal statues/plinth support/tree roots, turning routes and tree loops, exposed planar overlap, 6/9 m roof/trim/window/arch joins, animated service door sweep/state/backstage route, tiny/empty/10k photo catalogs, 132 bound, wing 100000, synthetic VR rebase and immutable launch settings. Reviewed 370 final GPU views via 19 sheets plus native closeups of both-side baseboards, cornices and partition ends. test_settings.gd and normal/VR_MENU_ONLY=1 test_menu_lifecycle.gd passed; VR coverage explicitly checks new spot shadows disabled under Max Frames. One menu invocation mistakenly included --world-settings, triggering the documented developer-launch bypass; stopped that run, retained its small log, reran correctly without user CLI flags and clarified the catalog. No runtime/menu fix was required. Final logs have zero script/assertion errors. Source-only document fixture verified 513 local links; agent_context.py --check passed 13 topics/85 tests; scoped diff review/check passed. Updated current guide and five real source images. Synchronous wing generation remains ~1.4 s cold / ~0.26–0.40 s warm; no headset performance claim.

Release: ./build.sh macos --promote exited 0. Build logs captures/museum-circulation/build.log and captures/releases/20261114T143808Z-9lovgarz/{import,macos-export}.log; zero import/export error lines. No exported-app launch, --verify, export audit/hash comparison or Windows build. Asked aloud and asynchronously to start New Game, inspect first two wings' furniture/partition walking space, bench views, lower upper-row pictures, trim/lighting and the sculpture/planted rooms, then save/reload; report remaining issues with B numbers.

Cleanup after completed promotion: clean_release_payloads.py preview then --apply reclaimed 2,994,689,270 bytes. Scoped scratch and superseded prior gallery views reclaimed 69,191,371 bytes (~3.06 GB total). Captures retains ~1.29 GB logical / 1.2 GiB allocated, including current 370 views/logs (task folder 104 MiB), prior asset/door evidence, photo recovery copies and unresolved VR/pickup evidence. Player reports/data and four pre-existing sample/ deletions untouched. See captures/museum-circulation/cleanup-summary.json. Related checkpoints: museum_playtest_feedback_2026_11_14 and museum_feedback_player_gate_2026_11_14. Next: collect Erfan's acceptance or new B reports and fix remaining issues before completing the goal.
