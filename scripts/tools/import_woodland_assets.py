"""Convert woodland models or generate Sapling silver birches in Blender 5.2."""
import ast
import importlib
import json
import random
import struct
import sys
from pathlib import Path

import bpy
import bmesh
from mathutils import Matrix, Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from import_museum_assets import bounds, image_node, portable_material, simple_material

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / 'third_party_assets/museum/blenderkit'
OUTPUT = ROOT / 'assets/models/museum/woodland'


def mesh_object(name, mesh):
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    return obj


def select(obj):
    bpy.ops.object.select_all(action='DESELECT')
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj


def reduce(obj, triangles):
    obj.data.calc_loop_triangles()
    mod = obj.modifiers.new('Woodland mesh budget', 'DECIMATE')
    mod.ratio = min(1, triangles / max(1, len(obj.data.loop_triangles)))
    select(obj)
    bpy.ops.object.modifier_apply(modifier=mod.name)


def bake_spray(mesh, path):
    """Photograph a single source twig from above for a folded foliage card."""
    original_scene = bpy.context.window.scene
    scene = bpy.data.scenes.new('Spray bake')
    bpy.context.window.scene = scene
    twig = mesh_object('Source spray', mesh)
    low, high = bounds([twig])
    center = (high + low) * .5
    camera = bpy.data.cameras.new('Orthographic')
    rig = bpy.data.objects.new('Camera', camera)
    scene.collection.objects.link(rig)
    rig.location = (center.x, center.y, high.z + 2.0)
    camera.type = 'ORTHO'
    camera.ortho_scale = max(high.x - low.x, high.y - low.y) * 1.025
    scene.camera = rig
    scene.world = bpy.data.worlds.new('Diffuse skylight')
    scene.world.use_nodes = True
    scene.world.node_tree.nodes['Background'].inputs[0].default_value = (1, 1, 1, 1)
    scene.world.node_tree.nodes['Background'].inputs[1].default_value = 1.35
    scene.render.engine = 'CYCLES'
    scene.cycles.samples = 8
    scene.render.film_transparent = True
    scene.render.resolution_x = scene.render.resolution_y = 384
    scene.render.resolution_percentage = 100
    scene.view_settings.view_transform = 'Standard'
    scene.render.image_settings.color_mode = 'RGBA'
    scene.render.filepath = str(path)
    bpy.ops.render.render(write_still=True)
    corners = ((high.x-low.x) / camera.ortho_scale, (high.y-low.y) / camera.ortho_scale)
    bpy.context.window.scene = original_scene
    return corners


