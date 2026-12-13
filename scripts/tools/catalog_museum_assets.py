"""Package actual Godot previews and provenance into the reviewable museum catalog."""
import hashlib
import json
import shutil
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
DOCS = ROOT / 'docs/assets/museum'
SOURCE = ROOT / 'third_party_assets/museum'
VIEWS = ROOT / 'captures/museum-assets/views'
NOTES = {
    'Marble012': ('Marble floor candidate', 'Soft cloudy mineral pattern, not a strong veined slab. Review roughness and visible repetition on a large floor before selecting it.'),
    'PaintedPlaster017': ('White gallery walls', 'Subtle plaster texture; reduced normal strength. Start with this quiet wall finish behind photographs.'),
    'Concrete034': ('Secondary architectural concrete', 'Fine cast texture for plinths or occasional structural accents. Its source map is 2048 × 1024; preserve the 2:1 physical tile proportions.'),
    'ceramic_vase_01': ('White ceramic display vase', 'Small tabletop or niche piece. Use on a plinth; conservative box collision does not represent its hollow mouth.'),
    'decorative_tree': ('Optional bare tree in a white planter', 'This source has a bare deciduous silhouette. It is an optional sculptural accent, not the proposed lush atrium canopy. A leafy tree remains a future shopping item.'),
    'garden_statue': ('Full-height sculpture candidate', 'A weathered, figurative stone statue. It is not clean white marble; review whether its subject and aged surface fit the museum.'),
    'marble_bust_01': ('Classical marble bust', 'Approximately half a metre tall; intended for a plinth. A useful classical accent without consuming a photo wall.'),
    'planter_pot_clay': ('Small terracotta flower pot', 'A warm, weathered accent rather than a white architectural planter. No flowers are included; the interior has no walkable collision.'),
    'potted_plant_02': ('Lush indoor foliage', 'A compact leafy plant in a terracotta pot. Pot-only collision leaves foliage unobstructed. Review leaf edges and silhouette in the headset before final placement.'),
    'kloofendal_48d_partly_cloudy_puresky': ('Blue sky with scattered clouds', '2K HDR panorama for the skylight direction. It is a sky resource, not implemented skylight geometry. Review cloud orientation and exposure inside the future gallery.'),
}


