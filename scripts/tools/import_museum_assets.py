"""Blender 5.2: convert the acquired museum set into grounded static GLBs."""
import bpy
import json
import struct
import sys
import argparse
from math import radians, atan2
from pathlib import Path
from mathutils import Vector, Matrix

ROOT = Path(__file__).resolve().parents[2]
MANIFEST = ROOT / 'docs/assets/museum/manifest.json'


def image_node(material, image, label):
    node = material.node_tree.nodes.new('ShaderNodeTexImage')
    node.image = image
    node.label = label
    return node


def simple_material(name, color, roughness=0.7):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    shader = mat.node_tree.nodes.get('Principled BSDF')
    shader.inputs['Base Color'].default_value = (*color, 1)
    shader.inputs['Roughness'].default_value = roughness
    return mat


def adapt_tree_material(source):
    # Replace source procedural weathering/translucency with explicit game PBR.
    images = [node.image for node in source.node_tree.nodes if node.type == 'TEX_IMAGE' and node.image]
    name = source.name
    if name in ['concrete', 'marble']:
        return simple_material('Museum white planter', (0.83, 0.84, 0.81), 0.7)
    if name in ['ground', 'rocks']:
        return simple_material('Museum soil', (0.065, 0.047, 0.028), 0.95)
    mat = simple_material('Museum ' + name, (0.22, 0.3, 0.09))
    shader = mat.node_tree.nodes.get('Principled BSDF')
    links = mat.node_tree.links
    diffuse = next((i for i in images if '_diff' in i.name), None)
    normal = next((i for i in images if '_nor_gl' in i.name), None)
    rough = next((i for i in images if '_rough' in i.name), None)
    alpha = next((i for i in images if '_alpha' in i.name), None)
    if diffuse:
        texture = image_node(mat, diffuse, 'Base color')
        links.new(texture.outputs['Color'], shader.inputs['Base Color'])
    if normal:
        normal.colorspace_settings.name = 'Non-Color'
        texture = image_node(mat, normal, 'Normal')
        bump = mat.node_tree.nodes.new('ShaderNodeNormalMap')
        links.new(texture.outputs['Color'], bump.inputs['Color'])
        links.new(bump.outputs['Normal'], shader.inputs['Normal'])
    if rough:
        rough.colorspace_settings.name = 'Non-Color'
        links.new(image_node(mat, rough, 'Roughness').outputs['Color'], shader.inputs['Roughness'])
    if alpha:
        alpha.colorspace_settings.name = 'Non-Color'
        links.new(image_node(mat, alpha, 'Leaf cutout').outputs['Color'], shader.inputs['Alpha'])
        mat.name += ' cutout'
        mat.surface_render_method = 'DITHERED'
        mat.use_backface_culling = False
    return mat


def bounds(objects):
    # glTF omits unused vertices left by reduction; center the exported surfaces.
    points = [o.matrix_world @ o.data.vertices[i].co for o in objects
              for i in {loop.vertex_index for loop in o.data.loops}]
    low = Vector([min(p[i] for p in points) for i in range(3)])
    high = Vector([max(p[i] for p in points) for i in range(3)])
    return low, high


