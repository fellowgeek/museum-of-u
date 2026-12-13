"""Publish provenance and actual Godot views for the sourced backstage furniture."""
import hashlib
import json
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
DOCS = ROOT / 'docs/assets/museum'
CAPTURES = ROOT / 'captures/museum-viewing-space/assets'


def main():
    path = DOCS / 'backstage.json'
    manifest = json.loads(path.read_text())
    results = {r['id']: r for r in json.loads((CAPTURES / 'import-results.json').read_text())}
    text = '''# Backstage furniture and lighting

Eight free BlenderKit assets acquired on November 14, 2026. Every pinned
version reported `isFree=true` and `license=cc_zero`; CC0 permits commercial
use, modification and redistribution. The [manifest](backstage.json) records
creators, exact versions, source checksums, conversion details and runtime paths.
No account credentials or paid plan were needed for acquisition.

These are sourced models, replacing the procedural service shelves and workbench.
They furnish the larger storage and preparation rooms and the connecting back
hall. Original files remain under `third_party_assets/museum/blenderkit/`.
The views below are actual Godot renders. Lamp orientation was corrected before
normalizing dimensions; materials retain their source color maps. Player
appearance and navigation confirmation remain pending.
'''
    for row in manifest['assets']:
        assert row['catalog_is_free'] and row['catalog_license'] == 'cc_zero'
        result = results[row['id']]
        for download in row['downloads']:
            assert hashlib.sha256((ROOT / download['path']).read_bytes()).hexdigest() == download['sha256']
        row['runtime_sha256'] = hashlib.sha256((ROOT / row['runtime_path']).read_bytes()).hexdigest()
        row['godot'] = result
        row['runtime_status'] = 'Source import checked; player appearance confirmation pending'
        text += f"\n## {row['name']}\n\n"
        for angle in range(3):
            image = Image.open(CAPTURES / 'views' / f"{row['id']}-{angle}.png").convert('RGB')
            image.thumbnail((960, 640))
            output = DOCS / 'images' / f"backstage-{row['id']}-{angle}.jpg"
            image.save(output, quality=88)
            text += f"![{row['name']}, source view {angle + 1}](images/{output.name})\n\n"
        text += f"Creator: **{', '.join(row['authors'])}**. [Exact source]({row['source_url']}). Free; **CC0**.\n\n"
        dimensions = ' × '.join(f'{value:.3f}' for value in result['dimensions_m'])
        text += f"Godot width × height × depth: **{dimensions} m**. Render triangles: **{result['triangles']:,}**.\n\n"
        text += '\n\n'.join(row['modifications']) + '\n'
    path.write_text(json.dumps(manifest, indent=2) + '\n')
    (DOCS / 'backstage.md').write_text(text.rstrip() + '\n')
    print('CATALOG PASS: eight free CC0 BlenderKit assets; original hashes verified')


if __name__ == '__main__':
    main()
