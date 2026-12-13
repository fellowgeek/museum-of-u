"""Prepare acquired 2K museum PBR surfaces and the HDR sky; preserve source files."""
import json
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MANIFEST = ROOT / 'docs/assets/museum/manifest.json'


def main():
    data = json.loads(MANIFEST.read_text())
    for row in data['assets']:
        if row['kind'] == 'material':
            target = ROOT / 'assets/materials/museum' / row['id']
            target.mkdir(parents=True, exist_ok=True)
            source = ROOT / row['source_entry']
            for name, suffix in [('albedo', 'Color'), ('normal', 'NormalGL'), ('roughness', 'Roughness')]:
                shutil.copyfile(source / f"{row['id']}_2K-JPG_{suffix}.jpg", target / f'{name}.jpg')
            width, height = row.get('tile_size_m', [1, 1])
            strength = row.get('normal_strength', 0.35 if row['id'] == 'PaintedPlaster017' else 0.7)
            tint = ', '.join(str(v) for v in row.get('albedo_tint', [1, 1, 1, 1]))
            base = target.relative_to(ROOT).as_posix()
            resources = '\n'.join(f'[ext_resource type="Texture2D" path="res://{base}/{name}.jpg" id="{index}"]' for index, name in enumerate(['albedo', 'normal', 'roughness'], 1))
            (target / 'material.tres').write_text(f'''[gd_resource type="StandardMaterial3D" load_steps=4 format=3]

{resources}

[resource]
resource_name = "{row['name']}"
albedo_texture = ExtResource("1")
albedo_color = Color({tint})
normal_enabled = true
normal_texture = ExtResource("2")
normal_scale = {strength}
roughness_texture = ExtResource("3")
roughness_texture_channel = 0
uv1_triplanar = true
uv1_world_triplanar = true
uv1_scale = Vector3({1/width:.6f}, {1/height:.6f}, {1/height:.6f})
''')
            row['runtime_path'] = str((target / 'material.tres').relative_to(ROOT))
        elif row['kind'] == 'sky':
            target = ROOT / 'assets/textures/museum/partly_cloudy_2k.hdr'
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(ROOT / row['source_entry'], target)
            row['runtime_path'] = str(target.relative_to(ROOT))
    MANIFEST.write_text(json.dumps(data, indent=2) + '\n')


if __name__ == '__main__':
    main()
