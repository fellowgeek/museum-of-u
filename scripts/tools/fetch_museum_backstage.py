#!/usr/bin/env python3
"""Acquire the reviewed CC0 BlenderKit furnishings for museum service rooms."""
import concurrent.futures
import json
import urllib.parse
import uuid

from fetch_museum_assets import ROOT, SOURCES, api, base, save_download

SELECTION = {
    'archive_shelves': ('9856c0f5-7f9e-4816-ac55-e5bb9a3ab549', 2.14, 12000),
    'drawer_cabinet': ('a72c3522-de00-4f16-b157-859eaa4c6816', 1.88, 12000),
    'tool_cart': ('7a24488c-51e5-43b1-be40-fa7a5a2f29cc', .965, 18000),
    'storage_cart': ('c9448c66-cbf0-468a-972e-a6d462e454f3', 1.377, 16000),
    'wooden_crate': ('95fe07b0-20e2-4e4c-8855-c7e420fd44b0', .65, 10000),
    'preparation_table': ('f400c5a1-8bb7-41a1-9fef-99aa67ea9680', .95, 14000),
    'industrial_pendant': ('4a8af280-5806-45f6-9b09-afaa925c1fad', .9, 10000),
    'industrial_wall_lamp': ('95b63d06-e83e-4788-ba4b-a310786ce7f0', .55, 10000),
}


def acquire(item):
    name, (base_id, height, budget) = item
    query = urllib.parse.urlencode({'query': 'asset_base_id:' + base_id,
                                   'page_size': 1, 'dict_parameters': 1})
    asset = api('https://www.blenderkit.com/api/v1/search/?' + query)['results'][0]
    assert asset['assetBaseId'] == base_id and asset['isFree']
    assert asset['license'] == 'cc_zero'
    row = base(name, asset['name'], 'BlenderKit',
               'https://www.blendkit.com/asset-gallery-detail/' + base_id + '/',
               'https://creativecommons.org/publicdomain/zero/1.0/')
    row.update(license='CC0', kind='model', acquired_on='2026-11-14',
               authors=[asset['author']['fullName']], asset_base_id=base_id,
               version_id=asset['id'], catalog_is_free=True,
               catalog_license=asset['license'], target_height_m=height,
               triangle_budget=budget, portable_materials=True,
               distribution_conditions='CC0: commercial use, modification and redistribution permitted.')
    file = next((f for f in asset['files'] if f['fileType'] == 'resolution_1K'),
                next(f for f in asset['files'] if f['fileType'] == 'blend'))
    download = api(file['downloadUrl'] + '?scene_uuid=' + str(uuid.uuid4()))
    folder = SOURCES / 'blenderkit' / name
    record = save_download(folder, 'source.blend', download['filePath'],
                           file['fileUploadSize'], record_url=False)
    record.update(download_endpoint=file['downloadUrl'], file_id=file['uuid'])
    if name == 'industrial_pendant':
        row['rotation_x_degrees'] = 180
    elif name == 'industrial_wall_lamp':
        row['rotation_x_degrees'] = 90
    row['downloads'] = [record]
    row['source_entry'] = record['path']
    (folder / 'provenance.json').write_text(json.dumps(row, indent=2) + '\n')
    return row


if __name__ == '__main__':
    manifest = ROOT / 'docs/assets/museum/backstage.json'
    if manifest.exists():
        raise SystemExit('Manifest exists; preserve acquired provenance.')
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        rows = list(pool.map(acquire, SELECTION.items()))
    manifest.write_text(json.dumps({'version': 1, 'assets': rows}, indent=2) + '\n')
    print('ACQUIRED', len(rows), 'reviewed free CC0 BlenderKit assets')
