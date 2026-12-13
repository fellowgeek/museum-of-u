---
type: Checkpoint
title: First playable museum draft with external photographs
key: implementation/museum_draft
namespace: default
description: Implemented and promoted macOS draft; source checks passed, player/headset
  review pending.
tags: []
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-12T17:00:55Z'
created_at: '2026-11-12T17:00:16Z'
updated_at: '2026-11-12T17:00:55Z'
---

Completed first-draft milestone on 2026-11-12. Erfan asked whether to begin here and requested generated starter artwork; implementation was authorized and completed in this chat. Source commit 05352ad11076eda226e06035d4ca6e35e7ba7a0b (feat(museum): build first gallery draft with external photographs). Original Backrooms and its memory untouched; four pre-existing sample/ deletions remain unstaged.

Runtime: application now launches scenes/museum/museum.tscn. New scripts/museum/{museum_world,museum_manager,museum_geometry,gallery_builder,photo_library,service_door,museum_effects}.gd implement Arrival 12×12×6 m, Cabinet 12×18×6 m, Sky Court 18×18×9 m, 6 m passages, real skylights, 2.8 m arched portals and a 3×6×3 m storage branch. Public rooms use white plaster, subdued marble and the existing CC0 cloudy sky. Storage is guaranteed in wing one and hash-selected in roughly a quarter of later wings; its plain door uses shared targeting, sweep collision and persistent session state. Covered axis-aligned surfaces are removed before batching; floor/roof/arch closures and two-sided translated GPU views were checked. Frame positions support full occupancy without overlapping rails.

Photo library: external photos/ beside .app/binary, repository photos/ in source, optional --photos absolute path. Recursive natural filename ordering; JPEG/PNG/still WebP, all eight JPEG EXIF transforms, preserved aspect ratios. One CPU worker scans/decodes, main thread creates mipmapped 1024-edge textures. Bounds: 64 MiB/file, 64MP, 16384 edge, 1 MiB scan headers; hidden/symlink paths skipped. At most three resident wings, 12 slots each and 36 resident photo textures. Four generated artworks with exact prompts/provenance and illustrated README are tracked; private additions are ignored and excluded from packaging. Release photo merge preserves all existing user files and adds only missing starters.

Assets: downloaded verified free/cc_zero BlenderKit Island Tree 02 (Poly Haven) and Pair of decorative vases (Flareworks Studio). Originals retained under ignored third_party_assets/museum/blenderkit/. First reduced from >1M evaluated triangles to 59,780; pair 45,312. Grounded/centered Godot dimensions and full source/runtime/preview hashes in docs/assets/museum/draft-additions.json; illustrated catalog includes three actual GPU angles each, procedural benches/plinths/frames/service props and material adaptations. Source mirror/provenance available beside originals. No paid/Royalty Free acquisition. Existing 10 assets unchanged; total 12 imported assets now.

Integration: shared desktop/controller/VR rig, application menus/save/load and diagnostic/capture interfaces retained. Generator identity 59-museum-draft prevents silent old-layout save restoration. Neutral museum disables inherited mood/fog treatments but honors shadow/SSAO graphics and VR Max Frames controls. Marble shader and actual museum menu backdrop are new. Bundle/settings filenames remain Backrooms.app/backrooms.settings.json; user data is Photo Museum.

Validation: final test_museum_draft.gd headless and source Metal GPU PASS: scan/order/header/EXIF/decode/limits, aspect ratios, exposed-face overlap, 3/6/9 m geometry and roof openings, arch collision and capsule routes, full frame spacing, distant inter-wing connections, door obstruction/unload state, unchanged launch settings, 10,000 metadata-entry/36-texture bounded residency, synthetic VR arch traversal/height/desktop restoration. 31 museum source views reviewed (7 rooms/skylights/service, 16 portal views, 8 inter-wing views), plus six asset angles and title. test_menu_lifecycle.gd normal and VR_MENU_ONLY=1 passed including actual museum shadow/SSAO opt-out; test_vr_game.gd shared controls/ramps/recovery passed. Expected source warnings only: absent private startup JSON uses defaults; headless has no headset. No final script/assertion errors; new harness audio teardown now waits real mixer time, eliminating early fixed-fps exit leaks. Editor reimport clean. Python release safety 12/12, context 5/5, catalog 13 topics/85 tests; three Python AST parses, 572 local Markdown targets and new source/model/preview checksums passed. git diff --check passed.

Build: ./build.sh macos --promote succeeded for 05352ad; logs captures/releases/20261112T165727Z-ykllvmt0/{import,macos-export}.log and captures/museum-draft/build.log. Exporter warnings/errors absent. No --verify, exported app launch, hash comparison or Windows export. build/ contains promoted app, support docs and photos. Dirty checkout marker reflects Erfan's retained sample deletions. Physical package/controller/headset playtesting belongs to Erfan.

Limits: finite collection-driven wings (one empty wing minimum), no endless repeats/loops yet, no live refresh/collection directory/stable insertion assignments, HEIC/RAW/ICC/PNG-WebP orientation unsupported, 1024 display copies. The 10k fixture is metadata, not real-file throughput. Source wing realization ~0.7–0.9 s cold and 25–50 ms warm remains too spiky for a VR performance claim. No origin rebasing. Legacy generator/assets/settings remain shared/fixture dependencies and need another removal/licensing pass before public distribution. Sparse tree adaptation and artwork density await Erfan's review.

Docs: docs/museum_draft.md is current behavior/review guide; README/index/proposal status/catalog/import/release guidance updated. Existing proposal and 18-page blueprint PDF remain the larger roadmap, not an implemented feature list. Review: New Game, walk all rooms, storage E/open/save/reload; add own portrait/landscape/square photos to build/photos and restart, >12 images reaches wing two; physical VR when available.

Cleanup preview/apply removed staged runtime and scoped scratch/support copies: 1,479,299,194 bytes reclaimed; captures/ remains ~142 MiB, including final evidence, earlier unresolved player/headset captures and retained release metadata/support rollback. No build/player files touched. Details captures/museum-draft/cleanup-summary.json. Related keys: project/brief, implementation/museum_assets, planning/arches_service_assets. Next: Erfan playtest/visual feedback, then room-loading scheduling, photo density/scale, room variety, indexing and looping circulation.
