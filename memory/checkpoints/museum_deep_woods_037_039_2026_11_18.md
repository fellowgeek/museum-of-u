---
type: Checkpoint
title: Deep Woods expansion and garden wall and fence repairs
key: checkpoints/museum_deep_woods_037_039_2026_11_18
namespace: default
description: Adds the pathless woods behind the main loop and records verified fixes
  at Erfan’s three reported garden viewpoints.
tags:
- museum
- woodland
- surfaces
- fence
- playtest
- macos
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-18T18:44:43Z'
created_at: '2026-11-18T18:44:43Z'
updated_at: '2026-11-18T18:44:43Z'
---

The `outdoor` branch implements this milestone in `e496ce3f07d0c0d31db37b0895544cc5787a6df6`. Erfan confirmed the second fence report was 039. All three player captures (037, 038 and 039) are from visit seed 1277263287. The predecessor is [the earlier court feedback](museum_outdoor_playtest_032_035_2026_11_18.md).

- In `gallery_builder.gd` and `museum_geometry.gd`, outward service walls, exposed end faces and the wall above stepped roofs now match the adjacent warm plaster. Tiled pipe and plant rooms keep their indoor finishes. The geometry clipper snaps nearly coincident edges within its existing 0.01 mm tolerance. A source face inventory identified a thin tile strip at two exterior corners during development and now reports zero tile polygons facing open air or rising above the room on their side.
- In `outdoor_garden.gd`, fence end posts are centered on the cheeks with an 18 mm joint beyond the end of each stone cap. Slats form part of the fence perimeter. Rails are cut plumb between posts, with separate bays for the screen. Checks compare the bounds of every displayed member against all preceding members and both parapets, as well as checking the transforms on the GPU. Planting at the screen and parapet was moved into soil.
- `outdoor_plan.gd`, `outdoor_terrain.gd`, `woodland_planting.gd` and the woodland ground shader extend the walkable garden 32 × 35 m (1,120 m²) into terrain called Deep Woods, from local X 48 to 80. New terrain has leaf litter, mossy ground and small undulations. Mature mixed stands, young firs, birches and layered fern colonies surround two open pockets. Low random maple crowns are kept clear of the gravel trail, court seats and those pockets. Tree collisions, distant planting, outdoor ambience and save restoration use the expanded grounds. The existing 71.6 m gravel loop still returns to the pool. The pool reflection panorama was rebaked in the source GPU and its asset manifest hash is current.
- `test_museum_draft.gd`, the topic catalog and visitor guides cover the expansion. Godot 4.7.2 import and outdoor source checks at seeds 1930, 1931, 1277263287 and 1515555273 passed. Across the gardens tested, the extra area had 52–66 collidable trunks and 242–253 connected two-meter capsule samples out of 256 tested beyond the former boundary. Ground mask, two canopy openings, saved position, all six plans, rotating wings, pool, music and prior ground reports 032/035 passed. The full gallery harness with `MUSEUM_ALL_ANNEXES=1` passed 37 wing checks covering 36 distinct plan, exhibition and orientation combinations, including exposed-face overlap and synthetic VR. Metal/Forward+ source captures checked the actual three report poses and 16 cm lateral shifts, plus both sides of the fences, arch, 3 m and 6 m service walls and roof step. Final source logs contain no engine warnings or errors. The catalog check and five catalog tests passed. Four changed local doc links, the four 1440 × 810 visitor images and final reflection provenance passed validation.
- The macOS-only promotion `./build.sh macos --promote` completed. Release logs are in `captures/releases/20261118T184331Z-qz0h_dfi`. For evidence see `captures/forest-expansion/reports-before-after.jpg`, the other source contact sheets, six native report views, `verification.log` and `docs/images/museum-draft/deep-woods.jpg`. Preview and apply removed 1,237,497,916 bytes of staged and rollback app payloads. Pruning disposable fixtures, duplicate guides and superseded source images brought captures from 1,371,396 to 64,340 KiB; current evidence uses 5,140 KiB. Erfan owns packaged Mac playtesting. The scenario is to inspect the wall and fence ends at the garden entrance, then leave the gravel behind the benches, wander between the two openings, and save and resume in the woods.
