---
type: Checkpoint
title: 'Museum reports 10–16: picture spacing, arches and trim'
key: checkpoints/museum_frames_trim_2026_11_14
namespace: default
description: Reports 10–16 source-validated and promoted as macOS 99577d3; awaiting
  player confirmation.
tags:
- museum
- playtest
- photos
- geometry
- release
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-14T16:05:13Z'
created_at: '2026-11-14T16:05:13Z'
updated_at: '2026-11-14T16:05:13Z'
---

Implemented and promoted 99577d3abbf515e5ea27679e9f75ab8ce81c23e2 (fix(museum): space artwork and repair arch and trim finishes). Erfan supplied reports 010–016 from generator 63, seed -1355748742: stacked photographs, captions, crowded partition/wall edges, arches blending into plaster without flashlight, an open cornice corner and a projecting fragment on the taller room wall. User reactivated the existing museum goal during this turn. Implementation milestone complete; goal remains active pending player acceptance.

Runtime: generator 64-museum-frames-trim requires New Game and preserves prior data. Each wing has 24 pictures, 12 per picture gallery (four partition frames and eight perimeter frames each), all centered at 1.75 m with no photo captions. Gallery/door wayfinding text remains. The perimeter planner subtracts actual opening spans, accounts for the complete 0.34 m frame border, enforces 0.60 m wall/opening margins, retains prop avoidance, and distributes positions across at least three wall directions. Narrow wall sections reduce image width. Wall images fit 2.2 x 1.75 m; partition images 1.66 x 1.5 m, with 0.50 m end margins and 0.40 m between frames. Aspect ratios remain intact. Reducing the old 44-picture total accommodates one row and clear margins across every plan; resident bound is now 72 frames/textures (~384 MiB theoretical square-photo texture bound).

Room boundaries are now collected independently from shared wall ownership, merged per room and orientation, and used for baseboards/cornices. Convex corners stop at perpendicular wall faces; concave turns extend enough for solid-union clipping. This closes report 14's join and prevents lower-room trim projecting through the tall-room corner in report 16. Both sides of inter-wing thresholds receive their own trim. Arches retain the 2.8 m passage and gain a 0.24 m contrasting gray-green stone band with 0.36 m total reveal depth. Curved bands replace covered plaster rather than adding coplanar faces. Initial GPU review caught an old plaster stripe inside the jamb; stone now owns that coincident face, with a dedicated material-ownership regression.

Changed gallery_builder.gd, gallery_plan.gd, museum_geometry.gd, game_settings.gd; extended test_museum_draft.gd and generator identity assertions in test_settings.gd; updated README, docs/museum_draft.md, agent catalog and four current source images. No sourced asset/license changes, furniture movement, export-settings changes or player-data changes. Existing Royalty Free public-distribution extraction-protection condition remains unresolved; this is the continuing local evaluation build.

Validation: test_museum_draft.gd headless with MUSEUM_DRAFT_CAPTURE_DIR=res://captures/museum-frames-trim MUSEUM_REPORT_REVIEW=1, --fixed-fps 60 -- --world-settings configs/balanced.json passed all six layout/orientation cases, portrait/square/panorama fit, absence of photo labels, full-frame backing/margins/separation, trim containment/corner continuity, exposed face nonoverlap, 6/9 m roofs and both-sided arches/windows, existing circulation/prop grounding/facing, service doors and save state, tiny/empty/10k catalogs, 72-frame residency, far origin and synthetic VR crossing. Full source GPU pass followed by focused final arch GPU pass with MUSEUM_OVERVIEWS_ONLY=1 MUSEUM_ARCH_REVIEW_ONLY=1; all assertions passed and logs have zero script/assertion errors. Inspected 400 retained source images through contact sheets and native closeups, including saved report coordinates/flashlight states with small translations, all room corners and both sides of openings. Report poses are source fixtures, not cross-version replay; historical report files were not changed. Retired redundant service crops and superseded initial arch images after reviewing the final arch band. test_settings.gd, normal test_menu_lifecycle.gd and VR_MENU_ONLY=1 test_menu_lifecycle.gd passed; run menu tests without user CLI flags. Source-only documentation fixture passed 513 links, agent_context.py --check passed 13 topics/85 tests, scoped diff checks passed. No new asset inputs. Generation remains synchronous (~1.4–1.5 s cold, ~0.29–0.60 s warm); no headset performance claim.

Release: ./build.sh macos --promote exited 0, import/export logs free of errors. Current build is 99577d3; logs captures/museum-frames-trim/build.log and captures/releases/20261114T160212Z-sn94wf9f/{import,macos-export}.log. No exported-app launch, --verify, package audit/hash comparison or Windows export. Asked aloud and asynchronously for New Game, first two wings: single-row/caption-free photos and edge spacing, arches with flashlight off, stepped trim and former wall fragment, then save/reload; B numbers for remaining issues. Awaiting feedback, not verified by silence.

Cleanup after completed promotion: previewed/applied clean_release_payloads.py (keep 0), reclaimed 2,994,705,014 bytes of staged/rollback apps. Removed source doc/scan/hash scratch, superseded prior circulation PNGs/contact sheets, redundant service crops and initial arch views: 149,942,890 bytes. Total 3,144,647,904 bytes (~3.14 GB); captures ~1.5 GiB, current task ~94 MiB, retained for 400 current views/logs, prior asset/service-door evidence, unresolved VR/pickup work and player photo recovery copies. No obsolete release app payloads remain. Kept build/photos, saves, reports 001–016, tracked poses and all four pre-existing sample deletions untouched. Details captures/museum-frames-trim/cleanup-summary.json. Related checkpoint checkpoints/museum_circulation_atmosphere_2026_11_14. Next: obtain Erfan's new build results and resolve any remaining B reports before completing the existing goal.
