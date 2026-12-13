extends RefCounted
## Furnishings and mounted photographic studies shared by the two cinemas.
const CHAIR := preload("res://assets/models/museum/modern_arm_chair_01/modern_arm_chair_01.glb")
const SOFA := preload("res://assets/models/museum/sofa_03/sofa_03.glb")
const CINE_CAMERA := preload("res://assets/models/museum/vintage_video_camera/vintage_video_camera.glb")
const RANGEFINDER := preload("res://assets/models/museum/camera_01/camera_01.glb")
const SCONCE := preload("res://assets/models/museum/industrial_wall_sconce/industrial_wall_sconce.glb")
const CLOCK := preload("res://assets/models/museum/mantel_clock_01/mantel_clock_01.glb")
const BIRD := preload("res://assets/textures/museum/imagination/muybridge_bird.jpg")
const HANDS := preload("res://assets/textures/museum/imagination/muybridge_hands.jpg")
const BOTANICAL := preload("res://assets/textures/museum/imagination/talbot_botanical.jpg")
const YORK := preload("res://assets/textures/museum/imagination/talbot_york.jpg")
const CHESS := preload("res://assets/textures/museum/imagination/talbot_chess.jpg")
var wing: RefCounted
var dark_wood: ShaderMaterial
var opal: StandardMaterial3D

func _init(owner: RefCounted) -> void:
	wing = owner
	dark_wood = wing.builder.uprights.duplicate()
	dark_wood.set_shader_parameter("stain", Color("81513d"))
	opal = wing.finish("f8deac", .03, .37)
	opal.emission_enabled = true
	opal.emission = Color("ffce85")
	opal.emission_energy_multiplier = 1.15

func print_on_wall(at: Vector3, width: float, plate: Texture2D, yaw := 0.0) -> void:
	var height := width * plate.get_height() / plate.get_width()
	var size := Vector2(width,height) + Vector2.ONE*minf(width,height)*.18
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/shaders/archival_mount.gdshader")
	mat.set_shader_parameter("plate",plate)
	mat.set_shader_parameter("span",size)
	var mount := BoxMesh.new()
	mount.size = Vector3(size.x,size.y,.048)
	var print_mesh: MeshInstance3D = wing.mesh_part(mount,at+Vector3.BACK.rotated(Vector3.UP,yaw)*.024,mat)
	print_mesh.rotation.y = yaw

func curtain(at: Vector3, size: Vector2, yaw: float, tint: Color) -> void:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/shaders/cinema_velvet.gdshader")
	mat.set_shader_parameter("dye",tint)
	mat.set_shader_parameter("span",size)
	var cloth := QuadMesh.new()
	cloth.size = size
	cloth.subdivide_width = ceili(size.x/.028)
	cloth.subdivide_depth = 7
	var hanging: MeshInstance3D = wing.mesh_part(cloth,at,mat)
	hanging.rotation.y = yaw
	hanging.extra_cull_margin = .28
	var along := Vector3.RIGHT.rotated(Vector3.UP,yaw)
	var rod := at + Vector3.UP*(size.y*.5+.025) + Vector3.BACK.rotated(Vector3.UP,yaw)*.08
	wing.cylinder(rod-along*(size.x*.5+.065),rod+along*(size.x*.5+.065),.031,wing.brushed)

func sconce(at: Vector3, yaw: float, energy := 2.6) -> void:
	var outward := Vector3.BACK.rotated(Vector3.UP,yaw)
	wing.model(SCONCE,at+outward*.136,yaw)
	var origin := at+outward*.275+Vector3.UP*.088
	var bulb := SphereMesh.new()
	bulb.radius = .036
	bulb.height = .064
	wing.mesh_part(bulb,origin,opal)
	var glow := SpotLight3D.new()
	glow.position = origin
	glow.light_color = Color("ffd29b")
	glow.light_energy = energy
	glow.spot_range = 4.4
	glow.spot_angle = 50
	glow.distance_fade_enabled = true
	glow.distance_fade_begin = 15
	wing.root.add_child(glow)
	glow.basis = Basis.looking_at((Vector3.DOWN+outward*.32).normalized(),outward)

