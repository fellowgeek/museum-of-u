extends RefCounted
## A second basement level, reached around an open triangular light court.
const Plan = preload("res://scripts/museum/exposure_plan.gd")
const Structure = preload("res://scripts/museum/exposure_geometry.gd")
const STONE := preload("res://assets/models/museum/taihu_stone/taihu_stone.glb")
const MAGNOLIA := preload("res://assets/models/museum/court_magnolia/court_magnolia.glb")
const Assets = preload("res://scripts/museum/asset_library.gd")
const COURT_WORKS := ["salmacis","guadeloupe_wood","concrete_buddha","sad_woman","canova_naiad"]
const Y := Plan.CINEMA_Y
const UPPER := Plan.COURT_Y
const RAMP_START := -51.0
const RAMP_END := -69.0
var wing: RefCounted
var concrete := ShaderMaterial.new()
var charcoal: ShaderMaterial
var pale: ShaderMaterial

func install(exposure: RefCounted, visit_seed: int) -> void:
	wing = exposure
	concrete.shader = preload("res://assets/shaders/cast_concrete.gdshader")
	concrete.set_shader_parameter("wall_color",preload("res://assets/materials/museum/concrete_wall_009/albedo.jpg"))
	concrete.set_shader_parameter("wall_normal",preload("res://assets/materials/museum/concrete_wall_009/normal.jpg"))
	concrete.set_shader_parameter("wall_arm",preload("res://assets/materials/museum/concrete_wall_009/arm.jpg"))
	concrete.set_shader_parameter("floor_color",preload("res://assets/materials/museum/smooth_concrete_floor/albedo.jpg"))
	concrete.set_shader_parameter("floor_normal",preload("res://assets/materials/museum/smooth_concrete_floor/normal.jpg"))
	concrete.set_shader_parameter("floor_arm",preload("res://assets/materials/museum/smooth_concrete_floor/arm.jpg"))
	concrete.set_shader_parameter("runoff_mask",preload("res://assets/textures/museum/imagination/concrete_runoff.jpg"))
	concrete.set_shader_parameter("cement",Color("80827d"))
	charcoal = concrete.duplicate()
	charcoal.set_shader_parameter("cement",Color("454846"))
	charcoal.set_shader_parameter("weathering",.08)
	pale = concrete.duplicate()
	pale.set_shader_parameter("cement",Color("979993"))
	promenade()
	light_court(visit_seed)
	cinema()

func weather_section(material: ShaderMaterial, foot: float, lip: float, strength: float, grade := 0., start_z := 0.) -> ShaderMaterial:
	var face: ShaderMaterial = material.duplicate()
	face.set_shader_parameter("weather_section",Vector4(foot,lip,grade,start_z))
	face.set_shader_parameter("weathering",strength)
	return face

func promenade() -> void:
	# A covered transverse walk connects the feature photograph to the archive.
	wing.slab(-18,9,-51,-42,UPPER-.24,UPPER,concrete,true)
	var sheltered := weather_section(pale,UPPER,-1.25,.30)
	wing.slab(-18.24,-18,-51,-42.2,UPPER,-1.25,sheltered)
	wing.slab(9,9.24,-51,-42.24,UPPER,-1.25,sheltered)
	wing.slab(-18.24,9.24,-49.1,-42.2,-1.5,-1.25,concrete)
	# Include the full width of each ramp's inner guard at the two elbows.
	var guard := weather_section(pale,UPPER,UPPER+Structure.COPING_BASE,.92)
	wing.slab(-15-Structure.GUARD_WIDTH,6+Structure.GUARD_WIDTH,-51,-50.79,UPPER,UPPER+Structure.COPING_BASE,guard)
	wing.slab(-15-Structure.GUARD_WIDTH,6+Structure.GUARD_WIDTH,-51,-50.79,UPPER+Structure.COPING_BASE,UPPER+Structure.GUARD_TOP,wing.bronze)
	# A horizontal edge light recedes under the lip of the concrete canopy.
	wing.slab(-17.85,8.85,-48.90,-48.84,-1.54,-1.50,wing.lamp)
	wing.light(Vector3(-10,-2.10,-46.5),"e6eafa",1.4,8.5)
	wing.light(Vector3(4,-2.10,-46.5),"ffe2ae",1.5,8.5)

