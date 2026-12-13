"""Publish verified imports and source renders for the November 14 museum pass."""
import hashlib
import json
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
DOCS = ROOT / 'docs/assets/museum'
CAPTURES = ROOT / 'captures/museum-feedback/assets'


def main():
    path = DOCS / 'playtest-feedback.json'
    manifest = json.loads(path.read_text())
    results = {row['id']: row for row in json.loads((CAPTURES / 'import-results.json').read_text())}
    text = '''# Curated figures, plants and soil

Eight free BlenderKit assets selected from Erfan's bookmarks on November 14,
2026. Each pinned version reports `isFree=true` and `license=royalty_free`.
The retained Ground048 dirt maps are CC0. The [manifest](playtest-feedback.json)
records the exact sources, licenses, changes and checksums. These are actual
Godot renders after conversion, not marketplace previews.

BlenderKit's [Royalty Free license](https://www.blendkit.com/docs/licenses/)
permits commercial derivative use, but excludes standalone model/asset-pack
redistribution. Its [game licensing conditions](https://www.blendkit.com/docs/licenses/licensing-faq/)
require assets not to be easily extractable. These imports are for the local
playable evaluation; public distribution protection remains unresolved, as it
already does for the selected animated door. No paid plan was needed.

Blender's saved login was used only to read bookmarks. Acquisition used the
ordinary public free-asset endpoints. No credentials or full account library
are included in project artifacts. Erfan prefers classical artistic figure
sculptures; these selections retain varied standing, seated and bust forms.

The Dali bench and prior static service door are retired. The retained carved
bench replaces Dali. The exact [John Martin animated door](https://www.blendkit.com/asset-gallery-detail/5b017692-720c-4d46-942a-3e69bb30d817/)
uses the existing pinned import and its hinge/handle animation, with sage and
slate paint. See its [source record](../../data/interior_door_source.json).
'''
    for row in manifest['assets']:
        result = results[row['id']]
        for download in row['downloads']:
            assert hashlib.sha256((ROOT / download['path']).read_bytes()).hexdigest() == download['sha256']
        row['runtime_sha256'] = hashlib.sha256((ROOT / row['runtime_path']).read_bytes()).hexdigest()
        row['runtime_status'] = 'Source import and placement checked; player appearance confirmation pending'
        row['godot'] = result
        text += f"\n## {row['name']}\n\n"
        for angle in range(3 if row['kind'] == 'model' else 1):
            image = Image.open(CAPTURES / 'views' / f"{row['id']}-{angle}.png").convert('RGB')
            image.thumbnail((960, 640))
            output = DOCS / 'images' / f"feedback-{row['id']}-{angle}.jpg"
            image.save(output, quality=88)
            text += f"![{row['name']}, source view {angle + 1}](images/{output.name})\n\n"
        text += f"Creator: **{', '.join(row['authors'])}**. [Exact source]({row['source_url']}). Free; **{row['license']}**.\n\n"
        if row['kind'] == 'model':
            dimensions = ' × '.join(f'{value:.3f}' for value in result['dimensions_m'])
            text += f"Godot width × height × depth: **{dimensions} m**. Render triangles: **{result['triangles']:,}**.\n\n"
        text += '\n\n'.join(row['modifications']) + '\n'
    path.write_text(json.dumps(manifest, indent=2) + '\n')
    (DOCS / 'playtest-feedback.md').write_text(text.rstrip() + '\n')
    print('CATALOG PASS: eight bookmarked models and revised CC0 soil; original hashes verified')


if __name__ == '__main__':
    main()
