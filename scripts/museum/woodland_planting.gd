extends RefCounted
## Spatial batches keep the meadow, understory and canopy independently cullable.
const Plan = preload("res://scripts/museum/outdoor_plan.gd")
const Terrain = preload("res://scripts/museum/outdoor_terrain.gd")
const Cover = preload("res://scripts/museum/woodland_cover.gd")
const MAP_RECT := Rect2(0,-8,96,48)
const MAP_SCALE := 5
const MAP_SIZE := Vector2i(480,240)
const SPECIMENS := {
	"birch_23": preload("res://assets/models/museum/woodland/silver_birch_23.glb"),
	"birch_47": preload("res://assets/models/museum/woodland/silver_birch_47.glb"),
	"fir": preload("res://assets/models/museum/woodland/fir_tree.glb"),
	"maple": preload("res://assets/models/museum/woodland/ahorn_tree.glb"),
	"fern": preload("res://assets/models/museum/woodland/fern.glb"),
	"grass": preload("res://assets/models/museum/woodland/high_grass.glb"),
	"rock": preload("res://assets/models/museum/woodland/moss_stone.glb"),
	"log": preload("res://assets/models/museum/woodland/dead_tree_trunk.glb"),
	"stump": preload("res://assets/models/museum/woodland/tree_stump_01.glb"),
}
# Measured trunk centers (X, Z) and radii at capsule height in the imported meshes.
const STEMS := {
	"fir": Vector3(-.026,.16,.089), "maple": Vector3(-.164,.30,-.067),
	"birch_23": Vector3(-.063,.14,.050), "birch_47": Vector3(.003,.13,.025),
}
const ROOT_BAND_HEIGHT := .15
const FIR_ROOT_BAND_HEIGHT := .36
const ROOT_BURIAL := .025
static var meshes := {}
static var root_vertices := {}
var batches := {}
var trunk_centers := PackedVector3Array()
var trunk_sizes := PackedVector2Array()
var rng := RandomNumberGenerator.new()
var shelter := PackedByteArray()

func place(kind: String, p: Vector2, scale_factor: float, trunk := false, lift := 0.0) -> void:
	var basis := Basis(Vector3.UP, rng.randf_range(-PI, PI)).scaled(Vector3.ONE*scale_factor)
	var height: float
	if STEMS.has(kind):
		height = Terrain.surface_height_at(p)
		for vertex: Vector3 in root_vertices[kind]:
			var offset := basis*vertex
			var ground := Terrain.surface_height_at(p+Vector2(offset.x,offset.z))
			height = minf(height, ground-offset.y)
	else:
		height = Terrain.surface_height_at(p)
	var at := Vector3(p.x, height-ROOT_BURIAL+lift, p.y)
	add_instance(kind,Transform3D(basis,at))
	if trunk and Plan.GROUNDS.grow(.4).has_point(p):
		var cross_section: Vector3 = STEMS[kind]
		var size := Vector2(cross_section.y*scale_factor,2.9*minf(scale_factor,1.))
		var center := at+basis*Vector3(cross_section.x,0,cross_section.z)
		center.y = Terrain.surface_height_at(Vector2(center.x,center.z))-ROOT_BURIAL+size.y*.5
		trunk_centers.append(center)
		trunk_sizes.append(size)

func add_instance(kind: String, transform: Transform3D) -> void:
	var key := Vector2i(floori(transform.origin.x/16.),floori(transform.origin.z/16.))
	if not batches.has(kind): batches[kind] = {}
	if not batches[kind].has(key): batches[kind][key] = []
	batches[kind][key].append(transform)

static func specimen_mesh(specimen: Node3D) -> Mesh:
	var model := specimen as MeshInstance3D
	if model == null: model = specimen.find_children("*","MeshInstance3D",true,false)[0]
	return model.mesh

static func roots(kind: String) -> PackedVector3Array:
	if not root_vertices.has(kind):
		# The scanned fir has raised root tips beyond its lowest vertices.
		# Include those tips so the base stays seated when it turns on a slope.
		var band := FIR_ROOT_BAND_HEIGHT if kind == "fir" else ROOT_BAND_HEIGHT
		var specimen: Node3D = SPECIMENS[kind].instantiate()
		var mesh := specimen_mesh(specimen)
		var unique := {}
		for surface in mesh.get_surface_count():
			for vertex: Vector3 in mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]:
				if vertex.y <= band: unique[vertex] = true
		root_vertices[kind] = PackedVector3Array(unique.keys())
		specimen.free()
	return root_vertices[kind]

