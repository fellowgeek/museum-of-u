---
type: Checkpoint
title: Museum viewing space and backstage expansion
key: checkpoints/museum_viewing_backstage_2026_11_14
namespace: default
tags:
- museum
- playtest
- backstage
- blenderkit
- galleries
- release
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-14T17:05:30Z'
created_at: '2026-11-14T16:59:20Z'
updated_at: '2026-11-14T17:05:30Z'
---

Committed cae470068ba6b46753253be13e33131b5dc4e086 (feat(museum): improve viewing space and expand backstage layouts). Source implementation and validation complete; macOS export and promotion completed successfully. Broad museum goal is blocked awaiting player confirmation.

Erfan's reports 017–022 use generator 64, seed -29149105: remove wall text; plant blocks picture viewing; arches should match DARK BROWN BASEBOARD trim (explicitly confirmed); photos float off supports; inconsistent corner trim; statues too near walls. Erfan finished that playtest, requested larger/varied backstage rooms with sourced rather than fabricated furniture, more gallery plans, and is adding photos to build/photos.

Runtime generator 65-museum-viewing-backstage requires New Game, preserving old saves. Removed all physical wall lettering. Frame backs now meet wall/partition surfaces; original 5.5 cm mounting gap removed. Perimeter candidates reserve a 1 m-wide standing area 2.4 m from art and unobstructed sightlines to image corners/center, including low foliage. Off-tree local mesh bounds shared by builder/review. Relocated obstructing plants, seated sculpture and ceramics; all exhibit plinths now have checked circulation rings, not only Sculpture Hall. Brown arch material is the baseboard material; darker cornices remain visible on differently lit walls. Baseboards now meet animated door frames on both sides, removing a 12 cm inherited gap spotted in final source closeups. Stable local polygon area and exact clipping coordinates prevent degenerate floor slivers in wide plans.

Six deterministic gallery plans replace three, including larger L/cross/stepped bays and an additional figure in variants 3–5. 28 single-row photo positions/wing, eight on two double-sided partitions, 12–13 sculptures, three ceramic displays, six benches, 15 plants and one tree. Three-wing bound is 84 frames/textures (~448 MiB theoretical square-photo copies), 42 m stride and existing rebasing unchanged. Slot selection avoids midpoints that waste space; widened the first L plan to retain margins after later-wing incoming-wall ownership. All six variants in noninitial wings also have 28 slots.

Back Hall, Storage and Preparation are integrated into the grid/solid/trim plan. Three backstage combinations have 72–81 m² per service room; rectangular/L footprints, turning hallway, 3 m ceiling, sourced furniture/lights and the retained selected animated doors. Service footprints stop 3 m before the next wing. Storage/prep state keys remain hall/store/prep.

Acquired eight free CC0 BlenderKit models through public API (each exact pinned version checked isFree=true and license=cc_zero): archive_shelves, drawer_cabinet, tool_cart, storage_cart, wooden_crate, preparation_table, industrial_pendant, industrial_wall_lamp. Originals/provenance retained under ignored third_party_assets/museum/blenderkit. No paid plan/account credentials needed. Lamp source orientations corrected before normalization. Manifests/catalog/previews: docs/assets/museum/backstage.json/.md. Source furniture replaces procedural shelf/workbench. Existing Royalty Free figure/door public-distribution conditions remain as documented; no new RF models added.

Validation: Godot editor reimport passed. Eight-asset headless/GPU import checks passed; corrected lamps rerun and all three views of each model reviewed. test_museum_draft.gd --fixed-fps 60 -- --world-settings configs/balanced.json passes headless for 13 cases: six variants/both orientations plus repeated first plan. Full source GPU and MUSEUM_SERVICE_DETAILS_ONLY=1 runs with MUSEUM_REPORT_REVIEW=17 pass the same matrix; reviewed report poses, gallery/service overviews and both-side translated/oblique arch/window/roof/partition/trim/door/threshold views. Added no-Label3D, flush-support ray, viewing capsule/rays, all-exhibit walking rings, all floor-prop footprint and door/baseboard continuity assertions. Existing aspect/margin/cardinal/density/bench/tree/exposed-plane/3–6–9m roof/opening/door state/sweep/10k/tiny/empty catalog/wing100000/synthetic-VR/immutable-launch checks pass. No script/assertion errors in final runs. Settings generator65 canonical identities updated and test_settings.gd passes. Normal and VR_MENU_ONLY=1 test_menu_lifecycle.gd pass. Python syntax, acquisition overwrite guard, catalog original-hash checks, source-only documentation fixture (542 links), agent_context.py --check (13 topics/85 tests) and scoped diff pass. Missing private backrooms.settings.json warning expected in standalone defaults checks. Realization ~2–3 s cold/.4–1 s warm in recorded source runs, not VR performance acceptance.

Evidence: captures/museum-viewing-space/{headless-final,gpu-final,service-final,menu,vr-menu,settings,assets-headless,assets-gpu,lamps-gpu,reimport-lamps}.log; full geometry views gpu/ and final door/threshold views gpu-service-final/. Older gpu-service/ superseded by final trim repair and pruned; one before-fix threshold image remains in regressions/. Source guides/test catalog and illustrated assets updated. Unrelated four sample/ deletions preserved.

Release: ./build.sh macos --promote succeeded for cae4700; build/Backrooms.app is the current playable app. Stage captures/releases/20261114T165919Z-frbwr0ln retains import/export logs; no ERROR, SCRIPT ERROR, Parse Error, failed or WARNING matches. Export was not launched, hash-compared or independently verified. Erfan has been asked to start New Game and check reports 17–22, new layouts/backstage, door operation and save/reload. Player confirmation pending; broad goal is blocked awaiting this external dependency.

Cleanup: after successful promotion with no active build, previewed then applied clean_release_payloads.py --keep 0 (default), reclaiming 3,028,077,790 bytes of staged/rollback app payloads. Scoped scratch/duplicate source capture cleanup reclaimed 254,432,848 bytes; earlier replaced GPU evidence reclaimed 250,063,782 bytes. Known total 3,532,574,420 bytes (3.53 GB); captures remaining 2,140,104 KiB (~2.19 GB), mainly release photo recovery, final source/GPU evidence pending player review and unresolved VR/pickup evidence. Preserved original player photos/settings/saves/B-reports, tracked capture support files and unrelated sample/ deletions. Manifest: captures/museum-viewing-space/cleanup-summary.json; release tool manifest under captures/release-cleanup/.

Next: await Erfan’s playtest feedback, review any new B-reports, and resume the museum goal. No further build required for memory-only edits. Existing Royalty Free statue/door public-distribution protection and real-headset performance remain separate unresolved constraints. Related checkpoint checkpoints/museum_frames_trim_2026_11_14.

Blocked audit: latest report remains bug-report-022 from 2026-11-14 09:13 local, predating cae4700. No game/export process is active; no new player answer or report is available. The same required player-confirmation dependency persisted through the build handoff and two automatic continuations. The preceding continuation made no implementation progress; this turn revalidated report timestamps, process state and unchanged worktree. Goal set to blocked, not complete. Resume when Erfan supplies playtest feedback or new reports. No runtime changes or additional build; captures remain 2,140,152 KiB (~2.19 GB), retained for recovery and pending review; no additional cleanup needed.
