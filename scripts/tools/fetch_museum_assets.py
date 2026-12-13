#!/usr/bin/env python3
"""Acquire the curated, free CC0 museum starter set with pinned provenance."""
import concurrent.futures
import hashlib
import json
from pathlib import Path
import urllib.parse
import urllib.request
import uuid
import zipfile

ROOT = Path(__file__).resolve().parents[2]
SOURCES = ROOT / 'third_party_assets/museum'
RECORDS = ROOT / 'docs/assets/museum'
USER_AGENT = 'BlenderKit'
PH_MODELS = ['marble_bust_01', 'potted_plant_02', 'ceramic_vase_01', 'planter_pot_clay']
MATERIALS = ['Marble012', 'PaintedPlaster017', 'Concrete034']
BK_MODELS = {'garden_statue': 'aeb4f866-cb00-4617-843d-d92507e6f5f1',
             'decorative_tree': 'c8af7417-b4d3-4cff-8a7a-b0afdb5a577f'}


def fetch(url):
    request = urllib.request.Request(url, headers={'User-Agent': USER_AGENT})
    with urllib.request.urlopen(request, timeout=90) as response:
        return response.read()


def api(url):
    return json.loads(fetch(url))


def save_download(folder, relative, url, expected_size=None, md5=None, record_url=True):
    path = (folder / relative).resolve()
    assert path.is_relative_to(folder.resolve()), relative
    path.parent.mkdir(parents=True, exist_ok=True)
    data = fetch(url)
    if expected_size is not None:
        assert len(data) == expected_size, (relative, len(data), expected_size)
    if md5:
        assert hashlib.md5(data).hexdigest() == md5, relative
    path.write_bytes(data)
    record = {'path': str(path.relative_to(ROOT)), 'bytes': len(data),
              'sha256': hashlib.sha256(data).hexdigest()}
    if record_url:
        record['download_url'] = url
    return record


def base(asset_id, name, provider, source_url, license_url):
    return {'id': asset_id, 'name': name, 'provider': provider, 'source_url': source_url,
            'license': 'CC0-1.0', 'license_url': license_url, 'free': True,
            'commercial_use': True, 'attribution_required': False,
            'acquired_on': '2026-11-12', 'runtime_status': 'downloaded; import pending',
            'downloads': []}


def polyhaven(asset_id):
    info = api('https://api.polyhaven.com/info/' + asset_id)
    files = api('https://api.polyhaven.com/files/' + asset_id)
    folder = SOURCES / 'polyhaven' / asset_id
    row = base(asset_id, info['name'], 'Poly Haven', 'https://polyhaven.com/a/' + asset_id,
               'https://polyhaven.com/license')
    row['authors'] = list(info.get('authors', {}))
    row['kind'] = 'model' if asset_id in PH_MODELS else 'sky'
    file = files['gltf']['2k']['gltf'] if row['kind'] == 'model' else files['hdri']['2k']['hdr']
    selected = {Path(urllib.parse.urlparse(file['url']).path).name: file,
                **file.get('include', {})}
    for relative, item in selected.items():
        row['downloads'].append(save_download(folder, relative, item['url'], item['size'], item.get('md5')))
    row['source_entry'] = row['downloads'][0]['path']
    return row


def ambient(asset_id):
    payload = api('https://ambientcg.com/api/v2/full_json?include=downloadData&id=' + asset_id)
    asset = next(a for a in payload['foundAssets'] if a['assetId'] == asset_id)
    files = asset['downloadFolders']['default']['downloadFiletypeCategories']['zip']['downloads']
    file = next(f for f in files if f['attribute'] == '2K-JPG')
    folder = SOURCES / 'ambientcg' / asset_id
    row = base(asset_id, asset['displayName'], 'ambientCG', asset['shortLink'],
               'https://docs.ambientcg.com/license/')
    row.update(kind='material', authors=['ambientCG'],
               dimensions_cm=[asset.get('dimensionX'), asset.get('dimensionY')])
    row['downloads'].append(save_download(folder, file['fileName'], file['downloadLink'], file['size']))
    with zipfile.ZipFile(folder / file['fileName']) as archive:
        for entry in archive.infolist():
            target = (folder / 'maps' / entry.filename).resolve()
            assert target.is_relative_to((folder / 'maps').resolve()), entry.filename
        archive.extractall(folder / 'maps')
    row['source_entry'] = str((folder / 'maps').relative_to(ROOT))
    return row


