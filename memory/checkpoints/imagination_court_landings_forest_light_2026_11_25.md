---
type: Checkpoint
title: Court landings, personal photographs and woodland light
key: checkpoints/imagination_court_landings_forest_light_2026_11_25
namespace: default
description: Reports 001–004, 006 and 007 are addressed in the promoted November 25
  macOS build on imagination.
tags:
- imagination
- bug-reports
- geometry
- lighting
- photos
- release
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-25T17:03:39Z'
created_at: '2026-11-25T17:03:39Z'
updated_at: '2026-11-25T17:03:39Z'
---

The six November 25 reports share seed -1787899297 and generation b541cc458e0e6ef93609640b7febf068ed94d23a3c63859aee96fe55c3c5780f. Game and documentation commit 1c0273fffc2f904ed5672e18381300b286fbdad0 on imagination. The clean checkout was exported and promoted with ./build.sh macos --promote at 17:01 UTC under captures/releases/20261125T170151Z-7bvmh6nh. The macOS player check belongs to Erfan.

Reports 001, 002 and 007. The foyer and sky lounge close the full 0.15 m ramp cheeks at the shared 1.00 m stone and 1.06 m bronze elevations. The 2.70 m upper passage stays clear. Glass terminates at each mullion. Reports 003 and 006. Aperture Court has a limestone palm bed with ferns, stone, oak fins and the Grab3D hardwood seat. Negative Court has the sourced Jungling figure on a stepped plinth, a ceiling spot and two Marina seats. The magnolia and Taihu stone remain. Report 004. CourtPhotograph fits one external album picture in a 6 × 4 m aperture using the resident photo library. It prefers the first personal file in natural order. Exact distributed samples, including copies in Sample N albums, only serve as fallback. The mount is bare when no usable image remains. Shipped filename replacements with different content qualify as visitor photos.

The two CC0 Poly Haven scans and published checksums are in docs/assets/museum/court-concrete.json. The cast_concrete shader uses separate wall and walking-surface normals and roughness. WoodlandMist and museum_effects fade native Forward+ fog in the woods on higher desktop quality and use distance haze on Low and XR. Photo, film, gallery and lighting behavior in other rooms is preserved. Source owners include exposure_geometry, exposure_wing, negative_court, court_photograph, photo_library, museum_manager, outdoor_garden and museum_effects. Visitor views, credits and the test mode are documented in docs/exposure_wing.md, the woodland guide and the topic catalog.

Godot 4.7.2 source import, court review headless and High/Low GPU, exposure review headless and Metal with CoreAudio, outdoor review at seed 1930, full 13-wing gallery review and the menu/credits check passed. The court fixture checks 3 reported ramp junctions, 4 glazing contacts, grounded models, capsule routes, preferred album content, landscape/portrait fit, failed-choice selection and empty mounts. Reviewed all 6 original 1920 × 1080 report poses, 14 cm shifts, both sides of the new joins and translated ceiling, doorway and concrete returns. Forest mid-distance luminance rose 8.1–9.3 percentage points across the two qualities and both matched camera views, with 2.4–3.1 points in the foreground. Basement screen clearance 1.26 m, archive 0.46 m. Audio peaked at -30.1 dBFS at 9.32 m. The 3 projector checks brightened 15.7%, 28.3% and 26.9% of their matched views. The gallery passed 10,000-entry residency and immutable settings. Checked 134 documentation paths, 6 published file digests, the topic catalog and git diff.

Evidence in captures/court-landings includes reports-final.jpg, joins-final.jpg, shell-final.jpg, woodland-light.jpg, court-and-woodland.jpg, original-resolution High views and the run logs. Retained package receipt and export logs are in the dated release folder. Cleanup reduced captures from 1,942,376 KiB to 144,744 KiB. The two obsolete app bundles represented 1,336,139,356 bytes. Removed isolated album copies, duplicates and unchanged staging support. The 39 MiB of new evidence and previous release/player-feedback evidence remain. Next player check: enter the arch behind Arrival Gallery, take both ramps, look at the personal mount and examine both courts. Walk from the reflecting pool into the woods and back with fog enabled. Related prior checkpoint: checkpoints/imagination_lantern_cinema_041_046_2026_11_25.
