---
type: Checkpoint
title: Repaired wing joins and rotating sculpture collection
key: checkpoints/museum_wing_seams_and_sculptures_2026_11_17
namespace: default
description: Reports 028 and 029, ten free sculptures, source validation and promoted
  local macOS build.
tags:
- museum
- geometry
- sculpture
- assets
- bug-reports
- release
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-17T21:25:04Z'
created_at: '2026-11-17T21:25:04Z'
updated_at: '2026-11-17T21:25:04Z'
---

Erfan resumed the sculpture and flicker goal after his play break. The completed product commit is bd008f4809fef7bc8970663017a1e449b29dc5df on codex/museum-sculpture-collection. It branches from the accepted collection annexes. The macOS export used the committed source.

Both player reports used seed -1166061396, generator 65 and generation ID ceefc9c695f99684509403c40f156c84df81cfaa012207244fb1486c65f9dd1d. Two resident, mirrored wings drew coplanar wall faces near z=126. One face appeared as a pale stripe between the garden screen timbers, the other as green plaster behind a photograph. gallery_plan.gd now distinguishes an incoming half-wall from a photo-hanging edge. gallery_builder.gd and museum_geometry.gd use the mirrored neighbor footprint to partition walls, trim, arch returns and collision at the common plane. They retain exposed closure above a lower roof. Existing hanging order and gallery layouts are preserved.

Eight of nine submitted bookmarks were new free Blendkit Royalty Free works. The Bathing Goddess was already exhibited. The two additional free CC0 works are Poly Haven’s Carved Wooden Elephant and Bronze Ray Statue. The eight occupied Sculpture Hall plinths form three stable arrangements with ten additions and seven returning works. Seed 1930 begins the first arrangement. Original 28-position settings retain the earlier lineup. Two narrow, shadowless spots light the smaller pieces. Ten runtime GLBs and extracted textures, asset_library.gd, fetch_museum_sculptures.py, the illustrated catalog, license records and agent catalog are in the commit. docs/assets/museum/sculpture-rotation.json records the exact API licenses, source file IDs, original and runtime hashes and import statistics. Private source originals and official license snapshots remain under third_party_assets/museum. Commercial distribution of the Royalty Free items requires protection against easy extraction. This is a local player build and public-release protection remains unverified.

Godot 4.7.2 editor reimport passed. The asset harness validated all ten both headlessly and in Forward+, including three views per model. Direct regression replays of both saved folders passed exact pose, residency and resume. test_museum_draft.gd passed 37 expanded adjacent-wing cases including 36 unique combinations, and 13 original-layout cases. Assertions cover both resident meshes including curved arch bounds, coplanar intersections, reported plaster, collision, plinth contacts and walking clearance, bounded photo streaming and synthetic VR. Forward+ produced 54 views with the recorded settings at 1920×1080 and 54 with Max Frames, with both sides, translations and 6/9 m roofs. An initial and revised 33-view sculpture walkthrough led to the lighting adjustment. Source checks/logs reported no assertion, engine or script errors. The local documentation check resolved 306 links and the agent catalog validated 13 topics and 85 tests.

./build.sh macos --promote succeeded. The exported app was not launched. Erfan owns Mac playtesting and physical-headset checks. The Windows export was not requested. Ask him to walk the first three sculpture halls and check the reported garden and picture walls while moving sideways. Public sources and all credits are in docs/assets/museum/sculpture-rotation.md. Useful visual evidence is in captures/museum-collection-review/report-comparison.jpg, source-poses.jpg, spot-comparison.jpg and halls-wide.jpg. Full run logs and selected originals are alongside them. Build logs and build metadata are in captures/releases/20261117T212101Z-ilfe0azc. Cleanup reclaimed 3.28 GiB by allocated size. 38.2 MiB remains across captures, including 17.9 MiB for this pass and retained daylight/annex feedback evidence. Related checkpoints are checkpoints/museum_sculpture_rotation_pause_2026_11_17 and checkpoints/museum_collection_galleries_facilities_2026_11_17.