func light_court(visit_seed: int) -> void:
	wing.slab(-15,6,-69,-51,Y-.24,Y,concrete,true)
	wing.slab(-18,9,-75,-69,Y-.24,Y,concrete,true)
	wing.slab(-18.24,-18,-75,-51,Y,.46,pale)
	wing.slab(9,9.24,-75,-51,Y,.46,pale)
	wing.slab(-15,6,-51,-50.80,Y,UPPER-.24,weather_section(concrete,Y,UPPER-.24,.92))
	# Both ramps follow the lightwell, so the theater also forms a loop.
	var grade := (Y-UPPER)/(RAMP_END-RAMP_START)
	var cheek := weather_section(pale,Y,UPPER+Structure.COPING_BASE,.96,grade,RAMP_START)
	for x in [-18.0,6.0]:
		Structure.ramp(wing.builder.geometry,wing.root,x,Y,concrete,cheek,wing.bronze,RAMP_START,RAMP_END,UPPER)
	wing.slab(-18.24,9.24,-75,-69.1,-1.65,-1.40,concrete)
	wing.slab(-18.24,9.24,-49.26,-49.1,-1.5,.46,concrete)
	wing.slab(-18.24,9.24,-69.1,-68.94,-1.65,.46,concrete)
	for x in [-18.24,9.0]:
		wing.slab(x,x+.24,-51,-49.1,-1.25,.46,pale)
	triangle_roof()
	# A recessed rock garden keeps the tree on a broad stone island under the opening.
	wing.slab(-10.8,-3.1,-66.30,-57.45,Y,Y+.08,charcoal)
	var gravel := ShaderMaterial.new()
	gravel.shader = preload("res://assets/shaders/raked_gravel.gdshader")
	gravel.set_shader_parameter("grains",preload("res://assets/textures/museum/woodland/trail_gravel.jpg"))
	wing.slab(-10.70,-3.20,-66.20,-57.55,Y+.08,Y+.115,gravel)
	var tree := MAGNOLIA.instantiate() as Node3D
	tree.name = "CourtMagnolia"
	# The scan includes exposed root tips below the trunk collar.
	tree.position = Vector3(-6.42,Y-.14,-61.28)
	tree.scale = Vector3.ONE*1.03
	wing.root.add_child(tree)
	var stone := STONE.instantiate() as Node3D
	stone.scale = Vector3.ONE*.76
	stone.position = Vector3(-8.08,Y+.045,-63.76)
	stone.rotation.y = -.38
	wing.root.add_child(stone)
	sculpture_seats(visit_seed)
	wing.light(Vector3(-6,-.90,-62.0),"dbe9ff",3.2,14)
	wing.light(Vector3(3.0,-3.25,-68.4),"f5dec1",1.8,9)

static func sculpture_id(visit_seed: int) -> String:
	return COURT_WORKS[posmod(hash([visit_seed,"negative_court"]),COURT_WORKS.size())]

