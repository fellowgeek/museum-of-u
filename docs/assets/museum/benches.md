# Imported museum benches

Marina and Loft furnished the first galleries in November 2026. Today Marina overlooks the reflecting pool and the sculpture in Negative Court. Grab3D’s cast-iron and hardwood seats furnish the woodland clearing and palm court. The Loft appears in the historical views below. The indoor galleries use the Painted Wooden Sofa. [Outdoor placements](woodland.md) · [Exposure Wing](../../exposure_wing.md) · [Indoor seating](playtest-expansion.md#painted-wooden-sofa). The measurements, placement images and checks below record the earlier installation.

Two free BlenderKit models by **FortaMesh Moezi**, acquired November 12, 2026.
Both exact versions were checked as `isFree=true` and `license=cc_zero` before
download. **CC0 1.0 permits commercial use, modification and redistribution;
attribution is optional.** No payment, subscription or account change was needed.

These are actual imported Godot 4.7.2 renders. They replaced the three procedural
placeholder benches while retaining the same gallery locations and keeping the
central three-meter walking route clear.

[Full collection](catalog.md) · [Exact provenance and conversion manifest](benches.json) · [BlenderKit license](https://www.blendkit.com/docs/licenses/)

## Marina Bench without Backrest

![Marina Bench without Backrest — imported front view](images/marina_bench-0.jpg)

| Detail | Record |
|---|---|
| Creator and source | [FortaMesh Moezi / BlenderKit](https://www.blendkit.com/asset-gallery-detail/722988c3-67ad-497d-84ea-7b5408b05d38/) |
| License / price | CC0 1.0 / free; no required attribution |
| Godot width × height × depth | 1.900 × 0.520 × 0.457 m |
| Render triangles | 5,992 |
| Placement | Arrival Gallery and Cabinet Gallery; two instances per wing |
| Runtime model | `assets/models/museum/marina_bench/marina_bench.glb` |
| Review | Import, scale, grounding, static collision and route checks passed; player/headset review pending |

Centered on XY and grounded at Blender Z=0; applied transforms; static collision added; GLB export. Corrected Golden Oak to nonmetallic wood and reduced normal strength to 0.25 for gallery lighting; retained source color, roughness and UV textures. Rotated 90 degrees around Blender Z to align the bench length with runtime X; preserved physical scale.

![Marina Bench without Backrest — side](images/marina_bench-1.jpg)

![Marina Bench without Backrest — rear](images/marina_bench-2.jpg)

## Bench Alley Loft Classic

![Bench Alley Loft Classic — imported front view](images/loft_bench-0.jpg)

| Detail | Record |
|---|---|
| Creator and source | [FortaMesh Moezi / BlenderKit](https://www.blendkit.com/asset-gallery-detail/c07eef6b-349e-487a-8315-c58fe9aa1d44/) |
| License / price | CC0 1.0 / free; no required attribution |
| Godot width × height × depth | 1.250 × 0.900 × 0.455 m |
| Render triangles | 17,048 |
| Placement | Sky Court; one instance per wing, facing into the room |
| Runtime model | `assets/models/museum/loft_bench/loft_bench.glb` |
| Review | Import, scale, grounding, static collision and route checks passed; player/headset review pending |

Centered on XY and grounded at Blender Z=0; applied transforms; static collision added; GLB export.

![Bench Alley Loft Classic — side](images/loft_bench-1.jpg)

![Bench Alley Loft Classic — rear](images/loft_bench-2.jpg)

## Placement in the first galleries

![Marina bench in the Arrival Gallery](images/bench-arrival.jpg)

![Marina bench along the Cabinet Gallery](images/bench-gallery.jpg)

![Loft bench facing into the Sky Court](images/bench-court.jpg)

Both models retain physical source scale; no stretching was used. Marina's long
axis is normalized before export, and the Cabinet instance is rotated along its
wall. The court bench has a backrest and faces toward the exhibitions. These are
static furnishings with conservative box collision; this change adds no sitting
or movable-prop behavior. The three benches total 29,032 render triangles per wing.

## Source preservation and validation

Packed 1K Blender sources remain under
`third_party_assets/museum/blenderkit/marina_bench/` and `loft_bench/`.
The manifest pins base/version/file IDs, source checksums, a downloaded license
snapshot, modifications, runtime files, texture sizes and preview checksums.
Optional credit: “Marina Bench without Backrest and Bench Alley Loft Classic by
FortaMesh Moezi via BlenderKit, CC0 1.0.”

The existing asset harness passed for both models headlessly and on the source
GPU, with three angles reviewed per model. The museum harness at the time checked two Marina
and one Loft instance per wing, grounded unit scale, clear circulation, existing
arch/skylight geometry, doors, photo residency and synthetic VR traversal. Source
views cover all three placements and the surrounding room joins. Blender reported
its known duplicate image-sampler warning on source materials; texture/UV results
were inspected. Final Godot import/assertion runs reported no errors.

The [import guide](../../blendkit_import.md#imported-benches) records the conversion. The placement images above preserve the source review of that installation.
