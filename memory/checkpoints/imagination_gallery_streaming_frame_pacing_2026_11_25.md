---
type: Checkpoint
title: Main-gallery streaming and doorway frame pacing
key: checkpoints/imagination_gallery_streaming_frame_pacing_2026_11_25
namespace: default
description: Move neighbor preparation off the walking frame, verify equivalent content
  and promote the macOS build.
tags:
- streaming
- performance
- gallery
- imagination
- release
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-25T18:03:32Z'
created_at: '2026-11-25T18:03:32Z'
updated_at: '2026-11-25T18:03:32Z'
---

Completed on imagination in 5c9a08ee7a7be841fee01b9c1bebaefbcda89938. During normal walking, MuseumManager used to build the following 42 m wing in the same frame that a visitor crossed into an already-resident wing. The visit now reuses its prop PackedScenes, requests missing collection assets through the threaded loader, prepares a detached neighbor with one CPU worker and installs collision shapes and render meshes in small main-thread batches. The initial gallery is furnished with photos when the library scan finishes, and the published room has complete geometry and mounts. A direction reversal can discard unfinished work. Explicit jumps, saved spawns and the starting floor still receive synchronous preparation. Geometry-side CPU buffers are released during installation. Projector lamps are created upon entering the tree so a cancelled entrance wing releases all nodes. The three-wing live limit and album behavior hold. Main changes are in scripts/museum/{museum_manager,wing_preparation,gallery_builder,museum_geometry,woodland_planting,outdoor_garden,negative_court,exposure_projection}.gd with scripts/tools/gallery_streaming_review.gd and docs/museum_draft.md.

New MUSEUM_STREAM_REVIEW=1 mode of scripts/tools/test_museum_draft.gd ran with --world-settings configs/balanced.json --seed -1787899297 --photos "$PWD/sample". It asserts floor contact during preparation, six forward/return crossings, cancelled ordinary and landmark builds without orphan nodes, rebased jumps and bounded residency. Legacy defaults also passed. Matched independent Metal source projects with fresh caches on Apple M5 Max, 1280×800, had worst frames 633.20→30.21 ms. The five crossings requiring new neighbors went from 347.84–633.20 to 23.01–30.21 ms. Corresponding new p95 values were 16.72–18.71 ms. A preliminary run recorded one 345 ms outlier. Four later graphical runs, including two fresh-cache comparisons, did not reproduce it. The first CPU-only reproduction peaked at 2367.75 ms and the last corresponding headless measurement at 22.81 ms. Source measurement does not certify headset or player frame rate. macOS source tests used hidden background windows and a rendering SubViewport. A comparison of three wings found identical architectural mesh buffers, collision layouts (1879/1184/1515), vegetation batches and all photo positions. Four translated oblique images on both sides of the doorway matched pixel for pixel. The general headless gallery, 10k entries, photo residency, synthetic VR, court/report, restored projection/screen/joins, forest roots/water/saves, menu/credits, editor import and catalog check all passed.

./build.sh macos --promote succeeded for release 20261125T180233Z-3474ffk8. Erfan owns the package playtest. Walk three gallery doorways forward and double back. See captures/gallery-streaming/crossings.csv, doorways.jpg, matched-before.log, matched-after.log, metal-final.log and macos-promotion.log. Cleanup reclaimed 1.46 GiB of captures this milestone and 77 MiB of isolated test profiles. Total captures now 152.3 MiB, primarily artwork/player feedback, older evidence and release records. Related checkpoints/imagination_weathered_court_screening_rooms_2026_11_25 contains the preceding darker cinema, stained concrete and seeded sculpture update included in this release.
