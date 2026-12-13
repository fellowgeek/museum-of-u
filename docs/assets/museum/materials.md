# Museum materials

[Collection overview](catalog.md) · [License log](licenses.md)

These Godot 4.7.2 renders record the original plaster, concrete and marble imports. The museum uses these materials alongside planter soil, carved wood and the oak veneer documented in the [daylight catalog](daylight.md).

## Concrete 034

**Secondary architectural concrete**

![Imported Concrete 034](images/Concrete034-0.jpg)

Fine cast texture for plinths or occasional structural accents. Its source map is 2048 × 1024; preserve the 2:1 physical tile proportions.

| Detail | Value |
|---|---|
| Source | [ambientCG listing](https://ambientcg.com/a/Concrete034) |
| Author | ambientCG |
| License | [CC0 1.0](https://docs.ambientcg.com/license/); free commercial use; attribution not required |
| Status | Verified in the November 12 source import |
| Maps | 2048 × 1024: albedo, OpenGL normal, roughness |
| Tile reference | 1.1 × 0.55 m; Provider dimensions used. |
| Mapping | World triplanar mapping without displacement in the original review material |

Runtime: [`assets/materials/museum/Concrete034/material.tres`](../../../assets/materials/museum/Concrete034/material.tres).

Original source: `third_party_assets/museum/ambientcg/Concrete034/maps` (repository-relative, ignored). Exact original hashes and version/file IDs: [manifest](manifest.json).

**Import changes:** Copied 2K color, OpenGL normal and roughness maps; world triplanar mapping; reduced normal strength. No displacement geometry.

Base-color reference (unlit texture):

![Concrete 034 albedo](images/Concrete034-albedo.jpg)

## Marble 012

**Marble floor candidate**

![Imported Marble 012](images/Marble012-0.jpg)

Soft cloudy mineral pattern, not a strong veined slab. Review roughness and visible repetition on a large floor before selecting it.

| Detail | Value |
|---|---|
| Source | [ambientCG listing](https://ambientcg.com/a/Marble012) |
| Author | ambientCG |
| License | [CC0 1.0](https://docs.ambientcg.com/license/); free commercial use; attribution not required |
| Status | Verified in the November 12 source import |
| Maps | 2048 × 2048: albedo, OpenGL normal, roughness |
| Tile reference | 1.0 × 1.0 m; 1 m design assumption; provider dimensions unspecified. |
| Mapping | World triplanar mapping without displacement in the original review material |

Runtime: [`assets/materials/museum/Marble012/material.tres`](../../../assets/materials/museum/Marble012/material.tres).

Original source: `third_party_assets/museum/ambientcg/Marble012/maps` (repository-relative, ignored). Exact original hashes and version/file IDs: [manifest](manifest.json).

**Import changes:** Copied 2K color, OpenGL normal and roughness maps; world triplanar mapping; reduced normal strength. No displacement geometry.

Base-color reference (unlit texture):

![Marble 012 albedo](images/Marble012-albedo.jpg)

## Painted Plaster 017

**White gallery walls**

![Imported Painted Plaster 017](images/PaintedPlaster017-0.jpg)

Subtle plaster texture; reduced normal strength. Start with this quiet wall finish behind photographs.

| Detail | Value |
|---|---|
| Source | [ambientCG listing](https://ambientcg.com/a/PaintedPlaster017) |
| Author | ambientCG |
| License | [CC0 1.0](https://docs.ambientcg.com/license/); free commercial use; attribution not required |
| Status | Verified in the November 12 source import |
| Maps | 2048 × 1024: albedo, OpenGL normal, roughness |
| Tile reference | 1.0 × 1.0 m; 1 m design assumption; provider dimensions unspecified. |
| Mapping | World triplanar mapping without displacement in the original review material |

Runtime: [`assets/materials/museum/PaintedPlaster017/material.tres`](../../../assets/materials/museum/PaintedPlaster017/material.tres).

Original source: `third_party_assets/museum/ambientcg/PaintedPlaster017/maps` (repository-relative, ignored). Exact original hashes and version/file IDs: [manifest](manifest.json).

**Import changes:** Copied 2K color, OpenGL normal and roughness maps; world triplanar mapping; reduced normal strength. No displacement geometry.

Base-color reference (unlit texture):

![Painted Plaster 017 albedo](images/PaintedPlaster017-albedo.jpg)

## Planter soil

Ground 048 supplies the soil in the court tree planter. The original import used a 1.4 m tile, later enlarged to 4.5 m with a darker tint. [Original maps and license](refinement.md#soil-material) · [Current material treatment](playtest-feedback.md#ground-048)
