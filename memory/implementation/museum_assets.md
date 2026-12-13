---
type: Checkpoint
title: CC0 museum starter collection, illustrated catalogs and legacy asset cleanup
key: implementation/museum_assets
namespace: default
tags: []
status: stable
generated:
  by: mcp-memory/0.2.0
  at: '2026-11-12T14:00:33Z'
created_at: '2026-11-12T13:59:59Z'
updated_at: '2026-11-12T14:00:33Z'
---

Completed and committed 80eab50b1964cd14ee1b2af4568b0543820ec64a (feat(museum): import CC0 starter collection and retire obsolete art). Erfan authorized actual free-commercial asset shopping/downloads, source imports, old prop/material/audio/audit cleanup, and Markdown catalogs with images. He explicitly excludes a new main build for this preparation milestone; architecture and external photo loading still await review.

Acquired 10 verified CC0 assets: ambientCG Marble012, PaintedPlaster017 and Concrete034; Poly Haven partly-cloudy pure-sky HDRI, marble_bust_01, ceramic_vase_01, planter_pot_clay and potted_plant_02; BlenderKit garden_statue (Nik Kottmann) and decorative_tree (Davide Tirindelli), each checked isFree=true/license=cc_zero. No payment, login or credentials used. Originals, license HTML/CC0 snapshots, source manifests and a self-contained visual catalog mirror are in ignored third_party_assets/museum/. Canonical tracked review: docs/assets/museum/catalog.md, props.md, materials.md, sky.md, licenses.md, manifest.json, CC0 legal text and 26 images (22 source renders, three albedo references, overview). Each entry includes author, license, required/optional credit, role, dimensions or resolution, runtime/source paths, modifications and approval status. Original SHA-256/size validation passed.

Runtime imports: six grounded/centered static GLBs with applied transforms and -colonly collision under assets/models/museum; three 2K PBR materials under assets/materials/museum; 2048x1024 HDR under assets/textures/museum. Props range 3,080–41,110 triangles. Tree retains bare deciduous silhouette, clean white planter and 4.2m height; it is not the proposed lush canopy. Statue/pot are weathered candidates, not approved clean-white art. Plant soil decimated while leaves/pot retained. Tree/plant collision covers pots; other props use conservative bounds boxes. Triplanar surfaces, static props, final gallery placement/LOD/VR performance remain review work. Source turntable scenes/museum/asset_review.tscn supports arrow selection, drag orbit, zoom and reset. It does not replace the main scene. Reproduction scripts fetch_museum_assets.py (overwrite guard), import_museum_assets.py (Blender), prepare_museum_surfaces.py and catalog_museum_assets.py.

Removed 498 obsolete files totaling 163.24 MiB in working-tree contents: old prop/material/room audits, their data/images/generation tools, 12 vent/pit WAVs, three retired horror scripts, shrouded figure, unused mirror/shower/floor-pit/tall-wall imports, eight loose placeholder materials and 50 unused texture files with import sidecars. Active legacy assets/layout contracts and required license records remain until generator replacement. Retained physical sound provenance renamed retained_audio_sources.json. Museum policy disables legacy decals/wall writing. No wall/opening geometry was modified. Relevant existing guides/catalog were updated; obsolete audit Markdown removed. Blueprint PDF remains in docs/plans/photo_museum/.

Validation: Godot 4.7.2 editor reimport clean; new museum asset headless and Metal GPU assertions passed; 22 model/material/sky images and three inherited-world source views reviewed. Foundation: 358 planned descriptors, no active horror, neutral diagnostics. Vents: 582/2000 deterministic selections, no voices, collision/closure/clearance/unload passed. Retained prop smoke loaded 35/35. Settings assertions and small-prop physics (16 portable types/four generated bodies) passed. Five Python context tests, Python syntax, source hashes, manifest overwrite guard, 573 local doc/image/anchor links, runtime literal dependency checks and catalog 13 topics/84 tests passed; git diff checks clean. Initial concrete aspect assertion and Blender stale-bound issue corrected. Stale generator 57 identity test fixtures updated to the already-existing museum 58 identities. Physics harness drains stopped mixer objects; final logs have no Godot errors/warnings. Blender retains known duplicate texture-node sampler warnings from PH graphs; no exception and imported UV/material views inspected.

Evidence: captures/museum-assets/validation.json, final logs, views/, foundation/, contact-final.jpg, removed-files.json and capture-cleanup.json. Scoped capture cleanup reclaimed 3.60 MiB (scratch plus retired writing/blackout capture set); ~109.8 MiB logical captures retained for current source art review and prior VR/player-feedback/recovery evidence. No build/player-data directory touched. Existing four user sample/ deletions preserved unstaged.

No export/promotion or exported-app launch. Prior museum-foundation package remains current and predates this batch. Erfan's art approval, headset/performance review and earlier package feedback remain pending. Next: review illustrated catalog and proposal, select assets, authorize the first gallery/photo-loading implementation slice. Related: project/brief, planning/museum_proposal, implementation/museum_foundation, maintenance/docs_cleanup, releases/museum_foundation.