func sculpture_seats(visit_seed: int) -> void:
	const MARINA := preload("res://assets/models/museum/marina_bench/marina_bench.glb")
	var x := -3.15
	var z := -54.10
	var id := sculpture_id(visit_seed)
	var scene: PackedScene = wing.builder.prop_scene(id)
	var figure: Node3D = wing.model(scene,Vector3(x,Y+.74,z),2.48)
	figure.name = "CourtSculpture"
	figure.set_meta("museum_asset_id",id)
	var bounds: AABB = Transform3D(figure.basis,Vector3.ZERO)*Assets.visual_bounds(figure)
	var width := maxf(.82,maxf(-bounds.position.x,bounds.end.x)+.10)
	var depth := maxf(.77,maxf(-bounds.position.z,bounds.end.z)+.10)
	wing.slab(x-width+.06,x+width-.06,z-depth+.06,z+depth-.06,Y,Y+.10,charcoal)
	wing.slab(x-width-.03,x+width+.03,z-depth-.03,z+depth+.03,Y+.10,Y+.64,wing.builder.plinth_stone)
	wing.slab(x-width-.03,x+width+.03,z-depth-.03,z+depth+.03,Y+.64,Y+.663,wing.brushed)
	wing.slab(x-width,x+width,z-depth,z+depth,Y+.663,Y+.74,charcoal)
	# One seat faces the figure across the gravel, the other looks along the court.
	var east: Node3D = wing.model(MARINA,Vector3(.80,Y,-58.45),-.70)
	east.name = "EastSculptureBench"
	var west: Node3D = wing.model(MARINA,Vector3(-10.85,Y,-54.15),PI*.5)
	west.name = "WestSculptureBench"
	# A small spotlight is anchored to solid concrete just outside the skylight.
	var origin := Vector3(-1.15,.37,-56.)
	wing.cylinder(origin,Vector3(origin.x,.46,origin.z),.082,wing.bronze)
	wing.cylinder(origin-Vector3.UP*.012,origin,.058,wing.lamp)
	var light := SpotLight3D.new()
	light.position = origin
	light.light_color = Color("ffe7c8")
	light.light_energy = 8.0
	light.shadow_enabled = bool(GameSettings.value("lighting.shadows_enabled"))
	light.spot_range = 10
	light.spot_angle = 21
	light.spot_attenuation = 1.5
	wing.root.add_child(light)
	light.basis = Basis.looking_at(figure.position+Vector3.UP*bounds.size.y*.56-origin)

func triangle_roof() -> void:
	var geo: RefCounted = wing.builder.geometry
	var outside := [Vector2(-18.24,-69.1),Vector2(9.24,-69.1),Vector2(9.24,-49.1),Vector2(-18.24,-49.1)]
	var cut := [Vector2(-12.75,-66.60),Vector2(4.50,-65.40),Vector2(-6,-52.20)]
	var panels := [[outside[0],outside[1],cut[1],cut[0]], [outside[1],outside[2],cut[2],cut[1]],
		[outside[2],outside[3],cut[2]], [outside[3],outside[0],cut[0],cut[2]]]
	var collision := PackedVector3Array()
	var soffit := .46
	var roof := .76
	var rim := weather_section(concrete,Y,roof,.65)
	for panel in panels:
		var low: Array[Vector3] = []
		var high: Array[Vector3] = []
		for p: Vector2 in panel:
			low.append(Vector3(p.x,soffit,p.y))
			high.append(Vector3(p.x,roof,p.y))
		geo.panel(low,Vector3.DOWN,pale)
		geo.panel(high,Vector3.UP,concrete)
		for j in range(1,low.size()-1):
			collision.append_array(PackedVector3Array([low[0],low[j],low[j+1]]))
	# Emit only the exterior rim and the three deep reveals, including their backs.
	for ring in [outside,cut]:
		var center := Vector2.ZERO
		for p: Vector2 in ring: center += p
		center /= ring.size()
		for i in ring.size():
			var a: Vector2 = ring[i]
			var b: Vector2 = ring[(i+1)%ring.size()]
			var normal := Vector3(b.y-a.y,0,a.x-b.x).normalized()
			var toward := center - (a+b)*.5
			if (normal.dot(Vector3(toward.x,0,toward.y)) > 0) != (ring == cut): normal = -normal
			geo.panel([Vector3(a.x,soffit,a.y),Vector3(a.x,roof,a.y),
				Vector3(b.x,roof,b.y),Vector3(b.x,soffit,b.y)],normal,rim)
	geo.lantern_collision.append(collision)

