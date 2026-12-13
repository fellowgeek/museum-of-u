---
type: Checkpoint
title: Woodland court playtest fixes and macOS handoff
key: checkpoints/museum_outdoor_playtest_032_035_2026_11_18
namespace: default
description: Records the fixes for terrain reports 032 and 035, live music settings,
  pool access, woodland seating, sculpture, foliage and ambience.
tags:
- museum
- outdoor
- audio
- terrain
- playtest
- macos
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-18T15:32:51Z'
created_at: '2026-11-18T15:32:51Z'
updated_at: '2026-11-18T15:32:51Z'
---

Branch `outdoor`, runtime commit `d16c3f329701c6e9ed70b82107a56f99c838bb94`. Follows [the original outdoor courts](museum_outdoor_courts_2026_11_18.md). Erfan selected option A after reviewing the three actual bench models. The promoted macOS build is ready for Erfan's playtest.

- `project.godot`, the museum audio bus layout, settings schema/defaults, application and museum world establish the music bus before first playback, apply saved preferences before starting a visit, and update live while paused. Fresh settings use 20% linear volume. Saved preferences take precedence (the existing player's saved value was 10%). The three-second outdoor fade operates independently of music settings; the two-track playlist retains its place.
- `outdoor_terrain.gd`, `outdoor_garden.gd`, `outdoor_plan.gd`, `woodland_planting.gd` and `museum_manager.gd` replace the short apron with a continuous planted terrain grid, keep neighbor foundations clear, and close the entrance slab join. The shallow fountain has a bronze rail with spout clearance and four vertical collision faces. There is no walkable water surface, and pre-fix basin and coping saves move to dry ground on load.
- Woodland Court has two grounded copies of Grab3D’s detailed CC0 hardwood and cast-iron Park Bench and a seeded bear, horse or wooden elephant on a low plinth. The work persists across returns. The Marina bench stays by the pool. Removed the Loft bench and Bronze Ray models from the playable content and the stingray from both indoor sculpture lineups. Asset library, provenance manifest, offline credits, visitor guides and source images are current. The Blender export emitted a duplicate image-sampler warning; its textured model was inspected in Godot.
- Shared world-space wind moves only the foliage on the firs, maples and Sapling birches. A 60.5-second bundled bird montage uses all three original inputs with gain matching and 1.5-second crossfades around the loop. Original source hashes and gain values are in `docs/assets/museum/woodland.json`. Optional bird and insect files still work.
- Godot 4.7.2 editor import; settings; lifecycle with paused-slider master RMS at 80%, 20%, 0% = 0.13815, 0.03454, 0; music transitions and wrap; focused bench bounds/collision; outdoor checks across all six variants using seeds 1930, 1931 and report seed 1515555273; 13 gallery configurations, shared walls, service thresholds and synthetic VR all passed. Airborne capsule casts, four-side guard rays up to 33 m, basin-save migration, seed-stable sculpture and leaf shader assignment are asserted. Original and 16 cm translated report eyes hit modeled ground. Metal source captures covered both sides of the threshold obliquely with two camera translations. Final Godot runs had no engine errors or warnings. The fixed-camera canopy images differ at 0.8 seconds. Correlation with each original bird WAV exceeds 0.998. The topic catalog, five catalog tests, sixteen release-tool tests, 24 changed local doc links, eleven asset provenance records and post-bake reflection checksum passed.
- `./build.sh macos --promote` completed, run `captures/releases/20261118T153055Z-bibpr_vw`. Player assessment remains with Erfan. The handoff scenario is to pause indoors and change music, walk through the stone arch, look along the two reported sightlines, try a jump at the rail and follow the loop to the seating and statue. Screenshots and logs are in `captures/outdoor-feedback/`, including `reported-ground.jpg`, four arch contact sheets, two wind frames and the mixed audio check. The woodland clearing source image is in `docs/images/museum-draft/woodland-seating.jpg`. Cleanup preview and apply pruned 1,240,293,532 staged/rollback app bytes. Removing duplicate docs, review images and temporary test installations reduced captures from 1,423,880 to 61,364 KiB. Retained evidence covers current and prior player feedback.
