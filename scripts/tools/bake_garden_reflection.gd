extends SceneTree
## Bake the fixed court and tree line in garden-local coordinates for the pool.
const OUTPUT := "res://captures/outdoor/pool-reflection.jpg"
const NORMALS := [Vector3.RIGHT,Vector3.LEFT,Vector3.UP,Vector3.DOWN,Vector3.BACK,Vector3.FORWARD]
const UPS := [Vector3.UP,Vector3.UP,Vector3.FORWARD,Vector3.BACK,Vector3.UP,Vector3.UP]

func _init() -> void:
	call_deferred("bake")

func bake() -> void:
	assert(DisplayServer.get_name() != "headless")
	var world: Node3D = load("res://scenes/museum/museum.tscn").instantiate()
	var manager: MuseumManager = world.get_node("ChunkManager")
	manager.photo_directory_override = ProjectSettings.globalize_path("res://sample")
	root.add_child(world)
	world.get_node("Player").set_physics_process(false)
	await manager.finish_preparation()
	var garden: Node3D = manager.active_chunks_snapshot()[Vector2i.ZERO].get_node("OutdoorGarden")
	var water: MeshInstance3D = garden.get_node("ReflectingPool")
	water.hide()
	garden.get_node("Spill").hide()
	# Drive the same room-local daylight as the visitor camera. The six
	# offscreen faces share this world but do not drive its effects node.
	var observer := Camera3D.new()
	world.add_child(observer)
	observer.global_position = water.global_position + Vector3.UP*.12
	observer.make_current()
	var port := SubViewport.new()
	port.size = Vector2i(768,768)
	port.world_3d = world.get_world_3d()
	port.msaa_3d = Viewport.MSAA_4X
	port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(port)
	var cam := Camera3D.new()
	cam.fov = 90
	cam.near = .035
	port.add_child(cam)
	cam.global_position = observer.global_position
	var faces: Array[Image] = []
	for i in NORMALS.size():
		cam.look_at(cam.global_position+garden.global_basis*NORMALS[i],garden.global_basis*UPS[i])
		for frame in 3: await RenderingServer.frame_post_draw
		faces.append(port.get_texture().get_image())
	var panorama := Image.create(2048,1024,false,Image.FORMAT_RGB8)
	for y in panorama.get_height():
		var theta := PI*(y+.5)/panorama.get_height()
		for x in panorama.get_width():
			var phi := TAU*((x+.5)/panorama.get_width()-.5)
			var dir := Vector3(sin(theta)*cos(phi),cos(theta),sin(theta)*sin(phi))
			var axis := dir.abs().max_axis_index()
			var face := axis*2 + (1 if dir[axis]<0 else 0)
			var across: Vector3 = NORMALS[face].cross(UPS[face])
			var uv := Vector2(dir.dot(across),-dir.dot(UPS[face]))/absf(dir[axis])*.5+Vector2(.5,.5)
			var pixel := Vector2i(uv*port.size.x).clamp(Vector2i.ZERO,port.size-Vector2i.ONE)
			panorama.set_pixel(x,y,faces[face].get_pixelv(pixel))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT.get_base_dir()))
	assert(panorama.save_jpg(OUTPUT,.94) == OK)
	print("GARDEN REFLECTION BAKED ",OUTPUT)
	world.get_node("Music").stop()
	await create_timer(.4).timeout
	port.free()
	world.free()
	await create_timer(.45).timeout
	quit()
