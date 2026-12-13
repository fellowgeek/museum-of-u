extends Node3D
## Source-only turntable for actual imported assets, independent of gallery generation.
const Library = preload("res://scripts/museum/asset_library.gd")
var selected := 0
var subject: Node3D
var camera: Camera3D
var floor_mesh: MeshInstance3D
var label: Label
var sky_environment: Environment
var center := Vector3.ZERO
var distance := 2.0
var yaw := 0.45
var pitch := 0.2
var zoom := 1.0

func _ready() -> void:
	var world := WorldEnvironment.new()
	sky_environment = Environment.new()
	sky_environment.background_mode = Environment.BG_SKY
	var sky_material := PanoramaSkyMaterial.new()
	sky_material.panorama = preload("res://assets/textures/museum/partly_cloudy_2k.hdr")
	var sky := Sky.new()
	sky.sky_material = sky_material
	sky_environment.sky = sky
	sky_environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	sky_environment.ambient_light_energy = 0.3
	sky_environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	sky_environment.tonemap_exposure = 0.7
	world.environment = sky_environment
	add_child(world)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-48,-35,0)
	key.light_energy = 0.85
	key.shadow_enabled = true
	key.shadow_bias = 0.01
	key.shadow_normal_bias = 0.05
	key.directional_shadow_max_distance = 20
	add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-28,135,0)
	fill.light_energy = 0.2
	add_child(fill)
	floor_mesh = MeshInstance3D.new()
	var floor_shape := PlaneMesh.new()
	floor_shape.size = Vector2(80,80)
	floor_mesh.mesh = floor_shape
	var neutral := StandardMaterial3D.new()
	neutral.albedo_color = Color(0.38,0.4,0.42)
	neutral.roughness = 0.85
	floor_mesh.material_override = neutral
	add_child(floor_mesh)
	camera = Camera3D.new()
	camera.near = 0.01
	camera.fov = 42
	add_child(camera)
	camera.make_current()
	var overlay := CanvasLayer.new()
	add_child(overlay)
	label = Label.new()
	label.position = Vector2(24,20)
	label.add_theme_font_size_override("font_size",20)
	label.add_theme_color_override("font_color",Color(0.08,0.13,0.16))
	label.add_theme_color_override("font_shadow_color",Color(1,1,1,0.85))
	label.add_theme_constant_override("shadow_offset_x",1)
	label.add_theme_constant_override("shadow_offset_y",1)
	overlay.add_child(label)
	select_asset(0)

static func visual_bounds(node: Node3D) -> AABB:
	return Library.visual_bounds(node)

func select_asset(index: int) -> void:
	selected = posmod(index,Library.ASSETS.size())
	if is_instance_valid(subject): subject.free()
	subject = Node3D.new()
	add_child(subject)
	var asset: Dictionary = Library.ASSETS[selected]
	floor_mesh.visible = asset.kind != "sky"
	if asset.kind == "model":
		var model = load("res://"+asset.runtime_path).instantiate()
		subject.add_child(model)
	elif asset.kind == "material":
		var sphere := MeshInstance3D.new()
		var shape := SphereMesh.new()
		shape.radius = 0.65
		shape.height = 1.3
		sphere.mesh = shape
		sphere.position.y = 0.65
		sphere.material_override = load("res://"+asset.runtime_path)
		subject.add_child(sphere)
	var bounds := visual_bounds(subject)
	center = bounds.get_center()
	distance = maxf(0.65,maxf(bounds.size.y,maxf(bounds.size.x,bounds.size.z))*2.1)
	zoom = 1.0
	yaw = 0.35
	pitch = 0.18
	if asset.kind == "sky":
		center = Vector3(0,0.5,-1)
		distance = 1.0
	label.text = "%s  (%d / %d)\nFree licensed source review • Art approval pending\n← / → select  •  Drag to orbit  •  Wheel zoom  •  R reset" % [asset.name,selected+1,Library.ASSETS.size()]
	update_camera()

func update_camera() -> void:
	if Library.ASSETS[selected].kind == "sky":
		camera.position = Vector3.ZERO
		camera.look_at(Vector3(sin(yaw),0.4+pitch,-cos(yaw)))
	else:
		camera.position = center + Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))*distance*zoom
		camera.look_at(center)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_RIGHT: select_asset(selected+1)
			KEY_LEFT: select_asset(selected-1)
			KEY_R: select_asset(selected)
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		yaw -= event.relative.x*0.006
		pitch = clampf(pitch+event.relative.y*0.006,-0.1,1.3)
		update_camera()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP: zoom = maxf(0.4,zoom*0.9)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN: zoom = minf(3.0,zoom/0.9)
		update_camera()
