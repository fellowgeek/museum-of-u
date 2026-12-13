---
type: Checkpoint
title: Outdoor courts, Sapling birches and the forest walk
key: checkpoints/museum_outdoor_courts_2026_11_18
namespace: default
description: The outdoor branch adds a 71.6 m public garden loop and a positional
  water sound, validated in Godot and promoted for macOS player review.
tags:
- museum
- outdoor
- woodland
- blenderkit
- sapling
- music
- release
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-18T14:46:18Z'
created_at: '2026-11-18T14:46:18Z'
updated_at: '2026-11-18T14:46:18Z'
---

Branch `outdoor` was created from 802fe8f. The feature commit is 31ff5787911768119646c22a8094a222f18275c0. The first Garden Lounge and every third wing open onto Reflection Court. The two ends of a 71.6 m gravel walk meet the pool and pass through circular Woodland Court. The loop has grass, ferns, mossy outcrops, varied tree groups, flush floors, trunk collision, and a visible boundary. The shallow 8.6 × 3 m pool has a bronze spout, a 12-second original positional water loop, animated ripples, and a box-projected panorama baked from the first garden. Exterior dressing and room detection follow the streamed wing. Outdoor saves restore with the existing player validator. The main playlist clock keeps running through a reversible three-second fade. Optional birds and insects are loaded from third_party_assets at the next visit as Ogg, WAV or MP3.

The owning files are scripts/museum/outdoor_plan.gd, outdoor_terrain.gd, woodland_planting.gd, outdoor_garden.gd, outdoor_audio.gd, the gallery plan/builder/manager, museum.tscn, the new woodland and bench runtime asset folders and shaders. scripts/tools/import_woodland_assets.py converts the pinned originals or generates Sapling birches. scripts/tools/bake_garden_reflection.gd recreates the panorama with the source GPU. The offline credits, README, catalog, visitor guide and source manifest were updated. docs/assets/museum/woodland.json records 11 free CC0 sources, including the two FortaMesh Moezi bench models, and four project-generated assets. Every Blendkit entry was checked for isFree and cc_zero. Sapling Tree Gen 1.0.0 is enabled in local Blender 5.2. Two Silver Birch seeds supplement imported firs and maples. Project guidance calls for detailed sourced benches and Erfan’s concept approval before any custom bench model.

Source Godot 4.7.2 imported cleanly. MUSEUM_OUTDOOR_REVIEW=1 with seeds 1930 and 1931 passed walking capsule, enclosure, pool, arch, save/fallback, audio, and both wing orientations across six plans. A graphical Metal run generated and reviewed both-sided oblique and shifted views of the jamb, shoulders, crown, high wall and cheek, and nine visitor views in each of two orientations. The full gallery harness passed all 13 wings with 21 sample photos, shared-wall and ceiling inventory, synthetic VR and rebasing. Music checks verified both transitions through wrap and saved bus gain. The two bench asset checks passed at 5,992 and 17,048 triangles. The converter and Blender exporter report source sampler/texture transform and display-setting warnings. Branch UV, alpha, bark and bench appearance were inspected in Godot. Logs and four arch contact sheets are under captures/outdoor. The catalog check, five catalog tests, sixteen simulated release tests, 22 changed-text local links and 63 asset/evidence file hashes passed.

./build.sh macos --promote completed. Source checks and promotion logs are clean. Build logs remain in captures/releases/20261118T144405Z-_gle20u0. Erfan owns the first packaged macOS visit and device frame-pacing review. The 2.02 s peak cold wing realization in the concurrent source harness is a loading measurement. Artist review and recordings are pending. Walk from the first Garden Lounge, listen at the inlet, follow the loop to the backed seats, and cross back indoors. Cleanup preview/apply removed 1,199,290,792 bytes of staged/rollback apps. Removing generated fixtures, duplicate docs and superseded images brought captures from 1,358,188 to 47,428 KiB (1.25 GiB reclaimed, 46.3 MiB retained). The outdoor evidence is 4.5 MiB. Earlier pending player-test evidence remains. Previous indoor runtime handoff is checkpoints/museum_bundled_media_2026_11_17. See checkpoints/museum_current_guides_2026_11_17 for guide context and planning/arches_service_assets for historical asset decisions.