static func prepare_roots() -> void:
	# Import and sample the tree meshes on the main thread before laying out a wing.
	for kind in STEMS: roots(kind)

func plant(garden: Node3D, seed_value: int) -> void:
	prepare_roots()
	layout(seed_value)
	install(garden)

func allowed(p: Vector2, margin: float) -> bool:
	return not Plan.COURT.grow(margin).has_point(p) and p.distance_to(Plan.GLADE) > Plan.GLADE_RADIUS + margin and Terrain.path_distance(p) > Plan.PATH_HALF_WIDTH + margin

func tree_site(p: Vector2, trees: Array[Vector2], spacing: float) -> bool:
	for pocket: Vector2 in Plan.SUN_POCKETS:
		if p.distance_squared_to(pocket) < 10.0: return false
	if Plan.GROUNDS.grow(.8).has_point(p) and not Plan.GROUNDS.grow(-.8).has_point(p): return false
	for tree in trees:
		if tree.distance_squared_to(p) < spacing*spacing: return false
	return true

func plant_canopy(kind: String, p: Vector2, size: float) -> void:
	if kind == "maple":
		# Low maple sprays reach nearly five meters from the trunk at source scale.
		var crown := 4.9*size
		var room := allowed(p,crown)
		for pocket: Vector2 in Plan.SUN_POCKETS:
			if p.distance_to(pocket) < crown+1.15: room = false
		if not room: kind = "birch_23"
	place(kind,p,size,true)

func plant_back_woods(trees: Array[Vector2]) -> void:
	# Stagger mixed-age stands beyond the loop, with lighter birch pockets among the firs.
	# Continue beyond the far fence so the wooded horizon has depth from inside the grove.
	for x in range(28,99,4):
		for z in range(-12,46,4):
			var p := Vector2(x+rng.randf_range(-1.6,1.6),z+rng.randf_range(-1.6,1.6))
			if not allowed(p,1.85) or not tree_site(p,trees,3.05): continue
			var species := rng.randf()
			var birch_wood := sin(p.x*.16+p.y*.13) > .22
			var kind := "fir"
			if birch_wood and species < .55: kind = "birch_23" if rng.randf()<.5 else "birch_47"
			elif species > .78: kind = "maple"
			trees.append(p)
			plant_canopy(kind,p,rng.randf_range(.62,1.17))
	# Fern colonies and small patches of regeneration leave open leaf litter between them.
	for i in 145:
		var p := Vector2(rng.randf_range(43.0,88.0),rng.randf_range(-6.0,36.0))
		if i%4 == 0 and tree_site(p,trees,1.8):
			place("fir",p,rng.randf_range(.19,.42),true)
			trees.append(p)
		var kind := "fern" if sin(p.x*.27-p.y*.18)+rng.randf_range(-.55,.55) > -.30 else "grass"
		for j in rng.randi_range(3,7):
			var q := p+Vector2(rng.randf_range(-1.4,1.4),rng.randf_range(-.85,.85))
			place(kind,q,rng.randf_range(.67,1.31))
	for pocket: Vector2 in Plan.SUN_POCKETS:
		var angle := rng.randf_range(0,TAU)
		for i in 5:
			angle += rng.randf_range(.72,1.40)
			var patch := pocket+Vector2.from_angle(angle)*rng.randf_range(3.8,6.1)
			if tree_site(patch,trees,1.65):
				place("birch_47" if i%3 == 0 else "fir",patch,rng.randf_range(.22,.43),true)
				trees.append(patch)
			for j in 10:
				var root := patch+Vector2(rng.randf_range(-1.35,1.35),rng.randf_range(-1.0,1.0))
				place("fern",root,rng.randf_range(1.05,2.05))