func basement() -> void:
	var y := -7.5
	for z in [-84.9,-81.9]:
		for x in [-11.25,-9.60,-5.35,-3.65,.60,2.25]:
			wing.model(CHAIR,Vector3(x,y,z),PI)
		for x in [-10.425,-4.50,1.425]:
			var foot := Vector3(x,y,z)
			wing.cylinder(foot,foot+Vector3.UP*.048,.20,wing.bronze)
			wing.cylinder(foot+Vector3.UP*.048,foot+Vector3.UP*.49,.039,wing.brushed)
			wing.slab(x-.22,x+.22,z-.26,z+.26,y+.49,y+.53,dark_wood)
	for side in [-1,1]:
		var x := -17.70 if side < 0 else 8.70
		var yaw := PI*.5 if side < 0 else -PI*.5
		for z in [-88.25,-82.95]:
			curtain(Vector3(x,y+3.0,z),Vector2(2.40,4.96),yaw,Color("195354"))
		for z in [-90.0,-86.7,-80.0]:
			sconce(Vector3(-18 if side < 0 else 9,y+2.33,z),yaw,.75)
	# The two study cases sit on either side of the center projector.
	for x in [-7.7,-1.25]:
		wing.slab(x-1.16,x+1.16,-76.08,-75.46,y,y+.13,wing.bronze)
		wing.slab(x-1.12,x+1.12,-76.03,-75.46,y+.13,y+.85,dark_wood)
		wing.slab(x-1.18,x+1.18,-76.10,-75.45,y+.85,y+.91,wing.brushed)
		for side in [-1,1]:
			wing.cylinder(Vector3(x+side*1.10,y+.91,-75.55),Vector3(x+side*1.10,y+1.53,-75.55),.018,wing.brushed)
		wing.slab(x-1.13,x+1.13,-75.64,-75.50,y+1.53,y+1.57,dark_wood)
		wing.slab(x-.97,x+.97,-75.625,-75.585,y+1.521,y+1.53,opal)
	wing.model(CINE_CAMERA,Vector3(-7.7,y+.91,-75.76),2.75)
	wing.model(RANGEFINDER,Vector3(-1.25,y+.91,-75.78),2.9)
	for x in [-8.35,-.56]:
		var foot := Vector3(x,y+.91,-75.80)
		wing.cylinder(foot,foot+Vector3.UP*.13,.093,wing.bronze)
		wing.cylinder(foot+Vector3.UP*.13,foot+Vector3.UP*.155,.101,wing.brushed)
		wing.cylinder(foot+Vector3.UP*.155,foot+Vector3.UP*.174,.078,wing.finish("243b38",.48,.17))
	print_on_wall(Vector3(-7.70,y+2.90,-75.422),2.08,BIRD,PI)
	print_on_wall(Vector3(-1.25,y+2.96,-75.422),1.75,HANDS,PI)
	for x in [-10.18,1.20]:
		film_reel(Vector3(x,y+2.42,-75.59))

func film_reel(center: Vector3) -> void:
	var axis := Vector3.FORWARD
	wing.cylinder(center-axis*.17,center+axis*.04,.085,wing.brushed)
	wing.cylinder(center-axis*.03,center+axis*.03,.239,dark_wood)
	for offset in [-.055,.055]:
		var face: Vector3 = center+axis*offset
		var flange := TorusMesh.new()
		flange.inner_radius = .344
		flange.outer_radius = .385
		flange.rings = 60
		flange.ring_segments = 8
		var rim: MeshInstance3D = wing.mesh_part(flange,face,wing.brushed)
		rim.rotation.x = PI*.5
		for i in 6:
			var spoke := BoxMesh.new()
			spoke.size = Vector3(.066,.285,.014)
			var direction := Vector3.UP.rotated(Vector3.BACK,i*TAU/6.)
			var web: MeshInstance3D = wing.mesh_part(spoke,face+direction*.218,wing.brushed)
			web.rotation.z = i*TAU/6.

func courts_and_archive() -> void:
	var y := -4.5
	# Three early photographs face the sheltered walk behind the feature wall.
	for study in [[-6.6,BOTANICAL,1.30],[-3.6,YORK,1.68],[-.50,CHESS,1.45]]:
		print_on_wall(Vector3(study[0],y+1.57,-42.242),study[2],study[1],PI)
	sconce(Vector3(-5.07,y+2.03,-42.242),PI)
	sconce(Vector3(-2.05,y+2.03,-42.242),PI)
	# Recessed ash skirting returns at the darkroom's two solid corners.
	wing.slab(-18,-17.944,-42,-30,y,y+.135,dark_wood)
	wing.slab(-17.944,-9.2,-30.056,-30,y,y+.135,dark_wood)
	wing.slab(-17.944,-11.7,-42,-41.944,y,y+.135,dark_wood)
	wing.model(RANGEFINDER,Vector3(-17.27,y+.87,-39.39),1.15)
	print_on_wall(Vector3(-15.42,y+1.62,-29.998),.90,BOTANICAL,PI)
	# A low ceramic group marks the protected end of Aperture Court.
	wing.slab(8.14,8.91,-38.78,-35.98,y,y+.10,wing.bronze)
	wing.slab(8.19,8.86,-38.73,-36.03,y+.10,y+.48,wing.builder.plinth_stone)
	wing.model(preload("res://assets/models/museum/alba_ceramics/alba_ceramics.glb"),Vector3(8.53,y+.48,-37.38),PI*.5)

func reading_lounge() -> void:
	var y := 6.0
	wing.slab(8.70,11.22,-30.86,-30.36,y,y+.11,wing.bronze)
	wing.slab(8.75,11.17,-30.82,-30.39,y+.11,y+.76,dark_wood)
	wing.slab(8.67,11.25,-30.89,-30.33,y+.76,y+.82,wing.builder.plinth_stone)
	wing.model(CLOCK,Vector3(9.27,y+.82,-30.63),PI)
	wing.model(CINE_CAMERA,Vector3(10.77,y+.82,-30.66),-2.53)
	# Closed exhibition catalogues show the same images installed downstairs.
	for item in [[8.05,-38.69,BOTANICAL,-.14],[13.48,-35.46,BIRD,.21]]:
		var cover := BoxMesh.new()
		cover.size = Vector3(.29,.022,.22)
		var book: MeshInstance3D = wing.mesh_part(cover,Vector3(item[0],y+.501,item[1]),dark_wood)
		book.rotation.y = item[3]
		var page := QuadMesh.new()
		page.size = Vector2(.24,.17)
		var ink := StandardMaterial3D.new()
		ink.albedo_texture = item[2]
		ink.roughness = .82
		var jacket: MeshInstance3D = wing.mesh_part(page,book.position+Vector3.UP*.0115,ink)
		jacket.rotation = Vector3(-PI*.5,item[3],0)
