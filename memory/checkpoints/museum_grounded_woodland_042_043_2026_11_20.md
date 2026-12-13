---
type: Checkpoint
title: Grounded woodland tree roots for reports 042 and 043
key: checkpoints/museum_grounded_woodland_042_043_2026_11_20
namespace: default
description: Seeded outdoor trees sit on the terrain mesh and the encrypted macOS
  fix was promoted.
tags:
- museum
- woodland
- terrain
- playtest
- macos
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-20T16:17:19Z'
created_at: '2026-11-20T16:17:19Z'
updated_at: '2026-11-20T16:17:19Z'
---

Erfan confirmed the prior encrypted macOS release worked and reported floating woodland trees in 042/043 from seed 465843256, wing 0. The two reported firs are at garden-local X/Z (32.10127,38.27807) and (17.14704,27.97062). Their scanned root skirts have raised tips, while old placement sampled the continuous height function only at the model origin. Changed outdoor_terrain.gd to interpolate the exact terrain triangles used by render and collision, and woodland_planting.gd to cache actual low bark vertices including raised fir tips and plant their footprints with 25 mm overlap. Trunk colliders follow the terrain separately at their horizontal trunk centers. Seeded placement, orientation and world identity remain usable for existing visits. No GLB, texture or indoor geometry changed.

Commit 18ebf13 on main extends the existing outdoor harness and catalog. Godot 4.7.2 headless report seed and balanced seed 1930 passed, covering 1,863 tree placements in eight seeded gardens and all four models including scenery beyond the fence. Against physical terrain at the two exact reported trees, the original maximum root-footprint clearances were 0.467 m and 0.287 m with the full tested root band, and final overlap was 0.025 m both. Metal/Forward+ source pass repeated the outdoor assertions and produced the two exact views, both 16 cm shifts and two close oblique sides per report. An earlier narrower root band still exposed a raised fir tip from the oblique side; final images show the root bases contacting terrain. Reviewed all ten views via captures/tree-grounding/tree-reports-comparison.jpg and close native images. All final source logs have zero warnings or errors. Early fixed-FPS headless shutdown retained an audio mixer reference, and the real-time headless rerun released it cleanly. Catalog and scoped Git diff passed.

./build.sh macos --promote succeeded from 18ebf13, preserving encrypted resource packaging and player data. Import and export logs are clean at captures/releases/20261120T161624Z-pa4cus54/. No package launch, post-export verification or Windows export. Erfan owns confirmation in the current build by revisiting the firs in 042/043 and looking at each base from uphill and downhill. No new visit required for tree placement correction. Previewed/applied release-payload cleanup, removed 1,200,331,612 bytes of obsolete staged/rollback apps and pruned superseded source captures/test fixtures. About 1.18 GiB reclaimed total, 154 MiB retained for current evidence and prior logs. Related: checkpoints/museum_encrypted_desktop_release_2026_11_20 and checkpoints/museum_deep_woods_037_039_2026_11_18.