func layout(seed_value: int) -> void:
	rng.seed = seed_value
	# One canopy just beyond the water; taller firs lead into the loop.
	for item in [["maple",Vector2(10,13),.88],["fir",Vector2(23.8,8.9),.86],
			["maple",Vector2(45.4,20.7),1.04],["fir",Vector2(32.6,18.3),.84],
			["birch_23",Vector2(39.8,27.7),.87],["birch_47",Vector2(42.1,27.9),.78],
			["birch_47",Vector2(17.8,13.2),.85]]:
		place(item[0], item[1], item[2],  true)
	var trees: Array[Vector2] = [Vector2(10,13),Vector2(23.8,8.9),Vector2(45.4,20.7),Vector2(32.6,18.3), Vector2(39.8,27.7),Vector2(42.1,27.9),Vector2(17.8,13.2)]
	for i in range(7, 67, 5):
		var spread := smoothstep(18.0,32.0,i)
		for j in range(-18, 51, 5):
			var p := Vector2(i+rng.randf_range(-1.8,1.8), j+rng.randf_range(-1.8,1.8))
			if p.y < -3.4-15.0*spread or p.y > 37.5+13.0*spread or not allowed(p,2.0): continue
			if not tree_site(p,trees,3.87): continue
			trees.append(p)
			var kind := "fir" if rng.randf() < .58 else "maple"
			if kind == "maple" and rng.randf() < .37:
				kind = "birch_23" if trees.size()%2 == 0 else "birch_47"
			plant_canopy(kind,p,rng.randf_range(.66,1.22))
	# Young firs and fern colonies fill the sheltered banks between mature trees.
	for i in 50:
		var p := Vector2(rng.randf_range(18.8,53),rng.randf_range(.8,33))
		if not allowed(p,1.15) or Terrain.path_distance(p) > 7.5 or not tree_site(p,trees,1.25): continue
		trees.append(p)
		place("fir",p,rng.randf_range(.23,.48),true)
		for j in 4:
			var off := p+Vector2(rng.randf_range(-1.1,1.1),rng.randf_range(-1.1,1.1))
			if allowed(off,.1): place("fern",off,rng.randf_range(.83,1.4))
	# Small colonies have gaps between them, with denser patches along the path margins.
	# Reeds break the line of the pool and screen, with clustered ferns at their feet.
	for i in 26:
		var p := Vector2(15.65 + rng.randf_range(-1.98,1.98), 7.02+rng.randf_range(-.22,.22))
		place("sedge", p, rng.randf_range(.52,.83),  false,.22)
	for i in 22:
		var p := Vector2(6.7+i*.59,-3.45+rng.randf_range(-.12,.12))
		place("sedge",p,rng.randf_range(.65,1.15))
	for i in 350:
		var center := Vector2(rng.randf_range(6.5,54), rng.randf_range(-3.1,37.4))
		if not allowed(center,.09): continue
		var kind: String = ["fern","sedge","grass","grass"][rng.randi_range(0,3)]
		for j in rng.randi_range(2,6):
			var p := center + Vector2(rng.randf_range(-1.15,1.15),rng.randf_range(-.86,.86))
			if p.x < 6.1 or p.y < -3.3 or not allowed(p,.06): continue
			var size := rng.randf_range(.48, .91) if kind == "sedge" else rng.randf_range(.74,1.58)
			place(kind,p,size)
	for p in [Vector2(16,11),Vector2(26,8.6),Vector2(38.4,14.8),Vector2(31,26.8),
			Vector2(22.5,18),Vector2(13,17),Vector2(42.4,24.6),Vector2(20,4.8)]:
		place("rock",p,rng.randf_range(.58,1.1))
	# Plant the sheltered strip behind the entrance parapet and the banks
	# beyond the fence, leaving the neighboring service rooms clear.
	for i in 17:
		var p := Vector2(.7+i*.29,-3.12+rng.randf_range(-.14,.14))
		place("fern" if i%3 == 0 else "grass",p,rng.randf_range(.9,1.6))
	for i in 30:
		var p := Vector2(rng.randf_range(18.0,52.0),rng.randf_range(-24.0,-5.0))
		if i%5 == 0: place("fir",p,rng.randf_range(.27,.6))
		for j in 4:
			place("fern" if j%2 == 0 else "grass",p+Vector2(rng.randf_range(-1,1),rng.randf_range(-1,1)),rng.randf_range(.9,1.6))
	plant_back_woods(trees)
	# Keep the original seeded tree transforms, collision and saved routes invariant.
	rng.seed = hash([seed_value,"undergrowth"])
	plant_margins()
	for group: Array in batches["rock"].values():
		for i in range(group.size()-1,-1,-1):
			if overlaps_trunk(group[i]): group.remove_at(i)
	lay_deadwood(trees)
	clear_ground_cover("rock",Vector2(1.78,.91))
	clear_ground_cover("log",Vector2(1.72,.30))
	clear_ground_cover("stump",Vector2(.79,.87))
	map_shelter()