def blenderkit(pair):
    asset_id, base_id = pair
    query = urllib.parse.urlencode({'query': f'asset_base_id:{base_id} is_free:true license:cc_zero',
                                    'page_size': 1, 'dict_parameters': 1})
    asset = api('https://www.blenderkit.com/api/v1/search/?' + query)['results'][0]
    assert asset['assetBaseId'] == base_id and asset['isFree'] and asset['license'] == 'cc_zero'
    row = base(asset_id, asset['name'], 'BlenderKit',
               'https://www.blendkit.com/asset-gallery-detail/' + base_id + '/',
               'https://www.blendkit.com/docs/licenses/')
    row.update(kind='model', authors=[asset['author']['fullName']],
               asset_base_id=base_id, version_id=asset['id'], catalog_is_free=asset['isFree'],
               catalog_license=asset['license'])
    # The 1K packed Blender source avoids importing full-resolution texture payloads.
    file = next(f for f in asset['files'] if f['fileType'] == 'resolution_1K')
    response = api(file['downloadUrl'] + '?scene_uuid=' + str(uuid.uuid4()))
    folder = SOURCES / 'blenderkit' / asset_id
    row['downloads'].append(save_download(folder, 'source_1k.blend', response['filePath'],
                                          file['fileUploadSize'], record_url=False))
    row['downloads'][0]['download_endpoint'] = file['downloadUrl']
    row['downloads'][0]['file_id'] = file['uuid']
    row['source_entry'] = row['downloads'][0]['path']
    return row


def main():
    RECORDS.mkdir(parents=True, exist_ok=True)
    SOURCES.mkdir(parents=True, exist_ok=True)
    manifest = RECORDS / 'manifest.json'
    if manifest.exists():
        raise SystemExit('Manifest already exists; review it before replacing acquired provenance.')
    policies = [('polyhaven', 'https://polyhaven.com/license'),
                ('ambientcg', 'https://docs.ambientcg.com/license/'),
                ('blenderkit', 'https://www.blendkit.com/docs/licenses/'),
                ('cc0', 'https://creativecommons.org/publicdomain/zero/1.0/legalcode.txt')]
    evidence = []
    for name, url in policies:
        evidence.append(save_download(SOURCES / 'licenses', name + ('.txt' if name == 'cc0' else '.html'), url))
    jobs = [(polyhaven, name) for name in PH_MODELS + ['kloofendal_48d_partly_cloudy_puresky']]
    jobs += [(ambient, name) for name in MATERIALS] + [(blenderkit, pair) for pair in BK_MODELS.items()]
    rows = []
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        futures = [pool.submit(function, argument) for function, argument in jobs]
        for future in concurrent.futures.as_completed(futures):
            row = future.result()
            rows.append(row)
            (SOURCES / (row['id'] + '.json')).write_text(json.dumps(row, indent=2) + '\n')
            print('Acquired', row['id'], sum(f['bytes'] for f in row['downloads']), 'bytes', flush=True)
    data = {'version': 1, 'license_evidence': evidence, 'assets': sorted(rows, key=lambda r: r['id'])}
    manifest.write_text(json.dumps(data, indent=2) + '\n')
    (SOURCES / 'manifest.json').write_text(manifest.read_text())
    print('Complete:', len(rows), 'free CC0 assets; no account or payment required.')


if __name__ == '__main__':
    main()
