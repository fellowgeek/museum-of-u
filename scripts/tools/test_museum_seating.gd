extends SceneTree
## Exercise desktop seating against the imported furniture in a generated museum.
const Seat = preload("res://scripts/props/museum_seat.gd")
var world: Node3D
var player: CharacterBody3D
var output := "res://captures/museum-seating"

func _init() -> void:
	call_deferred("run")

func run() -> void:
	var override := OS.get_environment("MUSEUM_SEATING_CAPTURE_DIR")
	if not override.is_empty():
		assert(override.begins_with("res://captures/"))
		output = override
	var graphical := DisplayServer.get_name() != "headless"
	if graphical: assert(DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output)) == OK)
	create_timer(180.0).timeout.connect(func():
		push_error("Museum seating test timed out")
		quit(1))
	world = load("res://scenes/museum/museum.tscn").instantiate()
	world.get_node("ChunkManager").photo_directory_override = ProjectSettings.globalize_path("res://sample")
	root.add_child(world)
	var manager := world.get_node("ChunkManager")
	await manager.finish_preparation()
	manager.set_process(false)
	player = world.get_node("Player")
	player.game_input.set_process(false)
	player.game_input.active_device = -1
	player.game_input.focused = true
	var counts := {}
	for model: Node3D in world.find_children("*", "Node3D", true, false):
		var id := model.scene_file_path.get_file().get_basename()
		if not Seat.EYE_POSITIONS.has(id): continue
		await check_seat(model, id if graphical and not counts.has(id) else "")
		if id == "carved_bench" and not counts.has(id):
			Input.action_press("crouch")
			await check_seat(model, "", true)
			Input.action_release("crouch")
		counts[id] = counts.get(id, 0) + 1
	assert(counts.size() == Seat.EYE_POSITIONS.size(), "All six furniture assets must appear in the visit")
	world.get_node("Music").stop()
	world.free()
	await create_timer(.4).timeout
	print("MUSEUM SEATING PASS: %s, animated E sit/stand, clear camera paths, fixed capsule and eye, VR-origin exclusion and 180-degree yaw" % str(counts))
	quit()

func check_seat(model: Node3D, capture: String, crouched_rear := false) -> void:
	assert(await approach(model, crouched_rear), "A reachable seat at %s" % str(model.global_position))
	if crouched_rear: assert(player.neck.position.y < 1.0, "Start below the tall backrest")
	assert(player.interaction_prompt.visible and player.interaction_prompt.text == "E — Sit")
	var approach_position := player.global_position
	var approach_view: Transform3D = player.neck.transform
	var approach_camera: Transform3D = player.camera.transform
	var approach_eye: Vector3 = player.camera.global_position
	player.interact(player.camera)
	assert(not player._seated, "A VR-origin interaction cannot seat the desktop rig")
	interact_key()
	var eye := Seat.eye_position(model)
	var forward := model.global_basis.z.normalized()
	Input.action_press("move_forward")
	await check_transition(approach_eye, eye, approach_position, capture + "-sitting" if not capture.is_empty() else "")
	Input.action_release("move_forward")
	assert(player._seated and player.velocity == Vector3.ZERO)
	assert(player.camera.global_position.is_equal_approx(eye))
	assert((-player.camera.global_basis.z).is_equal_approx(forward), "Seated view faces the furniture front")
	Input.action_press("move_forward")
	Input.action_press("jump")
	await physics_frame
	await physics_frame
	Input.action_release("move_forward")
	Input.action_release("jump")
	assert(player.global_position.is_equal_approx(approach_position), "Movement and jump are suppressed while seated")
	assert(player.interaction_prompt.visible and player.interaction_prompt.text == "E — Stand")
	if not capture.is_empty(): await save_view(capture + "-forward")
	for direction in [-1.0, 1.0]:
		player._apply_look(Vector2(direction * TAU, 0))
		var facing: Vector3 = -player.camera.global_basis.z
		assert(facing.is_equal_approx(forward.rotated(Vector3.UP, -direction * PI * .5)))
		assert(player.camera.global_position.is_equal_approx(eye), "Looking pivots at the seated eye")
		if not capture.is_empty(): await save_view(capture + ("-left" if direction < 0.0 else "-right"))
	interact_key()
	player._seat_transition.finished.connect(func():
		assert(player.neck.transform.is_equal_approx(approach_view) and player.camera.transform.is_equal_approx(approach_camera))
	)
	await check_transition(eye, approach_eye, approach_position, capture + "-standing" if not capture.is_empty() else "")
	assert(not player._seated and player.global_position.is_equal_approx(approach_position))
	assert(player.can_stand(), "Standing returns to the unobstructed approach")

func check_transition(from: Vector3, to: Vector3, body: Vector3, capture: String) -> void:
	assert(player._seat_transition != null and player.camera.global_position.is_equal_approx(from), "E starts at the current camera position")
	var travel := to - from
	var previous := from
	var saw_midpoint := false
	var space := world.get_world_3d().direct_space_state
	var final_eye: Array[Vector3] = []
	player._seat_transition.finished.connect(func(): final_eye.append(player.camera.global_position))
	while player._seat_transition != null:
		await process_frame
		var eye: Vector3 = player.camera.global_position
		assert(player.global_position.is_equal_approx(body), "The player capsule stays at the approach during the camera animation")
		if not eye.is_equal_approx(previous):
			var segment := PhysicsRayQueryParameters3D.create(previous, eye, 1, [player.get_rid()])
			assert(space.intersect_ray(segment).is_empty(), "The animated eye path clears geometry")
		previous = eye
		var progress := (eye - from).dot(travel) / travel.length_squared()
		if not saw_midpoint and progress > .30 and progress < .70:
			saw_midpoint = true
			if not capture.is_empty(): await save_view(capture)
	assert(saw_midpoint and final_eye.size() == 1 and final_eye[0].is_equal_approx(to), "The camera passes through an intermediate view and reaches its destination")

func approach(model: Node3D, crouched_rear: bool) -> bool:
	var space := world.get_world_3d().direct_space_state
	var angles := [PI, PI * .75, -PI * .75] if crouched_rear else [0.0, PI * .25, -PI * .25, PI * .5, -PI * .5, PI]
	for angle: float in angles:
		var offset := (model.global_basis.z.normalized() * 1.20).rotated(Vector3.UP, angle)
		var at := model.global_position + offset
		var floor_query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * .15, at - Vector3.UP, 1, [player.get_rid()])
		var floor_hit := space.intersect_ray(floor_query)
		if floor_hit.is_empty() or floor_hit.normal.y < .7: continue
		player.global_position = floor_hit.position + Vector3.UP * .022
		player.velocity = Vector3.ZERO
		player.neck.rotation = Vector3(0.0, atan2(offset.x, offset.z), 0.0)
		player.camera.position = Vector3.ZERO
		if not player.can_stand(): continue
		for tick in (26 if crouched_rear else 5):
			var to_seat: Vector3 = model.global_position + Vector3.UP * .44 - player.camera.global_position
			player.camera.rotation.x = atan2(to_seat.y, Vector2(to_seat.x, to_seat.z).length())
			await physics_frame
		if player.is_on_floor() and Seat.target(player.camera, player) == model:
			await physics_frame
			return true
	return false

func interact_key() -> void:
	var event := InputEventKey.new()
	event.pressed = true
	event.physical_keycode = KEY_E
	player._input(event)

func save_view(name: String) -> void:
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_jpg(output.path_join(name + ".jpg"), .90) == OK)