func plant_margins() -> void:
	# Bands of young growth close the long sight lines under the outer canopy.
	for i in 340:
		var p := Vector2(rng.randf_range(8.,94.),rng.randf_range(-12.,44.))
		if p.x < 22. and (p.y < -3. or p.y > 34.): continue
		var beyond := not Plan.GROUNDS.has_point(p)
		if not beyond and (not allowed(p,1.25) or rng.randf() < .57): continue
		var size := rng.randf_range(1.1,2.25) if beyond else rng.randf_range(.54,1.04)
		for j in rng.randi_range(2,4):
			var q := p + Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(.18,1.32)
			if q.x < 7. or not allowed(q,.82): continue
			place("sapling",q,size*rng.randf_range(.61,1.1))

	# Keep a clear centre to the trail. Tufts thin under the canopy and give
	# way to small drifts of leaves on the sheltered side of each bend.
	for i in 20800:
		var p := Vector2(rng.randf_range(6.3,82.),rng.randf_range(-3.6,34.))
		if Plan.COURT.grow(.09).has_point(p) or p.distance_to(Plan.GLADE)<Plan.GLADE_RADIUS+.07: continue
		var distance := Terrain.path_distance(p) if p.x < 44. else 10.
		var edge := 1.-smoothstep(1.35,2.65,distance)
		var cluster := .5+.24*sin(p.x*1.53+sin(p.y*2.1))+.26*cos(p.y*1.16-p.x*.68)
		var density := cluster+.32*edge-.24*smoothstep(43.,56.,p.x)
		if distance>1.20 and rng.randf()<density:
			place("fescue",p,rng.randf_range(.49,1.19)*(.64+.63*cluster))
		elif i%7==0 and (distance>.88 or rng.randf()<.16):
			for j in rng.randi_range(1,4):
				leaf_at(p+Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(.04,.55))
	# Bracken follows the banks in loose drifts, with gaps in the two clearings.
	for i in 115:
		var p := Vector2(rng.randf_range(8.,81.),rng.randf_range(-2.,33.))
		if not allowed(p,.5): continue
		if p.distance_to(Plan.SUN_POCKETS[0])<2. or p.distance_to(Plan.SUN_POCKETS[1])<2.: continue
		var along := Vector2.from_angle(rng.randf()*TAU)
		for j in rng.randi_range(4,9):
			var q := p+along*rng.randf_range(-1.8,1.8)+along.orthogonal()*rng.randf_range(-.6,.6)
			if allowed(q,.24): place("fern",q,rng.randf_range(.85,2.12))

func overlaps_trunk(rock: Transform3D) -> bool:
	# The outcrop is decorative. Preserve a standing tree and its collider
	# when the seeded trunk falls inside the rock's measured footprint.
	var inverse := rock.affine_inverse()
	for i in trunk_centers.size():
		var local := inverse*trunk_centers[i]
		var radius := trunk_sizes[i].x/rock.basis.x.length()
		if Vector2(local.x/(2.02+radius),local.z/(1.08+radius)).length_squared() < 1.: return true
	return false