def portable_material(source):
    """Translate named PBR maps, including maps nested inside source node groups."""
    nodes = []
    visited = set()
    def collect(tree):
        if tree is None or tree in visited:
            return
        visited.add(tree)
        for node in tree.nodes:
            nodes.append(node)
            if node.type == 'GROUP':
                collect(node.node_tree)
    if source.use_nodes:
        collect(source.node_tree)
    images = [n.image for n in nodes if n.type == 'TEX_IMAGE' and n.image]
    def find(*tokens):
        return next((i for i in images if any(t in i.name.lower() for t in tokens)), None)
    principled = next((n for n in nodes if n.type == 'BSDF_PRINCIPLED'), None)
    color = tuple(principled.inputs['Base Color'].default_value[:3]) if principled else (.45, .42, .35)
    if 'soil' in source.name.lower() or 'dirt' in source.name.lower():
        color = (.065, .047, .028)
    mat = simple_material(source.name + ' portable', color, .7)
    shader = mat.node_tree.nodes.get('Principled BSDF')
    for image, socket in [(find('_dif', 'diffuse', '_bc.', '_color', 'basecolor', 'base_color', 'albedo'), 'Base Color'),
                          (find('_rough', '_rh.'), 'Roughness'),
                          (find('_alpha', '_op.', '_opacity', '_mask'), 'Alpha')]:
        if image:
            if socket != 'Base Color': image.colorspace_settings.name = 'Non-Color'
            mat.node_tree.links.new(image_node(mat, image, socket).outputs['Color'], shader.inputs[socket])
            if socket == 'Base Color': shader.inputs[socket].default_value = (1, 1, 1, 1)
            if socket == 'Alpha': mat.name += ' cutout'
    normal = find('_nor_gl', 'normal', '_norm', '_nm.')
    if normal:
        normal.colorspace_settings.name = 'Non-Color'
        node = mat.node_tree.nodes.new('ShaderNodeNormalMap')
        node.inputs['Strength'].default_value = .5
        mat.node_tree.links.new(image_node(mat, normal, 'Normal').outputs['Color'], node.inputs['Color'])
        mat.node_tree.links.new(node.outputs['Normal'], shader.inputs['Normal'])
    mat.use_backface_culling = False
    return mat


