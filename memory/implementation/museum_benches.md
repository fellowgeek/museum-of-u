---
type: Checkpoint
title: Sourced CC0 bench models replacing museum placeholders
key: implementation/museum_benches
namespace: default
description: Two BlenderKit benches imported, cataloged, placed and promoted on macOS.
tags: []
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-12T17:18:03Z'
created_at: '2026-11-12T17:18:03Z'
updated_at: '2026-11-12T17:18:03Z'
---

Completed 2026-11-12 at source commit cec08273f84e6971000e8cacc59d3c9cf25d8d55 (feat(museum): replace placeholder benches with CC0 models). Erfan requested real bench models from BlenderKit or another free-commercial source. Preserved original Backrooms and four unstaged user sample/ deletions.

Searched BlenderKit's public API with bench/model/free/cc_zero filters (16 matches), compared seven actual previews, selected two clean wood/steel designs by FortaMesh Moezi. Marina Bench without Backrest: base 722988c3-67ad-497d-84ea-7b5408b05d38; Bench Alley Loft Classic: base c07eef6b-349e-487a-8315-c58fe9aa1d44. Rechecked both exact versions isFree=true/license=cc_zero at download. CC0 commercial use/modification/redistribution, attribution optional; no payment/account/add-on change. Version/file IDs, source/license snapshot hashes, conversions, runtime/texture/preview hashes are pinned in docs/assets/museum/benches.json. Originals and mirrored Markdown license/catalog records are under ignored third_party_assets/museum/.

Imported 1K packed Blender sources to assets/models/museum/{marina_bench,loft_bench}/ with static -colonly box collision, centered and grounded, applied transforms. Marina normalized by 90° Blender Z rotation with physical scale unchanged; Golden Oak corrected to nonmetallic with normal strength .25. Loft source textures retained. Godot dimensions (width,height,depth): Marina (1.9,.519969,.456598)m, 5,992 triangles; Loft (1.25,.900093,.455102)m, 17,048 triangles. Three instances total 29,032 triangles per wing. Existing imported collection is now 14 assets: 10 props, 3 materials, 1 sky.

gallery_builder.gd now instantiates two Marina benches in Arrival/Cabinet and one Loft backrest bench facing into the Sky Court, replacing all three procedural bench instances at existing positions. No stretching, sitting mechanics or movable physics added. prop() returns its instance for orientation/metadata. asset_library.gd exposes both in the source review scene. import_museum_assets.py supports optional manifest rotation_z_degrees and Marina's material adaptation. Current room screenshots and menu backdrop reflect the imported benches.

Validation: Blender conversion completed (known duplicate image-sampler warning only; actual UV/material results inspected), Godot editor reimport clean. Selected test_museum_assets.gd headless and Metal GPU PASS for both grounded/centered models, unit transforms, static collision, materials and triangle envelopes. Six model angles reviewed. Extended test_museum_draft.gd checks exact 2+1 bench counts/types, grounded unit scale and central 3m route clearance; headless and source GPU PASS along with existing photo/EXIF/aspect, exposed-face/roof/arch/capsule, storage sweep/state, distant inter-wing, bounded residency and synthetic VR tests. Added three bench closeups and MUSEUM_DRAFT_CAPTURE_DIR override so task evidence/fixtures are isolated. Reviewed 34 museum source views including both-sided translated portals and 3/6/9m closures, plus six asset views. Final Godot logs have no warnings/errors. Explicit GLB inspection confirms wood metallic=0/normal=.25. Five context tests, catalog 13 topics/85 tests, importer syntax, 585 local Markdown targets, source/license/model/texture/preview checksums and diff checks passed.

docs/assets/museum/benches.md contains six asset-angle images, three gallery placement images, license/credit, measurements, conversion and review scope. Updated catalog, attributions, import guide, draft guide, README and test inventory. Source records copied beside downloaded files. Existing proposal/blueprint and remaining art are unchanged.

./build.sh macos --promote succeeded for cec0827. Logs captures/releases/20261112T171613Z-pb72gsaj/{import,macos-export}.log and captures/museum-benches/build.log; no exporter warnings/errors. No Windows export, --verify, package launch or post-export hash comparison. Updated build/ is ready for Erfan's visual/player/headset review; source checks are not physical VR certification.

Cleanup preview/apply removed staged and previous runtime payloads plus task research/fixtures/generated staging support copies, reclaiming 2,952,629,240 bytes. captures/ remains ~186 MiB, task evidence ~15 MiB. Retained final GPU/log evidence, earlier unresolved player/headset captures and support rollback (including personal photos). build/ and user files untouched. See captures/museum-benches/cleanup-summary.json.

Next: Erfan inspect bench appearance/scale and walk around all three placements, then report any change desired. Broader draft limitations (finite wings, restart-to-rescan, synchronous streaming hitches, retained legacy dependencies) remain as in implementation/museum_draft and docs/museum_draft.md. Related: project/brief, implementation/museum_assets, implementation/museum_draft.
