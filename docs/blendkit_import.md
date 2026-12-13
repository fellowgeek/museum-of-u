# Museum asset acquisition and import

Start with the [illustrated collection](assets/museum/catalog.md) to find an asset, its placement and the manifest for its import batch. The [starter manifest](assets/museum/manifest.json) covers the original ten imports. Each later batch records its own authors, version IDs, file hashes, terms and conversion changes. The pipeline uses Blender 5.2 and Godot 4.7.2.

## Free commercial use

Check the exact asset version and its terms before downloading. Prefer CC0. For BlenderKit, record `isFree` and `license` separately. The November 12 starter set used `cc_zero`. Later selections include `royalty_free`, with separate conditions for distributing a game and the models themselves. Keep the creator, listing and applicable terms with each acquisition. [Museum attribution and distribution records](asset_attributions.md)

Official terms: [BlenderKit](https://www.blendkit.com/docs/licenses/),
[Poly Haven](https://polyhaven.com/license),
[ambientCG](https://docs.ambientcg.com/license/).
Downloaded terms and their hashes are recorded beside the original files.
No account credentials, payment, subscription or add-on settings were changed.

## Source acquisition

[scripts/tools/fetch_museum_assets.py](../scripts/tools/fetch_museum_assets.py)
fetches the pinned candidate set through provider APIs. It verifies provider
size/checksum fields where available and records SHA-256 for every original.
It refuses to overwrite an existing manifest: review a new batch explicitly.
BlenderKit version/file IDs are retained; temporary signed file URLs are not.
The installed add-on's download convention supplies `scene_uuid` and the
BlenderKit client header. This is ordinary public free-asset access.

Originals, packed Blender files, glTF dependencies, archives and license snapshots
live in ignored `third_party_assets/museum/`. When setting up a fresh checkout
for asset authoring, create `third_party_assets/.gdignore` before adding originals
so Godot skips the entire folder. The tracked manifest and catalog preserve
the asset provenance. Reproducing a conversion requires the original files.

## Conversion and source review

```sh
/Applications/Blender.app/Contents/MacOS/Blender --background --factory-startup --disable-autoexec --python scripts/tools/import_museum_assets.py
python3 scripts/tools/prepare_museum_surfaces.py
/Applications/Godot.app/Contents/MacOS/Godot --headless --editor --quit-after 100
/Applications/Godot.app/Contents/MacOS/Godot --headless --quit-after 1200 -s scripts/tools/test_museum_assets.gd -- --world-settings configs/balanced.json
/Applications/Godot.app/Contents/MacOS/Godot --quit-after 1500 -s scripts/tools/test_museum_assets.gd -- --world-settings configs/balanced.json
```

Inspect exceptions and assertion text as well as exit status. Godot assertion
failures can stop a coroutine without failing the process; require the final
`MUSEUM ASSETS PASS` marker. Blender can likewise exit zero after a script error.
The graphical command creates three angles per model and a view per surface/sky
under `captures/museum-assets/views/`. Review the actual images before publishing
the catalog. Update the relevant illustrated page and its batch manifest together.
The original `catalog_museum_assets.py` generated the entire November 12 starter
snapshot. Use its historical checkout when reproducing that snapshot. Its outputs
predate the hand-maintained collection index and later license records.

The converter preserves source originals, applies transforms, centers XY and
grounds Blender Z=0 before glTF Y-up conversion. `-colonly` geometry imports as
static collision. The original potted plant/tree collision covers the pot, leaving foliage clear. The retired Island Tree used a whole-tree hull and stood off the walking route.
Other starter props have conservative whole-object box collision; these are
static displays, not approved grabbable objects. World placement and accessible
routes still need separate verification.

The tree uses a clean white planter and simplified bark/soil materials. It is a
bare deciduous tree, not the lush canopy concept in the proposal. The potted
plant's unnecessarily dense soil is reduced; leaves and pot retain their mesh.
The material set uses albedo, OpenGL normals and roughness without displacement.
World triplanar mapping avoids dependence on future wall UVs but needs VR
profiling; authored UV mapping may be preferable for final room modules.

Keep generated GLBs, extracted PNG textures and `.import` settings together.
Godot's extracted PNGs are runtime inputs, not disposable thumbnails. Inspect
scale, grounding, textures, both sides of foliage, pot interiors and collisions.

For manual source review:

```sh
/Applications/Godot.app/Contents/MacOS/Godot scenes/museum/asset_review.tscn -- --world-settings configs/balanced.json
```

Use Left/Right to select, drag to orbit, the wheel to zoom, and R to reset. Review final scale, circulation and lighting in the [playable galleries](museum_draft.md). The [runtime library](../scripts/museum/asset_library.gd) lists the available turntable models.

To reproduce the two first-draft additions from retained source files:

```sh
/Applications/Blender.app/Contents/MacOS/Blender --background --factory-startup --disable-autoexec --python scripts/tools/import_museum_assets.py -- --manifest docs/assets/museum/draft-additions.json
```

Island Tree 02 and the decorative vase pair were later retired. Their [acquisition record](assets/museum/draft-additions.json) preserves the conversion details. For current checks, pass retained runtime IDs in `MUSEUM_ASSET_IDS` and direct review images to a task folder with `MUSEUM_ASSET_CAPTURE_DIR`.

## Imported benches

The [bench catalog](assets/museum/benches.md) and [bench manifest](assets/museum/benches.json)
record the two free CC0 FortaMesh Moezi models used in the first galleries.
Reproduce conversion with the command above using
`--manifest docs/assets/museum/benches.json`. The manifest's optional
`rotation_z_degrees` aligns source orientation before grounding without changing
physical scale. Marina's wood is corrected to nonmetallic shading with reduced
normal strength; source originals remain untouched.

The current galleries use the [Painted Wooden Sofa](assets/museum/playtest-expansion.md#painted-wooden-sofa). Use `MUSEUM_ASSET_IDS=carved_bench` for an asset check and the gallery harness for seating placement and route clearance. The outdoor courts use Marina and Grab3D’s Park Bench. Run the same harness with `MUSEUM_ASSET_IDS=marina_bench,hardwood_park_bench` for those seats. [Woodland asset conversion and placement](assets/museum/woodland.md)

## Service-room and soil refinement

The [illustrated refinement catalog](assets/museum/refinement.md) and [manifest](assets/museum/refinement.json) pin the four CC0 models and soil imported on November 12. Reproduce that batch with the Blender command above and `--manifest docs/assets/museum/refinement.json`. Its static paneled door was retired. Current service doors use [John Martin’s animated model](asset_attributions.md#animated-interior-door--blendkit). The Ground 048 soil maps remain in the gallery with an updated 4.5 m repeat. [Soil material revision](assets/museum/playtest-feedback.md#ground-048)

Use `MUSEUM_ASSET_IDS=utility_ladder,archive_box,watering_can,Ground048`
and `MUSEUM_ASSET_CAPTURE_DIR=res://captures/<task>/assets` for focused asset
checks. Runtime window/roof/door joins and endless gallery behavior belong to
`test_museum_draft.gd`, including source GPU review from both sides.

## Playtest collection expansion

The [November 13 expansion catalog](assets/museum/playtest-expansion.md) and
[manifest](assets/museum/playtest-expansion.json) cover eleven free CC0 BlenderKit
models. Convert with `--manifest docs/assets/museum/playtest-expansion.json`.
The converter removes unused morph targets before static transforms, enforces
per-model triangle budgets, fits furniture/tree sizes and translates selected
procedural material graphs to portable PBR. The horse's exact 1.8 m height has an
asset regression assertion. Tree collision covers the lower trunk; the planted
island protects it while canopy leaves remain nonblocking.

Run the asset harness with the manifest IDs. Publish the verified source previews
with `scripts/tools/catalog_museum_expansion.py` in a Python environment with Pillow.
The dated catalogs preserve earlier placements. The runtime asset library and woodland catalog identify the selections in use.

## November 14 bookmarked collection

The [current catalog and license conditions](assets/museum/playtest-feedback.md)
cover eight free Royalty Free BlenderKit models plus the retained CC0 soil.
Acquisition uses `fetch_museum_feedback.py` and refuses to replace existing
provenance. Convert with `import_museum_assets.py -- --manifest
docs/assets/museum/playtest-feedback.json`; the converter recursively finds PBR
maps inside material groups and preserves base colors. The Alba display book is
excluded and both ceramics are individually grounded. The model budgets range
from 20k to 40k triangles. `prepare_museum_surfaces.py` with this manifest selected
applies the dirt tile/tint/normal parameters. `catalog_museum_feedback.py` verifies
source hashes and publishes the actual Godot previews.

The selected animated door reuses `export_interior_door.py` and its pinned source
record. The museum subclasses its shared runtime for sage/slate paint. Do not
reintroduce the retired static service leaf or Dali bench into the runtime library.