func lay_deadwood(trees: Array[Vector2]) -> void:
	# Small, partially buried pieces of wood sit below shin height. Keep the
	# trail, courts, sun pockets, standing trees and stone outcrops clear.
	var occupied := trees.duplicate()
	for group: Array in batches["rock"].values():
		for rock: Transform3D in group: occupied.append(Vector2(rock.origin.x,rock.origin.z))
	var count := 0
	for i in 180:
		var p := Vector2(rng.randf_range(12.,78.),rng.randf_range(-.8,30.))
		if not allowed(p,1.64) or not tree_site(p,occupied,2.12): continue
		var log_piece := count%2 == 0
		var size := rng.randf_range(.64,1.) if log_piece else rng.randf_range(.48,.74)
		var axis := Vector2.from_angle(rng.randf()*TAU)
		var end := axis*(1.43 if log_piece else .68)*size
		var left := Terrain.surface_height_at(p-end)
		var right := Terrain.surface_height_at(p+end)
		var height := (left+right)*.5
		if absf(height-Terrain.surface_height_at(p))>.042: continue
		var along := Vector3(end.x,(right-left)*.5,end.y).normalized()
		var side := along.cross(Vector3.UP).normalized()
		var basis := Basis(along,side.cross(along),side).scaled(Vector3.ONE*size)
		var burial := (.075 if log_piece else .23)*size
		var at := Vector3(p.x,height-burial,p.y)
		add_instance("log" if log_piece else "stump",Transform3D(basis,at))
		occupied.append(p)
		count += 1
		if count == 22: break

func clear_ground_cover(solid: String, extent: Vector2) -> void:
	# Remove shoots inside the solid core of each scan, leaving the cracks
	# and outer fringe planted. Do this after seeding to preserve every tree.
	for group: Array in batches.get(solid,{}).values():
		for item: Transform3D in group:
			var inverse := item.affine_inverse()
			var center := Vector2(item.origin.x,item.origin.z)
			for kind in ["grass","fern","fallen_leaf","fescue","sapling","sedge"]:
				for key: Vector2i in batches.get(kind,{}):
					if not Rect2(Vector2(key)*16.,Vector2(16.,16.)).grow(2.5).has_point(center): continue
					var plants: Array = batches[kind][key]
					for i in range(plants.size()-1,-1,-1):
						var local: Vector3 = inverse*plants[i].origin
						if (Vector2(local.x,local.z)/extent).length_squared()<1.: plants.remove_at(i)

func leaf_at(p: Vector2) -> void:
	var y := Terrain.surface_height_at(p)
	var dx := Terrain.surface_height_at(p+Vector2(.06,0))-y
	var dz := Terrain.surface_height_at(p+Vector2(0,.06))-y
	var up := Vector3(-dx,.06,-dz).normalized()
	var basis := Basis(Quaternion(Vector3.UP,up))*Basis(Vector3.UP,rng.randf()*TAU)
	add_instance("fallen_leaf",Transform3D(basis.scaled(Vector3.ONE*rng.randf_range(.48,1.04)),Vector3(p.x,y+.002,p.y)))

func map_shelter() -> void:
	# Bake contact darkening into a single-channel local map on the layout worker.
	# Cached meshes are shared across visits, the resulting texture is per garden.
	shelter.resize(MAP_SIZE.x*MAP_SIZE.y)
	for kind in batches:
		var tree := STEMS.has(kind)
		if kind in ["fescue","fallen_leaf"]: continue
		for instances: Array in batches[kind].values():
			for item: Transform3D in instances:
				var p := Vector2(item.origin.x,item.origin.z)
				var scale := item.basis.x.length()
				if tree: stamp(p,3.5*scale,95.)
				if kind=="log":
					var axis := Vector2(item.basis.x.x,item.basis.x.z)
					for i in range(-4,5): stamp(p+axis*.31*i,.52*scale,211.)
					continue
				var width := .91 if tree or kind=="sapling" else (.44 if kind!="rock" else 1.41)
				stamp(p,width*scale,244. if tree else 145.)

func stamp(p: Vector2, radius: float, strength: float) -> void:
	var center := (p-MAP_RECT.position)*MAP_SCALE - Vector2(.5,.5)
	var r := maxf(1.1,radius*MAP_SCALE)
	for y in range(maxi(1,ceili(center.y-r)),mini(MAP_SIZE.y-1,floori(center.y+r)+1)):
		for x in range(maxi(1,ceili(center.x-r)),mini(MAP_SIZE.x-1,floori(center.x+r)+1)):
			var d := maxf(0.,1.-center.distance_squared_to(Vector2(x,y))/(r*r))
			var k := y*MAP_SIZE.x+x
			shelter[k] = maxi(shelter[k],roundi(strength*d*d))