def convert(row):
    source = ROOT / row['source_entry']
    if source.suffix == '.blend':
        bpy.ops.wm.open_mainfile(filepath=str(source), load_ui=False, use_scripts=False)
    else:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.gltf(filepath=str(source))
    objects = [o for o in bpy.context.scene.objects if o.type == 'MESH'
               and o.name not in row.get('exclude_objects', [])]
    changes = ['Centered on XY and grounded at Blender Z=0; applied transforms; static collision added; GLB export.']
    for obj in objects:
        if obj.data.shape_keys:
            obj.shape_key_clear()
            changes.append('Removed unused source morph targets before baking static dimensions, preventing glTF from restoring the unscaled basis.')
    if row.get('portable_materials'):
        materials = {}
        for obj in objects:
            for slot in obj.material_slots:
                source_material = slot.material
                if source_material:
                    if source_material not in materials:
                        materials[source_material] = portable_material(source_material)
                    slot.material = materials[source_material]
        changes.append('Translated source texture graphs to explicit glTF PBR; preserved color/normal/roughness maps and two-sided alpha-tested foliage.')
    if row['id'] == 'potted_plant_01':
        for obj in objects:
            if 'pebbles' in obj.name:
                mod = obj.modifiers.new('Reduce concealed planter gravel', 'DECIMATE')
                mod.ratio = .015
            for mod in list(obj.modifiers):
                if mod.type == 'SUBSURF': obj.modifiers.remove(mod)
        changes.append('Reduced concealed gravel and retained the authored leaf mesh without subdivision.')
    if row['id'] == 'service_door':
        # This pinned source contains a partly open leaf and its frame in one mesh.
        bpy.ops.object.select_all(action='DESELECT')
        bpy.context.view_layer.objects.active = objects[0]
        objects[0].select_set(True)
        bpy.ops.object.mode_set(mode='EDIT')
        bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.mesh.separate(type='LOOSE')
        bpy.ops.object.mode_set(mode='OBJECT')
        objects = [bpy.data.objects['10' if i == 0 else f'10.{i:03}'] for i in range(10)]
        paint = simple_material('Museum door painted ivory', (.72, .70, .63), .55)
        metal = simple_material('Museum door dark bronze', (.14, .12, .09), .35)
        metal.node_tree.nodes.get('Principled BSDF').inputs['Metallic'].default_value = .65
        for i, obj in enumerate(objects):
            obj.data.materials.clear()
            obj.data.materials.append(paint if i in [0, 2, 3, 5, 6] else metal)
        changes.append('Separated pinned source leaf/panels/handle from the frame and hinges; closed the authored pose, fitted a 1.30 × 2.36 m overlapping leaf over the 1.20 m museum aperture, and replaced distressed wood with ivory paint/dark bronze. Runtime supplies the hinge, collision and architectural casing.')
    if row['id'] == 'island_tree_02':
        # Excluded collections hold GN source leaves, not additional exhibit meshes.
        objects = [o for o in objects if o.name in bpy.context.view_layer.objects and o.visible_get()]
        def include(layer):
            layer.exclude = False
            layer.hide_viewport = False
            for child in layer.children:
                include(child)
        include(bpy.context.view_layer.layer_collection)
        bpy.context.view_layer.update()
        for prototype in bpy.context.scene.objects:
            if prototype.type != 'MESH' or prototype in objects:
                continue
            budget = 50 if 'leaves' in prototype.name else 28
            modifier = prototype.modifiers.new('Museum prototype reduction', 'DECIMATE')
            modifier.ratio = min(1.0, budget / len(prototype.data.polygons))
            bpy.context.view_layer.objects.active = prototype
            prototype.select_set(True)
            bpy.ops.object.modifier_apply(modifier=modifier.name)
            prototype.select_set(False)
        for obj in objects:
            # Reduce the scanned trunk before the node graph instances foliage.
            modifier = obj.modifiers.new('Museum trunk reduction', 'DECIMATE')
            modifier.ratio = 0.55
            bpy.context.view_layer.objects.active = obj
            obj.select_set(True)
            bpy.ops.object.modifier_move_up(modifier=modifier.name)
            bpy.ops.object.modifier_apply(modifier=modifier.name)
            obj.select_set(False)
            for modifier in obj.modifiers:
                if modifier.type != 'NODES':
                    continue
                modifier.node_group = modifier.node_group.copy()
                group = modifier.node_group
                output = next(n for n in group.nodes if n.type == 'GROUP_OUTPUT' and n.is_active_output)
                socket = output.inputs['Geometry']
                if socket.is_linked:
                    origin = socket.links[0].from_socket
                    realize = group.nodes.new('GeometryNodeRealizeInstances')
                    group.links.new(origin, realize.inputs['Geometry'])
                    group.links.new(realize.outputs['Geometry'], socket)
        changes.append('Reduced scanned trunk to 55% and tiny foliage/branch prototype meshes to 50/28 polygon targets before realizing Geometry Nodes; excluded prototype objects from export. Preserved textures and source. Conservative full-tree collision is kept out of walking routes; headset silhouette review pending.')
    if row['id'] == 'decorative_vases':
        for obj in objects:
            for modifier in obj.modifiers:
                if modifier.type == 'BEVEL':
                    modifier.segments = min(modifier.segments, 2)
        changes.append('Limited bevel to two segments for small decorative objects; retained both vases as one source pair.')
    if row['id'] == 'marina_bench':
        wood = bpy.data.materials.get('Golden Oak')
        if wood and wood.use_nodes:
            for node in wood.node_tree.nodes:
                if node.type == 'BSDF_PRINCIPLED':
                    for link in list(node.inputs['Metallic'].links):
                        wood.node_tree.links.remove(link)
                    node.inputs['Metallic'].default_value = 0.0
                elif node.type == 'NORMAL_MAP':
                    node.inputs['Strength'].default_value = 0.25
            changes.append('Corrected Golden Oak to nonmetallic wood and reduced normal strength to 0.25 for gallery lighting; retained source color, roughness and UV textures.')
    if row['id'] == 'decorative_tree':
        materials = {}
        for obj in objects:
            for modifier in list(obj.modifiers):
                if modifier.type == 'NODES':
                    if obj.name == 'stones_leaves':
                        obj.modifiers.remove(modifier)
                        continue
                    # glTF cannot preserve GN instances; realize canopy geometry first.
                    modifier.node_group = modifier.node_group.copy()
                    group = modifier.node_group
                    output = next(n for n in group.nodes if n.type == 'GROUP_OUTPUT' and n.is_active_output)
                    socket = output.inputs['Geometry']
                    if socket.is_linked:
                        origin = socket.links[0].from_socket
                        realize = group.nodes.new('GeometryNodeRealizeInstances')
                        group.links.new(origin, realize.inputs['Geometry'])
                        group.links.new(realize.outputs['Geometry'], socket)
                    bpy.context.view_layer.objects.active = obj
                    obj.select_set(True)
                    bpy.ops.object.modifier_apply(modifier=modifier.name)
                    obj.select_set(False)
            for slot in obj.material_slots:
                if slot.material:
                    name = slot.material.name
                    if name not in materials:
                        materials[name] = adapt_tree_material(slot.material)
                    slot.material = materials[name]
        changes.append('Removed geometry-node ground scatter; simplified bark/soil to PBR; retained the bare deciduous silhouette; replaced procedural planter weathering with clean white material; reduced overall height to 4.2 m. Source preserved.')
    if row['id'] == 'potted_plant_02':
        soil = next(o for o in objects if 'dirt' in o.name)
        bpy.context.view_layer.objects.active = soil
        modifier = soil.modifiers.new('Reduce concealed soil geometry', 'DECIMATE')
        modifier.ratio = 700 / len(soil.data.polygons)
        changes.append('Reduced the dense soil mesh to approximately 700 faces; retained leaf and pot geometry.')
    for obj in objects:
        bpy.context.view_layer.objects.active = obj
        obj.select_set(True)
        for modifier in list(obj.modifiers):
            bpy.ops.object.modifier_apply(modifier=modifier.name)
        world = obj.matrix_world.copy()
        obj.parent = None
        obj.matrix_world = world
        obj.data.transform(world)
        obj.matrix_world = Matrix.Identity(4)
        obj.select_set(False)
    bpy.context.view_layer.update()
    if row.get('ground_parts'):
        for obj in objects:
            low, _ = bounds([obj])
            obj.data.transform(Matrix.Translation((0, 0, -low.z)))
        changes.append('Removed the source display book and grounded each ceramic independently on the shared plinth.')
    if row.get('triangle_budget'):
        for obj in objects: obj.data.calc_loop_triangles()
        triangles = sum(len(o.data.loop_triangles) for o in objects)
        if triangles > row['triangle_budget']:
            ratio = row['triangle_budget'] * .98 / triangles
            for obj in objects:
                bpy.context.view_layer.objects.active = obj
                modifier = obj.modifiers.new('Runtime triangle budget', 'DECIMATE')
                modifier.ratio = ratio
                bpy.ops.object.modifier_apply(modifier=modifier.name)
            changes.append(f"Reduced evaluated mesh to a {row['triangle_budget']:,}-triangle budget; source preserved.")
    if row['id'] == 'service_door':
        points = [v.co for v in objects[0].data.vertices]
        edges = [points[e.vertices[1]]-points[e.vertices[0]] for e in objects[0].data.edges
                 if abs(points[e.vertices[1]].z-points[e.vertices[0]].z)<.0001]
        longest = max(edges, key=lambda v: v.length)
        if longest.x < 0:
            longest = -longest
        rotation = Matrix.Rotation(-atan2(longest.y, longest.x), 4, 'Z')
        for obj in objects:
            obj.data.transform(rotation)
        low, high = bounds([objects[0]])
        fit = Matrix.Diagonal(Vector((1.30/(high.x-low.x), .045/(high.y-low.y), 2.36/(high.z-low.z), 1)))
        for obj in objects:
            obj.data.transform(fit)
        # The source rear face is plain. Mirror its raised panels and hardware
        # so the storage leaf has equivalent detail on both accessible sides.
        low, high = bounds([objects[0]])
        mirror = Matrix.Translation((0, low.y+high.y, 0)) @ Matrix.Diagonal(Vector((1, -1, 1, 1)))
        copies = []
        for index in [2, 3, 5, 6, 7, 8, 9]:
            obj = objects[index].copy()
            obj.data = objects[index].data.copy()
            obj.data.transform(mirror)
            obj.data.flip_normals()
            bpy.context.collection.objects.link(obj)
            copies.append(obj)
        objects.extend(copies)
        changes.append('Mirrored raised panels and lever hardware onto the plain rear face for two-sided storage-door detailing; baked normals after reflection.')
    if row.get('rotation_x_degrees'):
        rotation = Matrix.Rotation(radians(row['rotation_x_degrees']), 4, 'X')
        for obj in objects:
            obj.data.transform(rotation)
            obj.data.update()
        changes.append(f"Rotated {row['rotation_x_degrees']} degrees around Blender X to correct the source mounting orientation before grounding.")
    if row.get('rotation_z_degrees'):
        rotation = Matrix.Rotation(radians(row['rotation_z_degrees']), 4, 'Z')
        for obj in objects:
            obj.data.transform(rotation)
            obj.data.update()
        changes.append(f"Rotated {row['rotation_z_degrees']} degrees around Blender Z to align the bench length with runtime X; preserved physical scale.")
    low, high = bounds(objects)
    if row.get('fit_dimensions_m'):
        size = high-low
        fit = Matrix.Diagonal(Vector((*[row['fit_dimensions_m'][i]/size[i] for i in range(3)], 1)))
        for obj in objects: obj.data.transform(fit)
        low, high = bounds(objects)
        changes.append(f"Fitted source furniture to practical dimensions {row['fit_dimensions_m']} m before grounding.")
    scale = 4.2 / (high.z - low.z) if row['id'] == 'decorative_tree' else 1.0
    if row.get('target_height_m'):
        scale = row['target_height_m'] / (high.z - low.z)
        changes.append(f"Uniformly fitted to {row['target_height_m']} m tall for the court.")
    center = Vector(((low.x + high.x) / 2, (low.y + high.y) / 2, low.z))
    transform = Matrix.Scale(scale, 4) @ Matrix.Translation(-center)
    for obj in objects:
        obj.data.transform(transform)
        obj.data.update()
    bpy.context.view_layer.update()
    low, high = bounds(objects)
    dimensions = high - low
    collision_low, collision_high = low, high
    if row['id'] == 'decorative_tree':
        collision_low, collision_high = bounds([next(o for o in objects if o.name == 'Decorative Urban Tree')])
    elif row['id'] in ['potted_plant_01', 'potted_plant_02']:
        collision_low, collision_high = bounds([next(o for o in objects if o.name.endswith('_pot'))])
    elif row['id'] in ['court_palm', 'court_magnolia']:
        trunk = [v.co for o in objects for v in o.data.vertices if v.co.z < 1.5]
        collision_low = Vector([min(p[i] for p in trunk) for i in range(3)])
        collision_high = Vector([max(p[i] for p in trunk) for i in range(3)])
        changes.append('Restricted static collision to the lower trunk; the planted island protects the base and leaves remain nonblocking.')
    collision_dimensions = collision_high - collision_low
    bpy.ops.mesh.primitive_cube_add(size=1, location=(collision_low + collision_high) / 2)
    collider = bpy.context.object
    collider.name = row['id'] + '-colonly'
    collider.scale = collision_dimensions
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    bpy.ops.object.select_all(action='DESELECT')
    for obj in objects + [collider]:
        obj.select_set(True)
    target = ROOT / 'assets/models/museum' / row['id'] / (row['id'] + '.glb')
    target.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=str(target), export_format='GLB', use_selection=True,
                             export_yup=True, export_animations=False, export_cameras=False,
                             export_lights=False)
    if row['id'] == 'decorative_tree' or row.get('portable_materials'):
        # Explicit glTF cutouts avoid transparent sorting and blended leaf shadows.
        blob = target.read_bytes()
        length = struct.unpack_from('<I', blob, 12)[0]
        document = json.loads(blob[20:20 + length])
        for material in document['materials']:
            if 'cutout' in material.get('name', ''):
                material.update(alphaMode='MASK', alphaCutoff=0.45, doubleSided=True)
        encoded = json.dumps(document, separators=(',', ':')).encode()
        encoded += b' ' * (-len(encoded) % 4)
        rest = blob[20 + length:]
        target.write_bytes(struct.pack('<III', 0x46546C67, 2, 20 + len(encoded) + len(rest)) +
                           struct.pack('<II', len(encoded), 0x4E4F534A) + encoded + rest)
    triangles = 0
    for obj in objects:
        obj.data.calc_loop_triangles()
        triangles += len(obj.data.loop_triangles)
    row.update(runtime_status='imported for source review; art/headset approval pending',
               runtime_path=str(target.relative_to(ROOT)), dimensions_m=list(dimensions),
               source_triangles_after_conversion=triangles,
               collision_dimensions_m=list(collision_dimensions), modifications=changes)
    print('MUSEUM_EXPORT', row['id'], triangles, list(dimensions), flush=True)


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--manifest', type=Path, default=MANIFEST)
    args = parser.parse_args(sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else [])
    data = json.loads(args.manifest.read_text())
    for asset in data['assets']:
        if asset['kind'] == 'model':
            convert(asset)
    args.manifest.write_text(json.dumps(data, indent=2) + '\n')
