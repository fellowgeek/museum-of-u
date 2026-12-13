extends RefCounted
## One permanent landmark at the entrance to the endless gallery sequence.
const Plan = preload("res://scripts/museum/exposure_plan.gd")
const Structure = preload("res://scripts/museum/exposure_geometry.gd")
const Screening = preload("res://scripts/museum/screening_room.gd")
const ArchiveScreen = preload("res://scripts/museum/exposure_projection.gd")
const CourtPhotograph = preload("res://scripts/museum/court_photograph.gd")
const HERBARIUM := preload("res://assets/textures/museum/imagination/night_herbarium.jpg")
const CHAIR := preload("res://assets/models/museum/mid_century_lounge_chair/mid_century_lounge_chair.glb")
const PROJECTOR := preload("res://assets/models/museum/filmstrip_projector_8mm/filmstrip_projector_8mm.glb")
const MONSTERA := preload("res://assets/models/museum/monstera_plant/monstera_plant.glb")
const CALATHEA := preload("res://assets/models/museum/calathea_plant/calathea_plant.glb")

var builder: RefCounted
var root := Node3D.new()
var limestone: ShaderMaterial
var blue: ShaderMaterial
var wine: ShaderMaterial
var slate := StandardMaterial3D.new()
var bronze: StandardMaterial3D
var brushed: StandardMaterial3D
var lamp: StandardMaterial3D
var projectors: Array[MeshInstance3D] = []
var screening := Screening.new()

func install(owner: RefCounted, visit_seed: int) -> void:
	builder = owner
	root.name = "ExposureWing"
	builder.wing.add_child(root)
	limestone = plaster("dfcaa8")
	blue = plaster("52777a")
	wine = plaster("44343c")
	bronze = builder.bronze
	brushed = finish("b69a61", .72, .29)
	lamp = finish("fff2ca", .12, .33)
	lamp.emission_enabled = true
	lamp.emission = Color("ffdb9c")
	lamp.emission_energy_multiplier = 1.35
	slate.albedo_texture = preload("res://assets/textures/museum/imagination/slate_color.jpg")
	slate.normal_enabled = true
	slate.normal_texture = preload("res://assets/textures/museum/imagination/slate_normal.jpg")
	slate.normal_scale = .65
	slate.roughness_texture = preload("res://assets/textures/museum/imagination/slate_roughness.jpg")
	slate.uv1_triplanar = true
	slate.uv1_scale = Vector3.ONE / 2.0
	foyer()
	court()
	archive()
	lounge()
	preload("res://scripts/museum/negative_court.gd").new().install(self,visit_seed)
	var fittings := preload("res://scripts/museum/cinema_furnishings.gd").new(self)
	fittings.courts_and_archive()
	fittings.basement()
	fittings.reading_lounge()
	preload("res://scripts/museum/lantern_cinema.gd").new().install(self,fittings)
	Structure.ramp(builder.geometry, root, -6, Plan.COURT_Y, slate, blue, brushed)
	Structure.ramp(builder.geometry, root, 3, Plan.LOUNGE_Y, builder.oak, limestone, brushed)
	Structure.vault(builder.geometry, builder.soffit, bronze)
	builder.wing.set_meta("projectors",projectors)

func plaster(tint: String) -> ShaderMaterial:
	var mat: ShaderMaterial = builder.wall.duplicate()
	mat.set_shader_parameter("plaster_color", Color(tint))
	return mat