def canopy(key):
    maple = key == 'ahorn_tree'
    host = 'leafs.001' if maple else 'fir_tree_01_b'
    deps = bpy.context.evaluated_depsgraph_get()
    rng = random.Random(1930)
    sprays = []
    prototypes = {}
    for item in deps.object_instances:
        if not item.is_instance or not item.parent or item.parent.name != host:
            continue
        data = item.object.data
        if maple:
            if rng.random() > .37:
                continue
        elif len(data.materials) != 1 or data.materials[0].name != 'fir_tree_01_twig':
            continue
        identity = data.as_pointer()
        if identity not in prototypes:
            prototypes[identity] = (data.copy(), [Vector(c) for c in item.object.bound_box])
        sprays.append((item.matrix_world.copy(), identity))
    prototype = max((m for m, _ in prototypes.values()), key=lambda m: len(m.polygons))
    baked = SOURCE / key / 'spray.png'
    uv_span = bake_spray(prototype, baked)
    material = simple_material(key + ' spray cutout', (1, 1, 1), .84)
    shader = material.node_tree.nodes['Principled BSDF']
    image = bpy.data.images.load(str(baked))
    tex = image_node(material, image, 'Baked spray')
    material.node_tree.links.new(tex.outputs['Color'], shader.inputs['Base Color'])
    material.node_tree.links.new(tex.outputs['Alpha'], shader.inputs['Alpha'])
    material.use_backface_culling = False

    vertices, faces, coords = [], [], []
    for transform, identity in sprays:
        box = prototypes[identity][1]
        lo = Vector([min(p[i] for p in box) for i in range(3)])
        hi = Vector([max(p[i] for p in box) for i in range(3)])
        mid = (lo + hi) / 2
        size = (hi - lo) * (1.22 if maple else 1.28)
        start = len(vertices)
        for y in (-.5, .5):
            for x in (-.5, 0, .5):
                point = mid + Vector((x * size.x, y * size.y, (.22 - abs(x)) * size.z))
                vertices.append(transform @ point)
                coords.append((.5 + x * uv_span[0], .5 + y * uv_span[1]))
        for i in (0, 1):
            faces.append(tuple(start + j + i for j in (0, 1, 4, 3)))
    cards = bpy.data.meshes.new('Folded sprays')
    cards.from_pydata(vertices, [], faces)
    cards.materials.append(material)
    uv = cards.uv_layers.new()
    for loop in cards.loops:
        uv.data[loop.index].uv = coords[loop.vertex_index]

    source = bpy.data.objects['Ahorn tree' if maple else host]
    evaluated = source.evaluated_get(bpy.context.evaluated_depsgraph_get())
    trunk = mesh_object('Trunk and branches', bpy.data.meshes.new_from_object(evaluated))
    trunk.data.transform(source.matrix_world)
    # Geometry Nodes supplies three-component corner UVs on the fir. glTF needs
    # a real two-component UV layer on the active mesh before joining the sprays.
    if not trunk.data.uv_layers:
        attribute = trunk.data.attributes.get('UVMap')
        coords = [tuple(v.vector[:2]) for v in attribute.data]
        trunk.data.attributes.remove(attribute)
        uv = trunk.data.uv_layers.new(name='UVMap')
        for loop, coord in zip(uv.data, coords):
            loop.uv = coord
    for slot in trunk.material_slots:
        if slot.material:
            slot.material = portable_material(slot.material)
    if maple:
        # The artist's planting plane is Z=0. Several modeled roots reach 3.3 m
        # below it; grounding on their tips leaves the root collar in the air.
        bm = bmesh.new()
        bm.from_mesh(trunk.data)
        bmesh.ops.bisect_plane(bm, geom=list(bm.verts)+list(bm.edges)+list(bm.faces),
                               plane_co=Vector((0,0,-.025)), plane_no=Vector((0,0,1)),
                               clear_inner=True)
        bm.to_mesh(trunk.data)
        bm.free()
    reduce(trunk, 17000 if maple else 8200)
    return [trunk, mesh_object('Foliage', cards)]


def ground_cover(key):
    names = {'fern': 'fern_02_c', 'high_grass': 'High grass clump', 'moss_stone': 'Rock Mossy Ground'}
    src = bpy.data.objects[names[key]]
    obj = mesh_object(key + ' woodland', src.data.copy())
    obj.data.transform(src.matrix_world)
    for slot in obj.material_slots:
        slot.material = portable_material(slot.material)
    if key == 'high_grass':
        mat = obj.material_slots[0].material
        tex = next(n for n in mat.node_tree.nodes if n.label == 'Base Color')
        mat.node_tree.links.new(tex.outputs['Alpha'], mat.node_tree.nodes['Principled BSDF'].inputs['Alpha'])
        mat.name += ' cutout'
        # The source is a seven-centimeter tuft of individually modeled blades.
        obj.data.transform(Matrix.Scale(4.5, 4))
    if key == 'moss_stone':
        reduce(obj, 950)
    return [obj]


def export(key):
    bpy.ops.wm.open_mainfile(filepath=str(SOURCE / key / 'source_1k.blend'), load_ui=False, use_scripts=False)
    objects = canopy(key) if key in ('ahorn_tree', 'fir_tree') else ground_cover(key)
    write_model(key, objects)


