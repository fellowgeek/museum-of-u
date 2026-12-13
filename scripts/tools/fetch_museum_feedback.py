#!/usr/bin/env python3
"""Acquire the reviewed free BlenderKit bookmarks without account credentials."""
import concurrent.futures
import json
import urllib.parse
import uuid

from fetch_museum_assets import ROOT, SOURCES, api, base, save_download

# Explicit selection: Royalty Free allows use in the game, not asset redistribution.
SELECTION = {
    'venus_statue': ('235fab8c-fda5-4e81-9397-f093a311753e', 2.1, 30000),
    'bathing_goddess': ('58a9f366-ba09-4203-bf87-a0b712bda37b', 1.9, 20000),
    'seated_sculpture': ('af5c313d-ad55-46bd-b29d-01405bc312b2', 1.2, 20000),
    'female_bust': ('73ab4b39-db8d-4684-87ad-c300335c6f46', 1.05, 30000),
    'taihu_stone': ('357a30f1-4fc6-46cf-8bff-ee74d083fdee', 1.6, 30000),
    'alba_ceramics': ('fdfec0a5-4ec5-44b5-a729-5c8e41e0964e', .65, 20000),
    'calathea_plant': ('e6ddf713-19bd-4fff-9ac8-f157509f4858', 1.1, 30000),
    'monstera_plant': ('65ea3e91-b091-4f2c-97a4-d118c594a537', 1.5, 40000),
}


def acquire(item):
    name, (base_id, height, budget) = item
    query = urllib.parse.urlencode({'query': 'asset_base_id:' + base_id,
                                   'page_size': 1, 'dict_parameters': 1})
    asset = api('https://www.blenderkit.com/api/v1/search/?' + query)['results'][0]
    assert asset['assetBaseId'] == base_id and asset['isFree']
    assert asset['license'] == 'royalty_free'
    row = base(name, asset['name'], 'BlenderKit',
               'https://www.blendkit.com/asset-gallery-detail/' + base_id + '/',
               'https://www.blendkit.com/docs/licenses/')
    row.update(license='BlenderKit Royalty Free', kind='model',
               acquired_on='2026-11-14', authors=[asset['author']['fullName']],
               asset_base_id=base_id, version_id=asset['id'], catalog_is_free=True,
               catalog_license=asset['license'], target_height_m=height,
               triangle_budget=budget, portable_materials=True,
               distribution_conditions='Use within the game; no standalone model/asset-pack redistribution. Game assets must not be easily extractable. Local evaluation only until release protection is resolved.')
    files = asset['files']
    file = next((f for f in files if f['fileType'] == 'resolution_1K'),
                next(f for f in files if f['fileType'] == 'blend'))
    download = api(file['downloadUrl'] + '?scene_uuid=' + str(uuid.uuid4()))
    folder = SOURCES / 'blenderkit' / name
    record = save_download(folder, 'source.blend', download['filePath'],
                           file['fileUploadSize'], record_url=False)
    record.update(download_endpoint=file['downloadUrl'], file_id=file['uuid'])
    row['downloads'] = [record]
    row['source_entry'] = record['path']
    if name == 'alba_ceramics':
        row.update(exclude_objects=['Book.001'], ground_parts=True)
    (folder / 'provenance.json').write_text(json.dumps(row, indent=2) + '\n')
    return row


if __name__ == '__main__':
    manifest = ROOT / 'docs/assets/museum/playtest-feedback.json'
    if manifest.exists():
        raise SystemExit('Manifest exists; preserve acquired provenance.')
    policies = []
    for name, url in [('blenderkit-2026-11-14', 'https://www.blendkit.com/docs/licenses/'),
                      ('blenderkit-faq-2026-11-14', 'https://www.blendkit.com/docs/licenses/licensing-faq/')]:
        policies.append(save_download(SOURCES / 'licenses', name + '.html', url))
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        rows = list(pool.map(acquire, SELECTION.items()))
    soil = next(a for a in json.loads((ROOT / 'docs/assets/museum/refinement.json').read_text())['assets']
                if a['id'] == 'Ground048')
    soil.update(tile_size_m=[4.5, 4.5], normal_strength=.3,
                albedo_tint=[.65, .60, .55, 1],
                modifications=['Retained CC0 dirt maps; enlarged texture scale from 1.4 m to 4.5 m, reduced normal strength to 0.3 and darkened the soil tint.'])
    rows.append(soil)
    manifest.write_text(json.dumps({'version': 1, 'license_evidence': policies,
                                   'assets': rows}, indent=2) + '\n')
    print('ACQUIRED', len(rows), 'reviewed free BlenderKit assets')
