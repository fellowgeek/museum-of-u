#!/usr/bin/env python3
"""Acquire the November sculpture rotation with pinned file and license evidence."""
from concurrent.futures import ThreadPoolExecutor
import json
from urllib.parse import urlencode
from uuid import uuid4

from fetch_museum_assets import RECORDS, SOURCES, api, base, save_download

LICENSE = 'https://www.blendkit.com/docs/licenses/'
FAQ = LICENSE + 'licensing-faq/'
# Catalog identifier, source, license, finished height (m), triangle budget.
SELECTION = [
    ('expressive_stone', 'f0d5cadb-7a1e-463a-bb19-3c7c90c657cb', 'royalty_free', .70, 22000),
    ('guadeloupe_wood', '951a04d9-2351-4c47-b1ef-c29617dabb42', 'royalty_free', 1.30, 30000),
    ('sad_woman', '32a52ea4-2997-4f16-9ffe-5d3bfb1479e3', 'royalty_free', 1.80, 27000),
    ('jungling', 'bf049fb2-dc12-48bf-8663-2ecd6e3a31f5', 'royalty_free', 1.85, 36000),
    ('tiki_stone', '019a73b5-eebe-4854-a34c-1f1511d90062', 'royalty_free', 1.38, 23000),
    ('salmacis', 'e809ab4d-2b70-4967-b015-d1bc0bd4859b', 'royalty_free', 1.28, 36000),
    ('canova_naiad', 'd4372df8-6b26-4b33-b7d7-22861b4bfc8d', 'royalty_free', .78, 36000),
    ('concrete_buddha', '1bc5075c-83c1-49cd-8280-12ad9e43798f', 'royalty_free', 1.30, 35000),
    ('wooden_elephant', 'b2eec10f-2920-4f60-9271-fca5c690029f', 'cc_zero', .86, 25000),
    ('bronze_ray', '50df2d82-3d9f-4e63-ad8b-e1d826e53bfb', 'cc_zero', .63, 20000),
]


def acquire(selection):
    key, asset_id, license_code, height, budget = selection
    query = urlencode({'query': 'asset_base_id:' + asset_id, 'page_size': 1, 'dict_parameters': 1})
    asset = api('https://www.blenderkit.com/api/v1/search/?' + query)['results'][0]
    if asset['assetBaseId'] != asset_id or not asset['isFree'] or asset['license'] != license_code:
        raise ValueError(f'{key}: catalog access or license changed')
    page = f'https://www.blendkit.com/asset-gallery-detail/{asset_id}/'
    row = base(key, asset['displayName'], 'Blendkit', page, LICENSE)
    row.update(kind='model', target_height_m=height, triangle_budget=budget, portable_materials=True,
               acquired_on='2026-11-17', authors=[asset['author']['fullName'].strip()],
               asset_base_id=asset_id, version_id=asset['id'], catalog_is_free=True, catalog_license=license_code)
    if license_code == 'royalty_free':
        row.update(license='Blendkit Royalty Free', distribution_conditions=
                   'Commercial use within a game. Do not redistribute standalone models. Distributed games must prevent direct asset extraction.')
    files = {f['fileType']: f for f in asset['files']}
    file = files.get('resolution_1K', files['blend'])
    location = api(file['downloadUrl'] + '?scene_uuid=' + str(uuid4()))
    folder = SOURCES / 'blenderkit' / key
    record = save_download(folder, 'source.blend', location['filePath'], file['fileUploadSize'], record_url=False)
    record.update(file_id=file['uuid'], file_type=file['fileType'], download_endpoint=file['downloadUrl'])
    row.update(downloads=[record], source_entry=record['path'])
    (folder / 'provenance.json').write_text(json.dumps(row, indent=2) + '\n')
    print('Acquired', key, license_code, record['bytes'], flush=True)
    return row


if __name__ == '__main__':
    manifest = RECORDS / 'sculpture-rotation.json'
    if manifest.exists():
        raise SystemExit('The acquisition manifest already exists.')
    policies = [save_download(SOURCES / 'licenses', f'blendkit-{name}-2026-11-17.html', url)
                for name, url in [('licenses', LICENSE), ('games-faq', FAQ)]]
    with ThreadPoolExecutor(max_workers=3) as pool:
        rows = list(pool.map(acquire, SELECTION))
    manifest.write_text(json.dumps({'version': 1, 'license_evidence': policies, 'assets': rows}, indent=2) + '\n')