func cinema() -> void:
	var ceiling := -.95
	var blue_black: ShaderMaterial = concrete.duplicate()
	blue_black.set_shader_parameter("cement",Color("343942"))
	blue_black.set_shader_parameter("weathering",.035)
	var smoked_oak: ShaderMaterial = wing.builder.uprights.duplicate()
	smoked_oak.set_shader_parameter("stain", Color("78513d"))
	var ceiling_battens: ShaderMaterial = smoked_oak.duplicate()
	ceiling_battens.set_shader_parameter("grain_axis", Vector3.BACK)
	var aisle_carpet := ShaderMaterial.new()
	aisle_carpet.shader = preload("res://assets/shaders/cinema_carpet.gdshader")
	aisle_carpet.set_shader_parameter("fans",false)
	wing.slab(-18,9,-93,-75,Y-.24,Y,aisle_carpet,true)
	wing.slab(-18.24,-18,-93.24,-75,Y,ceiling,blue_black)
	wing.slab(9,9.24,-93.24,-75,Y,ceiling,blue_black)
	wing.slab(-18,9,-93.24,-93,Y,ceiling,blue_black)
	wing.slab(-18.24,9.24,-93.24,-75,ceiling,ceiling+.3,blue_black)
	# Thick portals block the exterior key light and frame the three projections.
	for run in [[-18.0,-15.75],[-12.75,3.0],[6.0,9.0]]:
		wing.slab(run[0],run[1],-75.42,-75,Y,ceiling,concrete)
	for x in [-15.75,3.0]:
		wing.slab(x,x+3,-75.42,-75,Y+3.3,ceiling,concrete)
	for x in [-14.5,5.0]:
		wing.slab(x-.48,x+.48,-75.43,-75.02,Y+3.28,Y+3.3,wing.lamp)
	# Deep acoustic fins break the side walls into alternating shadow and warm oak.
	for i in 21:
		var z := -91.95+i*.75
		for x in [-18.0,8.75]:
			wing.slab(x,x+.25,z-.055,z+.055,Y+.28,ceiling-.18,smoked_oak)
	for i in 17:
		var x := -17.0+i*1.5
		wing.slab(x-.045,x+.045,-92.8,-75.42,ceiling-.17,ceiling,ceiling_battens)
	for x in [-17.82,8.66]:
		wing.slab(x,x+.13,-92.52,-76.05,Y+.13,Y+.18,wing.lamp)
	# A recessed toe and slender brass edge set the projection wall above the aisle.
	wing.slab(-17.7,8.7,-93,-90.18,Y,Y+.11,wing.bronze)
	wing.slab(-17.82,8.82,-93,-90.07,Y+.11,Y+.15,wing.brushed)
	wing.slab(-17.82,8.82,-93,-90.07,Y+.15,Y+.27,charcoal,true)
	for x in [-10.08,1.08]:
		wing.slab(x-.22,x+.22,-93,-92.72,Y+.27,ceiling-.44,pale)
		wing.slab(x-.032,x+.032,-92.72,-92.69,Y+.49,ceiling-.67,wing.lamp)
	for i in 3:
		var x: float = [-13.45,-4.50,4.45][i]
		var size := Vector2(8.72,4.40) if i == 1 else Vector2(5.82,3.46)
		var center := Vector3(x,Y+2.85,-92.88)
		wing.slab(x-size.x*.5-.07,x+size.x*.5+.07,-93,-92.90,
			center.y-size.y*.5-.07,center.y+size.y*.5+.07,wing.bronze)
		var position_x := lerpf(x,-4.5,.30)
		var base := Vector3(position_x,Y,-77.15)
		wing.slab(position_x-.59,position_x+.59,-77.9,-76.40,Y,Y+.14,wing.bronze)
		wing.slab(position_x-.48,position_x+.48,-77.76,-76.54,Y+.14,Y+1.22,charcoal)
		var yaw := atan2(center.x-base.x,center.z-base.z)
		wing.model(wing.PROJECTOR,base+Vector3.UP*1.22,yaw)
		var lens := base+Vector3(-.05,1.34,.19).rotated(Vector3.UP,yaw)
		wing.project("Camera Obscura",center,size,[1,0,2][i],lens)
	for x in [-12.60,-7.38,-1.48,3.64]:
		for z in [-85.65,-82.65,-79.65]:
			wing.slab(x-.12,x+.12,z-.048,z+.048,Y,Y+.018,wing.brushed)
			wing.slab(x-.086,x+.086,z-.024,z+.024,Y+.018,Y+.022,wing.lamp)
	wing.light(Vector3(-12.8,Y+3.4,-84.8),"dcac86",.38,5.7)
	wing.light(Vector3(3.9,Y+3.45,-87.75),"91afc1",.44,5.8)
	wing.light(Vector3(-4.5,Y+4.7,-77.7),"e4cbaa",.42,5.0)
	wing.Screening.bounce(wing.root,Vector3(-4.5,Y+3.85,-86.8),Color("c1cdd5"),.17,17.)
