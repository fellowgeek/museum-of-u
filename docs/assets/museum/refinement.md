# Windows, sculptures and service-room additions

This November 12, 2026 record preserves the original door, props, soil and room studies. The service hallway now uses John Martin’s animated door, and the court uses revised tiling and shading for the Ground 048 maps. Measurements and placement images below describe the installation at the time. [Current service door](../../asset_attributions.md#animated-interior-door--blendkit) · [Revised soil material](playtest-feedback.md#ground-048)

Acquired and integrated November 12, 2026. The four new models below were checked
individually in BlenderKit for `isFree=true` and `license=cc_zero`; the soil is
ambientCG CC0. All five are free for commercial use and redistribution, with no
required attribution. Original downloads, pinned version IDs, checksums,
adaptations and license snapshots are recorded in [refinement.json](refinement.json)
and retained under `third_party_assets/museum/`. These are actual Godot source
renders. Erfan's appearance and headset review remain pending.

## Paneled storage door

![Paneled service door](images/service_door-0.jpg)

Source: [Wood door — Free poly, BlenderKit](https://www.blendkit.com/asset-gallery-detail/d3c3eaa5-b570-4d17-a235-b40a24ac78d6/).
[CC0 terms](https://www.blendkit.com/docs/licenses/); attribution optional.

The partly open source was separated into leaf, panels and handle. The imported
1.30 × 2.36 m leaf overlaps the 1.20 m clear opening. It is painted ivory with dark-bronze hardware,
and given panel/handle detailing on both sides. Its complete visual bounds,
including hardware, are approximately 1.328 × 2.36 × 0.118 m (1,208 triangles); use the manifest
for measured dimensions. The runtime supplies its hinge, moving collision,
obstruction checks and white architectural casing. This earlier CC0 door study is preserved in the catalog. The current service doors use John Martin’s animated model.

![Reverse door view](images/service_door-1.jpg)
![Door in the gallery](../../images/museum-draft/door-closed--1.jpg)

## Utility ladder

![Wooden utility ladder](images/utility_ladder-0.jpg)

Source: [Wooden Ladder — Poly Haven, via BlenderKit](https://www.blendkit.com/asset-gallery-detail/0c84a4ec-b14b-4b1f-acfe-16e5e2043801/).
[CC0 terms](https://www.blendkit.com/docs/licenses/); attribution optional.
8,492 triangles; approximately 0.50 m wide, 1.335 m tall and 0.959 m deep.
Placed at natural scale in the storage room's north corner, clear of the door.

![Ladder reverse](images/utility_ladder-1.jpg)
![Ladder third view](images/utility_ladder-2.jpg)

## Archive cartons

![Archive carton](images/archive_box-0.jpg)

Source: [Cardboard Box SQ01 — SaschQuasch / Pawel Fieduna, BlenderKit](https://www.blendkit.com/asset-gallery-detail/a5cd4142-45df-4e60-bd96-48e938eb51eb/).
[CC0 terms](https://www.blendkit.com/docs/licenses/); attribution optional.
628 triangles; approximately 0.753 × 0.307 × 0.393 m in Godot X/Y/Z.
Nine cartons sit on the storage shelves at 70% scale, turned to fit their depth.
They are static scenery in this draft.

![Carton reverse](images/archive_box-1.jpg)
![Carton third view](images/archive_box-2.jpg)

## Metal watering can

![Watering can](images/watering_can-0.jpg)

Source: [Watering Can Metal 01 — Poly Haven, via BlenderKit](https://www.blendkit.com/asset-gallery-detail/1cecf8ac-8b4a-4a1b-95d2-e6e6c3bcd536/).
[CC0 terms](https://www.blendkit.com/docs/licenses/); attribution optional.
11,837 triangles; approximately 0.191 × 0.197 × 0.452 m in Godot X/Y/Z.
Placed on a shelf at 150% scale. The previously sourced terracotta pot also
appears on the service-room floor.

![Watering can reverse](images/watering_can-1.jpg)
![Watering can third view](images/watering_can-2.jpg)
![Furnished shelves](../../images/museum-draft/storage-props.jpg)

## Soil material

![Soil in source lighting](images/Ground048-0.jpg)
![Soil color map](images/Ground048-albedo.jpg)

Source: [Ground 048 — ambientCG](https://ambientcg.com/view?id=Ground048).
[CC0 terms](https://docs.ambientcg.com/license/); attribution optional.
2K JPEG albedo, OpenGL normal and roughness maps; 1.4 m world-space repeat.
The court's 3.1 × 3.6 m white planter has a 0.45 m rim and soil at 0.34 m.
The tree base is buried 0.02 m into the soil, eliminating the former exposed
white platform beneath the trunk.

![Planted soil bed](../../images/museum-draft/soil-planter.jpg)

## Larger existing sculpture models

The [existing CC0 sculpture records](props.md) retain their original provenance.
The court bust is now 270% scale: about 1.39 m tall on a 1.10 m plinth. The stone
figure is 165% scale: about 2.89 m tall on a 0.44 m plinth in the Arrival Gallery.
Both remain outside the central 3 m circulation route.

![Larger stone figure](../../images/museum-draft/statue-arrival.jpg)
![Larger marble bust](../../images/museum-draft/bust-court.jpg)

## Project-authored architectural details

These shapes are created by the museum builder and require no additional
third-party attribution. The white/plaster and marble surface records remain
in [materials.md](materials.md).

| Detail | Placement and dimensions | Review image |
|---|---|---|
| Tall windows | Two 2.4 m wide Arrival windows; two 2.8 m and one 4 m Court windows; sills at 1 m, heads at 4.8/6.5 m | [Sky-facing window](../../images/museum-draft/window-6--1-0.00.jpg) |
| Glazing, metal frame, sill ledge | Thin tinted glass with physical collision, warm-metal edge/mullion, projecting white sill | [Window detail](../../images/museum-draft/window-6--1-0.00.jpg) |
| Rounded skylight reveals | 0.25 m roof thickness; 1.5 m corner radius in Arrival/Court, 0.75 m in Cabinet Gallery | [Rounded opening](../../images/museum-draft/round-3--1-0.00.jpg) |
| Cornices and court pilasters | Simple white profiles below ceilings and four court corner pilasters | [Court](../../images/museum-draft/sky-court.jpg) |
| Planter rim, plinths, shelves and door casing | Solid joined geometry with covered faces removed | [Planter](../../images/museum-draft/soil-planter.jpg), [storage](../../images/museum-draft/storage-props.jpg) |

No visible overlapping faces or open joins were found in the final source
captures, including translated views from both sides of windows, arches, door
reveals and rounded roof corners at 6/9 m ceilings. Source assertions also cover
window fall barriers, corner closure, door sweeps and public circulation.