def main():
    manifest = json.loads((DOCS / 'manifest.json').read_text())
    results = {row['id']: row for row in json.loads((ROOT / 'captures/museum-assets/import-results.json').read_text())}
    for evidence in manifest['license_evidence']:
        verify_original(evidence)
    shutil.copyfile(SOURCE / 'licenses/cc0.txt', DOCS / 'CC0-1.0.txt')
    images = DOCS / 'images'
    images.mkdir(exist_ok=True)
    groups = {kind: [] for kind in ['model', 'material', 'sky']}
    for row in manifest['assets']:
        for download in row['downloads']:
            verify_original(download)
        assert (ROOT / row['runtime_path']).exists(), row['id']
        assert row['free'] and row['commercial_use'] and row['license'] == 'CC0-1.0'
        role, note = NOTES[row['id']]
        row.update(review_role=role, review_note=note,
                   runtime_status='source import and GPU views checked; art/world-placement/headset approval pending')
        if row['kind'] == 'model':
            row['godot_dimensions_m'] = results[row['id']]['dimensions_m']
            row['godot_triangles'] = results[row['id']]['triangles']
        if row['id'] == 'decorative_tree':
            row['modifications'] = [v.replace('simplified foliage to cutout PBR;', 'simplified bark/soil to PBR; retained the bare deciduous silhouette;') for v in row['modifications']]
        for angle in range(3 if row['kind'] == 'model' else 1):
            source = VIEWS / f"{row['id']}-{angle}.png"
            im = Image.open(source).convert('RGB')
            im.thumbnail((1000, 700))
            im.save(images / f"{row['id']}-{angle}.jpg", quality=91, optimize=True)
        if row['kind'] == 'material':
            im = Image.open((ROOT / row['runtime_path']).parent / 'albedo.jpg').convert('RGB')
            row['texture_size_px'] = list(im.size)
            im.thumbnail((768, 768))
            im.save(images / f"{row['id']}-albedo.jpg", quality=94, optimize=True)
        groups[row['kind']].append(row)
    (DOCS / 'manifest.json').write_text(json.dumps(manifest, indent=2)+'\n')
    files = {'model': 'props.md', 'material': 'materials.md', 'sky': 'sky.md'}
    titles = {'model': 'Museum props', 'material': 'Museum materials', 'sky': 'Museum sky'}
    for kind, rows in groups.items():
        text = f"# {titles[kind]}\n\n[Collection overview](catalog.md) · [License log](licenses.md)\n\n"
        text += 'Actual Godot 4.7.2 source renders, captured under shared review lighting. These are selection candidates, not final gallery placement or an art approval.\n\n'
        for row in rows:
            text += f"## {row['name']}\n\n**{row['review_role']}**\n\n![Imported {row['name']}](images/{row['id']}-0.jpg)\n\n"
            text += row['review_note']+'\n\n'
            text += f"| Detail | Value |\n|---|---|\n| Source | [{row['provider']} listing]({row['source_url']}) |\n| Author | {', '.join(row['authors'])} |\n| License | [CC0 1.0]({row['license_url']}); free commercial use; attribution not required |\n| Status | Source import checked; Erfan's selection pending |\n"
            if kind == 'model':
                w,h,d = row['godot_dimensions_m']
                text += f"| Size (width × height × depth) | {w:.3f} × {h:.3f} × {d:.3f} m |\n| Visual triangles | {row['godot_triangles']:,} |\n| Collision | Static box; pot only for the tree/plant, whole-object bounds for other props |\n"
            elif kind == 'material':
                w,h=row['texture_size_px'];tile=row['tile_size_m']
                text += f"| Maps | {w} × {h}: albedo, OpenGL normal, roughness |\n| Tile reference | {tile[0]} × {tile[1]} m; {row['tile_scale_note']} |\n| Mapping | World triplanar; no displacement; final UV/performance tuning pending |\n"
            else:
                text += '| Resolution | 2048 × 1024, HDR |\n| Usage | PanoramaSkyMaterial; bright daylight with scattered clouds |\n'
            text += f"\nRuntime: [`{row['runtime_path']}`](../../../{row['runtime_path']}).\n\n"
            text += f"Original source: `{row['source_entry']}` (repository-relative, ignored). Exact original hashes and version/file IDs: [manifest](manifest.json).\n\n"
            text += '**Import changes:** '+ ' '.join(row.get('modifications', ['Unmodified HDR panorama copied into the project.']))+'\n\n'
            if kind == 'model':
                text += f"[Side view](images/{row['id']}-1.jpg) · [Rear view](images/{row['id']}-2.jpg)\n\n"
            elif kind == 'material':
                text += f"Base-color reference (unlit texture):\n\n![{row['name']} albedo](images/{row['id']}-albedo.jpg)\n\n"
        (DOCS / files[kind]).write_text(text.rstrip()+'\n')
    make_overview(manifest['assets'], images)
    (DOCS / 'catalog.md').write_text('''# Museum asset collection

Ten imported candidates, acquired **2026-11-12**: six props, three materials and
one sky. **All are free CC0 assets; commercial use is allowed and attribution is
optional.** They are ready for source review. Gallery placement, Erfan's art
selection and physical-headset performance remain pending.

![Actual imported museum collection](images/overview.jpg)

| Review catalog | Contents |
|---|---|
| [Props with images, scale and extra angles](props.md) | Marble bust, stone statue, white vase, leafy plant, terracotta pot, bare tree in a white planter |
| [Materials with rendered and unlit images](materials.md) | Marble, white plaster and concrete |
| [Sky preview](sky.md) | Blue sky and scattered clouds |
| [Attribution and license log](licenses.md) | Authors, source URLs, exact terms and optional credits |
| [Acquisition/import manifest](manifest.json) | Original checksums, version IDs, dimensions, modifications and runtime paths |

These images show the imported assets in Godot, not marketplace thumbnails or
concept renders. Three angles per model were inspected. The bare tree and
weathered statue/pot are explicitly marked as optional stylistic choices.
A lush canopy tree, flowers, benches and final frame designs remain future
selections. No payment or login was required for this batch.

Original downloads and license snapshots live beside a copy of this catalog in
`third_party_assets/museum/`. Runtime copies live in `assets/models/museum/`,
`assets/materials/museum/` and `assets/textures/museum/`. All source originals are
preserved. [Import and manual review instructions](../../blendkit_import.md)
include the standalone source turntable.

The main generator has not been converted to the museum room plans. This batch
is not scattered through old rooms and **no new game export was made**. Remaining
legacy runtime art is a transitional dependency, not part of this selected
catalog. Its provenance remains in [the inherited ledger](../../asset_attributions.md).

For later selections, record one entry per imported asset with an actual source
render, dimensions or texture resolution, intended role, author/source, exact
license, attribution requirement, modifications and approval status. Keep the
manifest and ignored source copy synchronized after each acquisition.
''')
    text='''# Museum license and attribution log

Acquired 2026-11-12. All ten assets are **CC0 1.0**, free to download and use in a
commercial game, including modification and distribution. Attribution is not
required. The credits below are optional acknowledgements, retained for clarity.
BlenderKit selections were individually checked for `isFree=true` and
`license=cc_zero`; no Royalty Free assets were acquired for this batch.

[Visual collection](catalog.md) · [Original hashes and pinned identities](manifest.json) · [CC0 legal text](CC0-1.0.txt)

| Asset | Source / author | Exact license source | Required attribution |
|---|---|---|---|
'''
    for row in manifest['assets']:
        text+=f"| {row['name']} | [{', '.join(row['authors'])} — {row['provider']}]({row['source_url']}) | [CC0]({row['license_url']}) | None |\n"
    text+='\n## Optional credits\n\n'
    for row in manifest['assets']:
        text+=f"- {row['name']} by {', '.join(row['authors'])}, via {row['provider']} — CC0 1.0; adapted for Museum of U.\n"
    text+='''
## Original files and evidence

The manifest records SHA-256 and byte sizes for every downloaded original and
license snapshot. Packed `.blend` and glTF sources, texture archives and HDR data
remain under `third_party_assets/museum/<provider>/<asset>/`. Legal snapshots are
under `third_party_assets/museum/licenses/`, including the CC0 legal text.
The source originals must be reacquired if that ignored directory is cleared.
The tracked catalog/manifest remains the acquisition record.

Conversions are documented per asset. No third-party attribution obligation was
introduced by resizing catalog renders or adapting the CC0 source materials.
This log covers the museum starter set only; it does not assert clearance for
unrelated inherited assets still needed by the old generator.
'''
    (DOCS / 'licenses.md').write_text(text)
    # The source-folder copy is self-contained: every local link resolves there.
    catalog_copy = SOURCE / 'catalog'
    shutil.copytree(DOCS, catalog_copy, dirs_exist_ok=True)
    for path in catalog_copy.glob('*.md'):
        s = path.read_text().replace('../../blendkit_import.md', '../../../docs/blendkit_import.md').replace('../../asset_attributions.md', '../../../docs/asset_attributions.md')
        path.write_text(s)
    shutil.copyfile(DOCS / 'manifest.json', SOURCE / 'manifest.json')
    for row in manifest['assets']:
        (SOURCE / (row['id']+'.json')).write_text(json.dumps(row, indent=2)+'\n')
    (SOURCE / 'README.md').write_text('# Museum source assets\n\n[Visual catalog](catalog/catalog.md) · [License and attribution log](catalog/licenses.md) · [Manifest](manifest.json)\n\nTen free CC0 assets, acquired 2026-11-12. Originals and legal snapshots are preserved here; converted runtime assets and the canonical review catalog are tracked in the project. This directory is ignored by Git and Godot.\n')
    print('CATALOG PASS: 10 licensed sources, original hashes verified, 22 rendered previews, 3 albedo references, docs and source-folder catalogs written')


def verify_original(row):
    path=ROOT / row['path']
    assert path.stat().st_size == row['bytes'], path
    assert hashlib.sha256(path.read_bytes()).hexdigest() == row['sha256'], path


def make_overview(rows, images):
    width, cell_height = 1000, 330
    sheet = Image.new('RGB', (width, cell_height*5+76), '#eef0f0')
    draw = ImageDraw.Draw(sheet)
    font = ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial.ttf', 19)
    title = ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial.ttf', 29)
    draw.text((24,18), 'PHOTO MUSEUM / Imported starter collection', font=title, fill='#18292e')
    for index, row in enumerate(rows):
        x=(index%2)*500; y=76+(index//2)*cell_height
        im=Image.open(images / f"{row['id']}-0.jpg").convert('RGB')
        im.thumbnail((492,280))
        sheet.paste(im,(x+4,y))
        draw.text((x+16,y+283),row['name'],font=font,fill='#18292e')
        draw.text((x+16,y+307),f"{row['provider']} · CC0",font=font,fill='#536269')
    sheet.save(images / 'overview.jpg',quality=91,optimize=True)


if __name__ == '__main__':
    main()
