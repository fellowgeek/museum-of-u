extends RefCounted
const Builder = preload("res://scripts/museum/gallery_builder.gd")

static func run(h: SceneTree) -> void:
	await h.wait_for_art()
	var view: SubViewport
	var camera: Camera3D
	if DisplayServer.get_name()!="headless":
		# A Metal render target continues drawing when macOS launches Godot hidden.
		view = SubViewport.new()
		view.size = Vector2i(1280,800)
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		view.world_3d = h.world.get_world_3d()
		h.root.add_child(view)
		camera = Camera3D.new()
		view.add_child(camera)
		camera.make_current()
		h.actor._cursor_locked = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for target in [1,2,3,2,1,0]:
		var expected: Dictionary = h.manager.required_chunks_at(Vector2i(0,target))
		var needs_neighbor: bool = not h.manager.active_chunks_snapshot().has_all(expected.keys())
		# The current and preceding wings are already walkable at the doorway.
		assert(h.manager.active_chunks_snapshot().has(Vector2i(0,target)))
		h.actor.position = Vector3(0,.04,(target-h.manager.origin_wing)*Builder.STRIDE+1.)
		if camera:
			camera.position = h.actor.position+Vector3.UP*1.58
			camera.reset_physics_interpolation()
		var samples: Array[float] = []
		var finished := false
		for frame in 2400:
			var before := stage_name(h.manager)
			var start := Time.get_ticks_usec()
			if view: RenderingServer.force_draw(false)
			var after_draw := Time.get_ticks_usec()
			await h.process_frame
			var frame_ms := (Time.get_ticks_usec()-start)/1000.
			samples.append(frame_ms)
			if frame_ms>40.:
				print("STREAM SLOW FRAME wing %d frame %d, %.1f ms (draw %.1f ms), %s to %s"%[target,frame,frame_ms,(after_draw-start)/1000.,before,stage_name(h.manager)])
			var resident: Dictionary = h.manager.active_chunks_snapshot()
			assert(resident.size()<=3 and resident.has(Vector2i(0,target)))
			if frame==0 and needs_neighbor:
				assert(not resident.has_all(expected.keys()),"A new neighbor must yield to walking at the frontier")
				check_floor(h,resident[Vector2i(0,target)])
			if frame>=3 and resident.size()==expected.size() and resident.has_all(expected.keys()):
				finished = true
				break
		assert(finished,"Required neighbors must finish preparing")
		check_floor(h,h.manager.active_chunks_snapshot()[Vector2i(0,target)])
		samples.sort()
		print("STREAM FRONTIER wing %d, %d frames, p95 %.2f ms, longest %.2f ms"%[target,samples.size(),samples[floori((samples.size()-1)*.95)],samples.back()])
		if view and target==3:
			var doorway: float = (target-h.manager.origin_wing)*Builder.STRIDE
			for side in [-1.,1.]:
				for shift in [0.,.14]:
					camera.position = Vector3(.78+shift,1.54,doorway+2.3*side)
					camera.look_at(Vector3(0,2.15,doorway))
					camera.reset_physics_interpolation()
					for settle in 3: await h.process_frame
					RenderingServer.force_draw(false)
					var frame := view.get_texture().get_image()
					assert(frame.save_jpg(h.directory.path_join("doorway-%s-%.2f.jpg"%[side,shift]),.94)==OK)
	await cancel_neighbor(h,0,1,2)
	# Establish the destination immediately for a saved pose or developer jump.
	h.actor.position.z = 37.*Builder.STRIDE+1.
	await h.process_frame
	await h.process_frame
	await h.manager.finish_preparation()
	assert(h.manager.origin_wing==37 and h.manager.active_chunks_snapshot().has(Vector2i(0,37)))
	assert(h.manager.active_chunks_snapshot().size()==3)
	h.actor.position.z = (2-h.manager.origin_wing)*Builder.STRIDE+1.
	await h.process_frame
	await h.process_frame
	await h.manager.finish_preparation()
	await cancel_neighbor(h,2,1,0)
	if view: view.free()
	print("STREAM FRONTIER PASS: six walkable crossings, two mid-build reversals, rebased jumps and bounded residency")

static func check_floor(h: SceneTree, wing: Node3D) -> void:
	var feet := wing.to_local(h.actor.global_position)
	var hit: Dictionary = h.ray(wing,feet+Vector3.UP*.35,feet-Vector3.UP*.35)
	assert(not hit.is_empty() and hit.collider.is_in_group("museum_floor"),"Solid floor at the doorway while its neighbor loads")

static func cancel_neighbor(h: SceneTree, home: int, enter: int, missing: int) -> void:
	# Exercise both a regular wing and the entrance landmark with its projectors.
	var residents: Dictionary = h.manager.active_chunks_snapshot()
	var orphan_count := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	h.actor.position.z = (enter-h.manager.origin_wing)*Builder.STRIDE+1.
	for frame in 600:
		await h.process_frame
		if h.manager._preparing!=null and h.manager._preparing.worker!=null: break
	assert(h.manager._preparing!=null and h.manager._preparing.coord==Vector2i(0,missing))
	assert(h.manager._preparing.worker!=null)
	h.actor.position.z = (home-h.manager.origin_wing)*Builder.STRIDE+1.
	for frame in 600:
		await h.process_frame
		assert(not h.manager.active_chunks_snapshot().has(Vector2i(0,missing)))
		if h.manager._preparing==null and h.manager._chunks_to_load.is_empty(): break
	assert(h.manager._preparing==null and h.manager.active_chunks_snapshot().has_all(residents.keys()))
	assert(int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))<=orphan_count,"Discard every node in a cancelled wing")

static func stage_name(manager: Node) -> String:
	var job = manager._preparing
	if job==null: return "resident"
	if job.worker!=null: return "CPU bake"
	if not job.tasks.is_empty(): return str(job.tasks.front().get_method())
	return "publish"