func install(garden: Node3D) -> void:
	var land := garden.get_node_or_null("WoodlandGround") as MeshInstance3D
	if land:
		var ground := land.mesh.surface_get_material(0).duplicate() as ShaderMaterial
		var map := Image.create_from_data(MAP_SIZE.x,MAP_SIZE.y,false,Image.FORMAT_R8,shelter)
		map.generate_mipmaps()
		ground.set_shader_parameter("planting",ImageTexture.create_from_image(map))
		ground.set_shader_parameter("planting_bounds",Vector4(MAP_RECT.position.x,MAP_RECT.position.y,MAP_RECT.size.x,MAP_RECT.size.y))
		land.material_override = ground
	var trunks := StaticBody3D.new()
	trunks.name = "TreeTrunks"
	garden.add_child(trunks)
	for i in trunk_centers.size():
		var stem := CylinderShape3D.new()
		stem.height = trunk_sizes[i].y
		stem.radius = trunk_sizes[i].x
		var hit := CollisionShape3D.new()
		hit.shape = stem
		hit.position = trunk_centers[i]
		trunks.add_child(hit)
	if not meshes.has("sedge"):
		meshes["sedge"] = preload("res://scripts/museum/window_grasses.gd").make_tuft()
		meshes["sapling"] = Cover.sapling()
		meshes["fescue"] = Cover.fescue()
		meshes["fallen_leaf"] = Cover.fallen_leaf()
	for kind: String in batches:
		if not meshes.has(kind):
			var specimen: Node3D = SPECIMENS[kind].instantiate()
			var mesh := specimen_mesh(specimen)
			if kind.begins_with("birch"):
				mesh = mesh.duplicate()
				for surface in mesh.get_surface_count():
					var mat := ShaderMaterial.new()
					if mesh.surface_get_material(surface).resource_name.begins_with("Birch bark"):
						mat.shader = preload("res://assets/shaders/birch_bark.gdshader")
						mat.set_shader_parameter("bark",preload("res://assets/textures/museum/woodland/birch_bark.jpg"))
					else:
						mat.shader = preload("res://assets/shaders/birch_leaves.gdshader")
					mesh.surface_set_material(surface,mat)
			if kind in ["fir","maple","fern","grass"]:
				mesh = mesh.duplicate()
				for surface in mesh.get_surface_count():
					var original := mesh.surface_get_material(surface) as StandardMaterial3D
					if not original.resource_name.contains("cutout"):
						var bark := ShaderMaterial.new()
						bark.shader = preload("res://assets/shaders/woodland_bark.gdshader")
						bark.set_shader_parameter("bark",original.albedo_texture)
						bark.set_shader_parameter("relief",original.normal_texture)
						bark.set_shader_parameter("moss",preload("res://assets/textures/museum/woodland/meadow.jpg"))
						mesh.surface_set_material(surface,bark)
						continue
					var leaves := ShaderMaterial.new()
					leaves.shader = preload("res://assets/shaders/woodland_needles_leaves.gdshader")
					leaves.set_shader_parameter("spray", original.albedo_texture)
					leaves.set_shader_parameter("amplitude", .043 if kind == "fir" else .072)
					leaves.set_shader_parameter("conifer", kind == "fir")
					leaves.set_shader_parameter("understory", kind in ["fern","grass"])
					if kind == "grass": leaves.set_shader_parameter("pigment",Vector3(2.7,2.9,1.8))
					if kind == "fern": leaves.set_shader_parameter("pigment",Vector3(1.36,1.47,1.09))
					mesh.surface_set_material(surface,leaves)
			meshes[kind] = mesh
			specimen.free()
		for instances: Array in batches[kind].values():
			if instances.is_empty(): continue
			var multi := MultiMesh.new()
			multi.transform_format = MultiMesh.TRANSFORM_3D
			multi.mesh = meshes[kind]
			multi.instance_count = instances.size()
			for i in instances.size(): multi.set_instance_transform(i,instances[i])
			var batch := MultiMeshInstance3D.new()
			batch.multimesh = multi
			batch.name = kind
			if kind in ["fern","grass","sedge","rock","fallen_leaf","fescue"]:
				batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				batch.visibility_range_end = 31. if kind=="fallen_leaf" else 43.
				batch.visibility_range_end_margin = 3.0
			garden.add_child(batch, true)