static func finish(tint: String, metallic: float, rough: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(tint)
	mat.metallic = metallic
	mat.roughness = rough
	return mat

func slab(x0: float, x1: float, z0: float, z1: float, low: float, high: float, mat: Material, floor_surface := false) -> void:
	var a := Vector3(x0,low,z0)
	var b := Vector3(x1,high,z1)
	var finish_mat := screening.finish(mat) if Screening.contains((a+b)*.5) else mat
	builder.geometry.box_bounds(AABB(a,b-a),finish_mat,floor_surface)

func foyer() -> void:
	slab(-6,6,-6,0,-.24,0,builder.marble,true)
	slab(-6.20,-6,-6,-.10,-.24,4.5,limestone)
	slab(6,6.20,-6,-.10,-.24,4.5,limestone)
	slab(-6.20,6.20,-6,-.10,4.5,4.74,builder.soffit)
	# The solid spandrel closes the basement beneath the ground-floor landing.
	slab(-6.12,6.12,-6,-5.80,Plan.COURT_Y,-.24,blue)
	# The crosswall owns each whole corner up to the inside face of the ramp.
	var end := 3.0+Structure.GUARD_WIDTH
	slab(-end,end,-6,-6+Structure.GUARD_WIDTH,0,Structure.COPING_BASE,limestone)
	slab(-end,end,-6,-6+Structure.GUARD_WIDTH,Structure.COPING_BASE,Structure.GUARD_TOP,brushed)
	for x in [-4.5,4.5]:
		slab(x-.60,x+.60,-4.5,-4.42,4.42,4.5,lamp)
	light(Vector3(0,3.8,-2.8),"ffe8c4",2.0,7)

func court() -> void:
	var floor_y := Plan.COURT_Y
	slab(-3,6,-30,-6,floor_y-.24,floor_y,slate,true)
	slab(-9,9,-42,-30,floor_y-.24,floor_y,slate,true)
	# Western retaining wall is outside the solid descending ramp.
	slab(-6.30,-6.12,-30,-6,floor_y-.24,1.38,limestone)
	slab(6.12,6.30,-30,-6,floor_y-.24,1.38,limestone)
	slab(6,6.12,-30,-6,floor_y-.24,floor_y,slate,true)
	slab(-6.12,-6,-30,-6,floor_y-.24,floor_y,slate,true)
	slab(-9.20,-6,-30,-29.80,floor_y,1.38,limestone)
	slab(6,9.20,-30,-29.80,floor_y,1.38,limestone)
	slab(9,9.20,-42,-30,floor_y,1.38,limestone)
	slab(-9.20,4.5,-42.24,-42,floor_y,1.38,blue)
	slab(7.5,9.20,-42.24,-42,floor_y,1.38,blue)
	slab(4.5,7.5,-42.24,-42,floor_y+2.85,1.38,blue)
	# The colonnade casts stripes across the visitor's photograph and the tile.
	for x in [-7.50,-6.00,-4.50,-3.00,-1.50,0.00,1.50]:
		slab(x-.052,x+.052,-42,-38.25,1.20,1.38,builder.oak)
	slab(-7.65,1.65,-38.25,-38.11,1.20,1.38,bronze)
	for x in [-7.50,1.50]:
		slab(x-.075,x+.075,-38.25,-38.10,floor_y,1.20,brushed)
	# Entrance to the archive, around a light trap.
	slab(-9.20,-9,-42,-38.25,floor_y,1.38,limestone)
	slab(-9.20,-9,-36,-30,floor_y,1.38,limestone)
	slab(-9.20,-9,-38.25,-36,floor_y+2.5,1.38,limestone)
	feature_photograph()
	palm_court()
	meridian()
	light(Vector3(-3,.65,-38.85),"d5eaff",1.85,9)
	light(Vector3(1,-.3,-20),"f7dfad",1.75,12)

func feature_photograph() -> void:
	var holder := CourtPhotograph.new()
	holder.position = Vector3(-3,-1.82,-41.91)
	# The visitor's print shares the texture residency of the other wing frames.
	builder.wing.add_child(holder)
	var half := CourtPhotograph.APERTURE*.5
	var at := holder.position
	slab(at.x-half.x-.14,at.x+half.x+.14,-42,-41.94,at.y-half.y-.14,at.y+half.y+.14,bronze)
	slab(at.x-half.x-.115,at.x+half.x+.115,-41.94,-41.917,at.y-half.y-.115,at.y+half.y+.115,finish("d7cebd",0,.89))

func palm_court() -> void:
	var y := Plan.COURT_Y
	# A planted bed at the closed end leaves a full-width approach beside the seat.
	slab(-2.62,.02,-11.94,-7.54,y,y+.075,bronze)
	slab(-2.57,-.03,-11.89,-7.59,y+.075,y+.39,limestone)
	slab(-2.53,-.07,-11.85,-7.63,y+.39,y+.412,brushed)
	var loam: StandardMaterial3D = builder.soil.duplicate()
	loam.roughness_texture = null
	loam.roughness = .96
	loam.metallic_specular = .15
	loam.uv1_scale = Vector3.ONE*.82
	slab(-2.45,-.15,-11.77,-7.71,y+.412,y+.43,loam)
	var tree := model(preload("res://assets/models/museum/court_palm/court_palm.glb"),Vector3(-1.26,y+.23,-9.14),.38)
	tree.name = "LightwellPalm"
	tree.scale = Vector3.ONE*.81
	for plant in [[-1.81,-10.56,1.60],[-.80,-11.04,1.32],[-.69,-9.62,1.18],
			[-1.87,-8.51,1.36],[-.83,-8.33,1.17],[-1.53,-9.55,1.06]]:
		var fern := model(preload("res://assets/models/museum/woodland/fern.glb"),Vector3(plant[0],y+.422,plant[1]),plant[1])
		fern.scale = Vector3.ONE*plant[2]
	var stone := model(preload("res://assets/models/museum/woodland/moss_stone.glb"),Vector3(-1.46,y+.413,-11.24),.28)
	stone.scale = Vector3.ONE*.36
	var seat := model(preload("res://assets/models/museum/hardwood_park_bench/hardwood_park_bench.glb"),Vector3(1.10,y,-9.72),-PI*.5)
	seat.name = "LightwellBench"
	# Two bronze battens carry oak fins across the blind end of the lightwell.
	# The crest rises toward the open end of the descending ramp.
	for height in [.86,2.80]:
		slab(-2.55,2.55,-6.075,-6.00,y+height,y+height+.065,bronze)
	for i in 25:
		var x := (i-12)*.202
		var crest := 3.18+.23*cos((i+3)*PI/24.)
		slab(x-.036,x+.036,-6.192,-6.075,y+.57,y+crest,builder.uprights)
	light(Vector3(-1.05,y+.62,-7.92),"ffe2ae",.93,4.6)

func mesh_part(mesh: PrimitiveMesh, at: Vector3, mat: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	if Screening.contains(at):
		part.material_override = screening.finish(mat)
		part.layers = Screening.DRAW_LAYER
	else: part.material_override = mat
	part.position = at
	root.add_child(part)
	return part

func cylinder(a: Vector3, b: Vector3, radius: float, mat: Material, solid := false) -> MeshInstance3D:
	var shape := CylinderMesh.new()
	shape.radial_segments = 48
	shape.rings = 0
	shape.top_radius = radius
	shape.bottom_radius = radius
	shape.height = a.distance_to(b)
	var part := mesh_part(shape,(a+b)*.5,mat)
	part.basis = Basis(Quaternion(Vector3.UP,(b-a).normalized()))
	if solid:
		var body := StaticBody3D.new()
		var collider := CollisionShape3D.new()
		var hull := CylinderShape3D.new()
		hull.height = shape.height
		hull.radius = radius
		collider.shape = hull
		body.add_child(collider)
		part.add_child(body)
	return part

func meridian() -> void:
	var y := Plan.COURT_Y
	var plinth := Vector3(0,y,-24)
	slab(-1.95,1.95,-25.65,-22.35,y,y+.12,bronze)
	slab(-1.89,1.89,-25.59,-22.41,y+.12,y+.48,builder.plinth_stone)
	var center := plinth+Vector3.UP*2.51
	var enamel := finish("2f7d80",.62,.26)
	var ink := finish("172f3b",.65,.16)
	# Each ring pivots between the next pair of pins. The outer ring sits in a fork.
	for sign_x in [-1.0,1.0]:
		var foot := plinth+Vector3(sign_x*1.64,.48,0)
		cylinder(foot, foot+Vector3.UP*2.03,.064,brushed)
		cylinder(center+Vector3.RIGHT*sign_x*1.64,center+Vector3.RIGHT*sign_x*1.48,.09,bronze)
	for i in 4:
		var ring := TorusMesh.new()
		var radius := 1.55-i*.235
		ring.inner_radius = radius-.055
		ring.outer_radius = radius+.055
		ring.rings = 112
		ring.ring_segments = 12
		var hoop := mesh_part(ring,center,brushed if i%2 == 0 else enamel)
		hoop.rotation = Vector3(deg_to_rad(90.0-i*18.0),deg_to_rad(i*29.0),deg_to_rad(i*11.0))
	var globe := SphereMesh.new()
	globe.radius = .49
	globe.height = .98
	mesh_part(globe,center,ink)
	cylinder(center+Vector3.DOWN*.88,center+Vector3.UP*.88,.036,brushed)

func archive() -> void:
	var y := Plan.COURT_Y
	var ceiling := y+3.0
	var dark_slate: StandardMaterial3D = slate.duplicate()
	dark_slate.albedo_color = Color("80777c")
	var ceiling_oak: ShaderMaterial = builder.soffit.duplicate()
	ceiling_oak.set_shader_parameter("stain",Color("594539"))
	slab(-18,-9,-42,-30,y-.24,y,dark_slate,true)
	slab(-18.2,-18,-42.20,-29.80,y,ceiling,wine)
	slab(-18,-11.7,-42.20,-42,y,ceiling,wine)
	slab(-9.75,-9.20,-42.20,-42,y,ceiling,wine)
	slab(-11.7,-9.75,-42.20,-42,y+2.36,ceiling,wine)
	slab(-18,-9,-30,-29.80,y,ceiling,wine)
	slab(-18.20,-9.20,-42.20,-29.80,ceiling,ceiling+.20,ceiling_oak)
	slab(-11.08,-10.88,-40.20,-34.55,y,ceiling,wine)
	slab(-11.08,-10.88,-34.55,-34.50,y+.10,ceiling-.12,brushed)
	# Safelights catch the edge of the baffle and the processing trays.
	var red := finish("b8321e",.12,.4)
	red.emission_enabled = true
	red.emission = Color("ff4c24")
	for z in [-38.75,-32.25]:
		slab(-17.99,-17.87,z-.32,z+.32,y+1.75,y+1.92,red)
		light(Vector3(-17.52,y+1.94,z),"ff5234",.92,3.15)
	light(Vector3(-9.66,y+1.98,-37.30),"d59265",.30,2.7)
	var table_y := y+.87
	slab(-17.94,-16.85,-39.65,-34.10,y,y+.76,blue)
	slab(-18,-16.78,-39.72,-34.03,y+.76,table_y,finish("8a8981",.48,.48))
	for z in [-38.35,-37.22,-36.09]:
		tray(-17.32,table_y,z)
	darkroom_equipment(table_y)
	slab(-14.75,-13.65,-34.20,-33.05,y,y+.77,bronze)
	slab(-14.90,-13.50,-34.32,-32.93,y+.77,table_y,builder.oak)
	model(PROJECTOR,Vector3(-14.2,table_y,-33.64),PI)
	var screen_at := Vector3(-14.20,y+1.48,-41.92)
	project("Silver Archive",screen_at,Vector2(3.90,2.02),0,Vector3(-14.15,table_y+.12,-33.83))
	drying_rack(y)
	slab(-16.20,-12.20,-42,-41.94,y+.42,y+2.54,bronze)
	light(Vector3(-14.20,y+2.35,-34.47),"edb987",.28,3.25)
	Screening.bounce(root,Vector3(-14.3,y+2.55,-37.5),Color("e2b3a1"),.29,11.5)

func tray(x: float, y: float, z: float) -> void:
	slab(x-.32,x+.32,z-.40,z+.40,y,y+.035,builder.white)
	for side in [-1.0,1.0]:
		var edge_z: float = z+side*.385
		slab(x-.32,x+.32,edge_z-.015,edge_z+.015,y+.035,y+.082,builder.white)
		var edge_x: float = x+side*.305
		slab(edge_x-.015,edge_x+.015,z-.37,z+.37,y+.035,y+.082,builder.white)

func darkroom_equipment(counter: float) -> void:
	# A bellows enlarger sits at the dry end of the processing line.
	var enamel := finish("303b3c",.36,.45)
	var rubber := finish("292b28",.0,.82)
	var x := -17.36
	var z := -34.73
	slab(x-.28,x+.28,z-.34,z+.34,counter,counter+.044,enamel)
	cylinder(Vector3(x-.19,counter+.044,z-.22),Vector3(x-.19,counter+1.04,z-.22),.032,brushed)
	slab(x-.22,x+.07,z-.25,z-.19,counter+.69,counter+.75,enamel)
	slab(x-.14,x+.17,z-.20,z+.10,counter+.66,counter+.87,enamel)
	for i in 7:
		var half := .119-i*.006
		var high := counter+.66-i*.025
		slab(x+.01-half,x+.01+half,z-.05-half,z-.05+half,high-.025,high,rubber if i%2 == 0 else enamel)
	cylinder(Vector3(x+.01,counter+.44,z-.05),Vector3(x+.01,counter+.485,z-.05),.066,bronze)
	# The focus wheel, negative carrier and easel follow the lens axis.
	slab(x-.155,x+.19,z-.21,z+.115,counter+.647,counter+.66,brushed)
	cylinder(Vector3(x+.17,counter+.78,z-.11),Vector3(x+.221,counter+.78,z-.11),.035,brushed)
	cylinder(Vector3(x+.221,counter+.78,z-.11),Vector3(x+.25,counter+.78,z-.11),.059,rubber)
	cylinder(Vector3(x-.19,counter+.92,z-.22),Vector3(x-.119,counter+.92,z-.22),.048,enamel)
	slab(x-.16,x+.158,z-.18,z+.086,counter+.044,counter+.058,brushed)
	var proof := QuadMesh.new()
	proof.size = Vector2(.265,.185)
	var paper := StandardMaterial3D.new()
	paper.albedo_texture = preload("res://assets/textures/museum/imagination/talbot_botanical.jpg")
	var contact_print := mesh_part(proof,Vector3(x,counter+.059,z-.045),paper)
	contact_print.rotation.x = -PI*.5
	for i in 4:
		var along := -38.94+i*1.25
		slab(-16.85,-16.82,along-.55,along+.55,counter-.76,counter-.18,builder.uprights)
		for dz in [-.115,.115]:
			slab(-16.82,-16.79,along+dz-.012,along+dz+.012,counter-.325,counter-.297,brushed)
		cylinder(Vector3(-16.79,counter-.31,along-.12),Vector3(-16.79,counter-.31,along+.12),.014,brushed)
	# Shallow lidded film tins catch the safelight on two wall-hung shelves.
	for shelf_y in [counter+.54,counter+1.03]:
		slab(-18.0,-17.47,-32.90,-30.78,shelf_y,shelf_y+.045,bronze)
		for bracket_z in [-32.67,-31.03]:
			slab(-18,-17.97,bracket_z-.04,bracket_z+.04,shelf_y-.19,shelf_y,brushed)
			cylinder(Vector3(-17.975,shelf_y-.16,bracket_z),Vector3(-17.55,shelf_y-.012,bracket_z),.014,brushed)
		for i in 3:
			var base := Vector3(-17.73,shelf_y+.045,-32.52+i*.68)
			cylinder(base,base+Vector3.UP*.073,.20,enamel)
			cylinder(base+Vector3.UP*.073,base+Vector3.UP*.087,.207,brushed)

func project(room: String, at: Vector3, size: Vector2, panel: int, lens: Vector3) -> void:
	var screen := ArchiveScreen.new()
	screen.name = "Projection" if projectors.is_empty() else "ProjectorScreen%d" % projectors.size()
	screen.room_name = room
	screen.screen_size = size
	screen.panel = panel
	screen.position = at
	screen.lens_position = lens
	screen.beam_material = beam(lens,at,size*.98)
	var optical_axis := (at-lens).normalized()
	cylinder(lens-optical_axis*.082,lens-optical_axis*.005,.029,bronze)
	var lens_face := cylinder(lens-optical_axis*.005,lens,.023,screen.lens_glass)
	screen.lens_glass = lens_face.material_override
	root.add_child(screen)
	projectors.append(screen)

func beam(lens: Vector3, screen: Vector3, size: Vector2) -> ShaderMaterial:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/shaders/projector_beam.gdshader")
	mat.set_shader_parameter("lens",lens)
	mat.set_shader_parameter("gate",screen+Vector3.BACK*.025)
	mat.set_shader_parameter("half_size",size*.5)
	surface.set_material(mat)
	var corners := [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]
	for i in 4:
		for j in [-1,(i+1)%4,i]:
			var edge: Vector2 = Vector2.ZERO if j < 0 else corners[j]*size*.5
			surface.add_vertex(lens if j < 0 else screen+Vector3(edge.x,edge.y,.025))
	for j in [0,1,2,0,2,3]:
		var edge: Vector2 = corners[j]*size*.5
		surface.add_vertex(screen+Vector3(edge.x,edge.y,.025))
	var shaft := MeshInstance3D.new()
	shaft.mesh = surface.commit()
	shaft.add_to_group("museum_projection_beams")
	shaft.visibility_range_end = 52.0
	shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(shaft)
	return mat

func drying_rack(y: float) -> void:
	cylinder(Vector3(-17.63,y+2.31,-39.60),Vector3(-17.63,y+2.31,-34.47),.018,brushed)
	for z in [-39.60,-34.47]:
		slab(-18,-17.965,z-.066,z+.066,y+2.235,y+2.385,brushed)
		cylinder(Vector3(-17.965,y+2.31,z),Vector3(-17.63,y+2.31,z),.025,bronze)
	var film := ShaderMaterial.new()
	film.shader = preload("res://assets/shaders/drying_film.gdshader")
	film.set_shader_parameter("emulsion",HERBARIUM)
	for i in 7:
		var strip := QuadMesh.new()
		strip.size = Vector2(.23,.78+(i%3)*.10)
		var z := -39.0+i*.62
		var negative := mesh_part(strip,Vector3(-17.63,y+2.29-strip.size.y*.5,z),film)
		negative.rotation.y = PI*.5
		negative.set_instance_shader_parameter("sample_offset",i*.113)
		slab(-17.66,-17.60,z-.043,z+.043,y+2.26,y+2.33,brushed)

func lounge() -> void:
	var y := Plan.LOUNGE_Y
	var spring := y+3
	slab(3,16.5,-42,-30,y-.24,y,builder.oak,true)
	for x in [3.42,15.92]:
		for z in [-40.9,-31.05]:
			var ground := Plan.COURT_Y if x < 9 else -.35
			cylinder(Vector3(x,ground,z),Vector3(x,y-.42,z),.19,limestone,true)
			cylinder(Vector3(x,y-.42,z),Vector3(x,y-.24,z),.25,brushed)
	for z in [-22.50,-14.25]:
		var ramp_y: float = inverse_lerp(Plan.RAMP_START,Plan.RAMP_END,z)*y
		cylinder(Vector3(5.35,Plan.COURT_Y,z),Vector3(5.35,ramp_y-.23,z),.20,limestone,true)
	var width := Structure.GUARD_WIDTH
	var lip := y+Structure.COPING_BASE
	var cap := y+Structure.GUARD_TOP
	# Both jambs seat on the same stone and brass section as the inclined guard.
	for x in [3.0,16.5-width]:
		slab(x,x+width,-42,-30,y,lip,limestone)
		slab(x,x+width,-42,-30,lip,cap,brushed)
		var edge := -42.0+width
		for z in [-39.0,-36.0,-33.0]:
			slab(x+.05,x+.10,edge,z-.045,cap,spring,builder.glass)
			slab(x+.03,x+width-.03,z-.045,z+.045,cap,spring,brushed)
			edge = z+.045
		slab(x+.05,x+.10,edge,-30.0-width,cap,spring,builder.glass)
	for z in [-42.0,-30.0-width]:
		var panes := [[3.0+width,12.0],[15.0,16.5-width]] if z < -40 else [[6.0-width,16.5-width]]
		var posts := [7.50,11.955,15.045] if z < -40 else [5.895,7.50,12.]
		for pane in panes:
			slab(pane[0],pane[1],z,z+width,y,lip,limestone)
			slab(pane[0],pane[1],z,z+width,lip,cap,brushed)
			var edge: float = pane[0]
			for post: float in posts:
				if post < pane[0] or post > pane[1]: continue
				if post-.045 > edge+.00001: slab(edge,post-.045,z+.05,z+.10,cap,spring,builder.glass)
				slab(post-.045,post+.045,z,z+width,cap,spring,brushed)
				edge = post+.045
			if pane[1] > edge+.00001: slab(edge,pane[1],z+.05,z+.10,cap,spring,builder.glass)
		for x in [3.0,16.5-width]:
			slab(x,x+width,z,z+width,cap,spring,brushed)
	# Three suspended brass reflectors follow the high slots in the roof.
	for x in [5.25,9.75,14.25]:
		slab(x-.25,x+.25,-41.55,-30.45,spring+.64,spring+.70,brushed)
		slab(x-.12,x+.12,-41.45,-30.55,spring+.62,spring+.64,lamp)
		for z in [-40.50,-31.50]:
			cylinder(Vector3(x-.20,spring+.70,z),Vector3(x-.20,spring+.99,z),.015,bronze)
	for row in [[6.70,-38.30,1.83],[9.30,-39.30,-1.11],[12.15,-34.6,2.17],[14.55,-36.15,-1.02]]:
		model(CHAIR,Vector3(row[0],y,row[1]),row[2])
	for pos in [Vector2(8.0,-38.65),Vector2(13.4,-35.45)]:
		var point := Vector3(pos.x,y,pos.y)
		var wool := ShaderMaterial.new()
		wool.shader = preload("res://assets/shaders/woven_rug.gdshader")
		wool.set_shader_parameter("wool",Color("315556") if pos.x < 10 else Color("824e40"))
		var rug := PlaneMesh.new()
		rug.size = Vector2(4.2,3.0)
		mesh_part(rug,point+Vector3.UP*.008,wool).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cylinder(point,point+Vector3.UP*.09,.33,bronze)
		cylinder(point+Vector3.UP*.09,point+Vector3.UP*.43,.096,brushed)
		cylinder(point+Vector3.UP*.43,point+Vector3.UP*.49,.50,builder.plinth_stone,true)
	model(MONSTERA,Vector3(15.35,y,-40.75),.7)
	model(CALATHEA,Vector3(7.05,y,-31.15),2.1)
	light(Vector3(10,y+2.55,-35.70),"ffe7bb",1.8,10)
	var vista := ShaderMaterial.new()
	vista.shader = preload("res://assets/shaders/lounge_vista.gdshader")
	vista.set_shader_parameter("ridge",preload("res://assets/textures/museum/imagination/autumn_ridge.jpg"))
	vista.render_priority = -12
	var dome := SphereMesh.new()
	dome.radius = 65
	dome.height = 130
	var horizon := mesh_part(dome,Vector3(9.75,7.6,-36),vista)
	horizon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func model(scene: PackedScene, at: Vector3, yaw: float) -> Node3D:
	var node := scene.instantiate() as Node3D
	node.position = at
	node.rotation.y = yaw
	if Screening.contains(at): screening.fit_model(node)
	root.add_child(node)
	return node

func light(at: Vector3, color: String, energy: float, reach: float) -> void:
	var source := OmniLight3D.new()
	source.position = at
	source.light_color = Color(color)
	source.light_energy = energy
	source.omni_range = reach
	source.omni_attenuation = 1.15
	root.add_child(source)