def deadwood():
    for key, budget in [('dead_tree_trunk', 7600), ('tree_stump_01', 5000)]:
        path = SOURCE.parent / 'polyhaven' / key / (key + '_1k.gltf')
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.gltf(filepath=str(path))
        obj, = [item for item in bpy.context.scene.objects if item.type == 'MESH']
        select(obj)
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        reduce(obj, budget)
        write_model(key, [obj])


def write_model(key, objects):
    select(objects[0])
    for obj in objects:
        obj.select_set(True)
    if len(objects) > 1:
        bpy.ops.object.join()
    model = objects[0]
    low, high = bounds([model])
    model.data.transform(Matrix.Translation((-(low.x + high.x)/2, -(low.y + high.y)/2, -low.z)))
    model.name = 'Woodland ' + key
    path = OUTPUT / (key + '.glb')
    bpy.ops.export_scene.gltf(filepath=str(path), export_format='GLB', use_selection=True,
                              export_animations=False, export_cameras=False, export_lights=False)
    data = path.read_bytes()
    length = struct.unpack_from('<I', data, 12)[0]
    doc = json.loads(data[20:20+length])
    for primitive in doc['meshes'][0]['primitives']:
        material = doc['materials'][primitive['material']]
        if 'baseColorTexture' in material.get('pbrMetallicRoughness', {}):
            assert 'TEXCOORD_0' in primitive['attributes'], (key, material['name'])
    for material in doc['materials']:
        if 'cutout' in material['name']:
            material.update(alphaMode='MASK', alphaCutoff=.33, doubleSided=True)
    encoded = json.dumps(doc, separators=(',', ':')).encode()
    encoded += b' ' * (-len(encoded) % 4)
    binary = data[20+length:]
    path.write_bytes(struct.pack('<IIIII', 0x46546C67, 2, 20+len(encoded)+len(binary), len(encoded), 0x4E4F534A)
                     + encoded + binary)
    model.data.calc_loop_triangles()
    print('WOODLAND_EXPORT', key, len(model.data.loop_triangles), list(high-low), flush=True)


def birches():
    """Generate two light-canopied specimens with the Silver Birch preset from Sapling 1.0."""
    module = next(a.module for a in bpy.context.preferences.addons if a.module.endswith('.sapling_tree_gen'))
    location = Path(importlib.import_module(module).__file__).parent
    preset = ast.literal_eval((location / 'presets/silver_birch.py').read_text())
    properties = bpy.ops.curve.tree_add.get_rna_type().properties
    for seed in (23, 47):
        bpy.ops.object.select_all(action='SELECT')
        bpy.ops.object.delete(use_global=False)
        params = {k: v for k, v in preset.items() if k in properties}
        params.update(seed=seed, scale=8.8, scaleV=0.0, branches=(0,21,16,0),
                      curveRes=(8,6,4,1), leaves=19, leafScale=.135, resU=2,
                      makeMesh=True, leafMaterial=False, useRig=False)
        assert bpy.ops.curve.tree_add(**params) == {'FINISHED'}
        stem, leaves = bpy.data.objects['tree'], bpy.data.objects['leaves']
        stem.data.materials.clear()
        stem.data.materials.append(simple_material('Birch bark', (.69,.66,.55)))
        leaves.data.materials.clear()
        leaves.data.materials.append(simple_material('Birch leaves', (.23,.33,.085)))
        # Retain complete modeled leaves; simplify only the branching scaffold.
        reduce(stem, 3900)
        for obj in [stem, leaves]:
            matrix = obj.matrix_world.copy()
            obj.parent = None
            obj.matrix_world = Matrix.Identity(4)
            obj.data.transform(matrix)
        write_model('silver_birch_%d' % seed, [stem, leaves])


if __name__ == '__main__':
    OUTPUT.mkdir(parents=True, exist_ok=True)
    if '--birch' in sys.argv:
        birches()
    elif '--deadwood' in sys.argv:
        deadwood()
    else:
        for asset in ('fir_tree', 'ahorn_tree', 'fern', 'high_grass', 'moss_stone'):
            export(asset)
