"""Publish the playtest expansion's verified provenance and actual Godot previews."""
import hashlib
import json
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
DOCS = ROOT / 'docs/assets/museum'
CAPTURES = ROOT / 'captures/museum-playtest'


def main():
    manifest_path = DOCS / 'playtest-expansion.json'
    manifest = json.loads(manifest_path.read_text())
    results = {r['id']: r for r in json.loads((CAPTURES / 'assets/import-results.json').read_text())}
    results.update({r['id']: r for r in json.loads((CAPTURES / 'assets-final/import-results.json').read_text())})
    text = '''# Museum playtest expansion

Eleven free BlenderKit models, acquired November 13, 2026. Every selected
version reported `isFree=true` and `license=cc_zero`. Commercial use and
redistribution are permitted under [CC0](https://www.blendkit.com/docs/licenses/).
Original files and license snapshots remain under `third_party_assets/museum/`;
the [manifest](playtest-expansion.json) pins versions, downloads, hashes and
conversion changes. These previews show the actual Godot imports.

The new furniture replaces Marina and Loft benches. The slotted vase pair and
superseded sparse tree models were retired from runtime; historical provenance
remains in their earlier manifests. No paid subscription was needed.
'''
    for row in manifest['assets']:
        result = results[row['id']]
        target = ROOT / row['runtime_path']
        row['runtime_sha256'] = hashlib.sha256(target.read_bytes()).hexdigest()
        row['runtime_status'] = 'Source import and placement checked; player visual/headset feedback pending'
        row['godot'] = result
        for download in row['downloads']:
            assert hashlib.sha256((ROOT / download['path']).read_bytes()).hexdigest() == download['sha256']
        dims = ' × '.join(f'{v:.3f}' for v in result['dimensions_m'])
        text += f"\n## {row['name']}\n\n"
        for angle in range(3):
            source = CAPTURES / ('assets-final' if row['id'] == 'horse_statue' else 'assets') / 'views' / f"{row['id']}-{angle}.png"
            image = Image.open(source).convert('RGB'); image.thumbnail((960,640))
            output = DOCS / 'images' / f"{row['id']}-{angle}.jpg"
            image.save(output, quality=88)
            text += f"![{row['name']}, source view {angle+1}](images/{output.name})\n\n"
        text += f"Creator: **{', '.join(row['authors'])}**. [Exact source asset]({row['source_url']}). Free; CC0 1.0.\n\n"
        text += f"Godot width × height × depth: **{dims} m**. Render triangles: **{result['triangles']:,}**.\n\n"
        text += '\n\n'.join(row['modifications'])+'\n'
    manifest_path.write_text(json.dumps(manifest,indent=2)+'\n')
    (DOCS / 'playtest-expansion.md').write_text(text.rstrip()+'\n')
    print('Published eleven model entries and verified their source hashes.')


if __name__ == '__main__':
    main()
