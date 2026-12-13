extends SceneTree
## Run headless for the contract, or windowed for real B/P dispatch and PNG capture.
const Format = preload("res://scripts/diagnostics/bug_report.gd")
const Capture = preload("res://scripts/diagnostics/developer_capture.gd")

func _init() -> void:
	call_deferred("run")

func run() -> void:
	var world = load("res://scenes/museum/museum.tscn").instantiate()
	root.add_child(world)
	var player = world.get_node("Player")
	var manager = world.get_node("ChunkManager")
	var capture = world.get_node("DeveloperCapture")
	player.set_physics_process(false)
	await manager.finish_preparation()
	manager.set_process(false)
	if not GameSettings.replay_report.is_empty():
		assert(paused and capture.replay_paused)
		assert_pose(player.bug_pose(), GameSettings.replay_report.player)
		var coord = manager.world_to_chunk_coords(player.global_position)
		assert(manager._last_player_chunk == coord and manager._active_chunks.has(coord))
		assert(manager._chunks_to_load.is_empty())
		assert(manager._active_chunks.size() == manager.required_chunks_at(coord).size())
		await process_frame
		assert_pose(player.bug_pose(), GameSettings.replay_report.player)
		if DisplayServer.get_name() != "headless":
			await key_capture(KEY_P, capture)
		key(KEY_ENTER)
		assert(not paused and not capture.replay_paused)
		print("BUG REPLAY PASS: exact saved pose, remote initial chunks, paused stability and resume")
		quit()
		return
	var loader := SettingsLoader.new()
	assert(loader.validate({}).diagnostics.bug_capture_enabled)
	assert(not loader.validate({"diagnostics":{"bug_capture_enabled":false}}).diagnostics.bug_capture_enabled)
	for invalid in [0, "false", null]:
		assert(loader.validate({"diagnostics":{"bug_capture_enabled":invalid}}).diagnostics.bug_capture_enabled)
	assert(loader.validate({"diagnostics":{"capture_location":"user"}}).diagnostics.capture_location == "user")
	assert(loader.validate({"diagnostics":{"capture_location":"bad"}}).diagnostics.capture_location == "sibling")
	assert(SettingsLoader.default_path("/Games/Museum of U.app/Contents/MacOS/Museum of U", false, "") == "/Games/museum.settings.json")
	assert(SettingsLoader.default_path("C:/Games/Museum of U.exe", false, "") == "C:/Games/museum.settings.json")
	assert(SettingsLoader.default_path("/opt/game/museum", false, "") == "/opt/game/museum.settings.json")
	var guide = player.get_node("UI/HintLabel")
	assert(("B: Bug report" in guide.text) == GameSettings.value("diagnostics.bug_capture_enabled"))
	assert("P: Screenshot" in guide.text)
	var output := "res://captures/bug-capture/test-" + str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(output)
	# Remote wing camera position, nonzero yaw/pitch/bob and a partially crouched capsule.
	player.global_position = Vector3(-31.5, 0.1, 40.5)
	player.rotation.y = 0.1
	player.neck.rotation.y = -0.7
	player.neck.position.y = 1.05
	player.camera.rotation.x = -0.23
	player.camera.position = Vector3(0.01, -0.012, 0.0)
	player.velocity = Vector3(0.2, -0.1, 0.3)
	player._is_crouching = true
	player.collision_shape.shape.height = 1.2
	player.stamina = 37.5
	player._bob_timer = 2.4
	player.flashlight.show()
	manager._last_player_chunk = manager.world_to_chunk_coords(player.global_position)
	manager._update_chunks(true)
	var report: Dictionary = capture.make_report()
	assert(Format.validate_report(report).is_empty())
	assert(report.has("soundscape") and report.soundscape.has("active_chunks") and report.soundscape.version == "1-museum-diagnostics")
	assert(report.settings.world.seed_mode == "fixed" and report.settings.world.seed == GameSettings.resolved_seed)
	assert(GameSettings.snapshot().world.seed_mode == report.original_seed_mode)
	var image := Image.create(8, 8, false, Image.FORMAT_RGB8)
	image.fill(Color.RED)
	var first := Format.save_bundle(output, report, image)
	var second := Format.save_bundle(output, report, image)
	assert(first.path.ends_with("bug-report-001") and second.path.ends_with("bug-report-002"))
	assert(Image.load_from_file(first.path.path_join("screenshot.png")).get_pixel(0,0) == Color.RED)
	assert(Format.read_report(first.path).has("report"))
	var replay := loader.load_launch(["--replay-bug", first.path], "", true, "")
	assert(loader.fatal_error.is_empty() and replay == report.settings)
	assert_pose(loader.replay_report.player, report.player)
	var legacy := report.duplicate(true)
	legacy.settings.display.erase("resolution")
	assert(Format.write_json(output.path_join("legacy-resolution.json"),legacy)==OK)
	var legacy_settings := loader.load_launch(["--replay-bug",output.path_join("legacy-resolution.json")],"",true,"")
	assert(loader.fatal_error.is_empty() and legacy_settings.display.resolution=="native")
	assert(GameSettings.identity_for(legacy_settings,int(legacy.resolved_seed))==legacy.generation_id)
	legacy.settings.display.resolution="invalid"
	assert(Format.write_json(output.path_join("invalid-resolution.json"),legacy)==OK)
	loader.load_launch(["--replay-bug",output.path_join("invalid-resolution.json")],"",true,"")
	assert(not loader.fatal_error.is_empty(),"Explicit malformed resolution is not a legacy omission")
	loader.load_launch(["--replay-bug=" + first.path, "--seed=12"], "", true, "")
	assert(not loader.fatal_error.is_empty())
	loader.load_launch(["--replay-bug"], "", true, "")
	assert(not loader.fatal_error.is_empty())
	assert(Format.read_report(output.path_join("missing")).has("error"))
	for invalid in [null, {}, {"report_version":999}]: assert(not Format.validate_report(invalid).is_empty())
	for invalid in [[1,2], [1,2,"3"], [1,2,INF], [1,2,10000001]]:
		var corrupt := report.duplicate(true)
		corrupt.player.position = invalid
		assert(not Format.validate_report(corrupt).is_empty())
	var corrupt := report.duplicate(true)
	corrupt.settings.erase("player")
	Format.write_json(output.path_join("invalid.json"), corrupt)
	loader.load_launch(["--replay-bug", output.path_join("invalid.json")], "", true, "")
	assert(not loader.fatal_error.is_empty())
	Format.write_text(output.path_join("blocked"), "file blocks directory creation")
	assert(Format.save_bundle(output.path_join("blocked"), report, image).has("error"))
	var shot1 := Format.save_screenshot(output, image)
	var shot2 := Format.save_screenshot(output, image)
	assert(shot1.path != shot2.path and FileAccess.file_exists(shot1.path))
	# Restore the ordinary spawn view for real GPU evidence; headless uses remote replay fixture.
	if DisplayServer.get_name() != "headless":
		player.global_position = Vector3(4.5, 0.1, 4.5)
		player.rotation = Vector3.ZERO
		player.neck.rotation = Vector3.ZERO
		player.camera.rotation.x = 0.0
		manager._last_player_chunk = Vector2i.ZERO
		manager._update_chunks(true)
		for i in range(5): await process_frame
		if GameSettings.value("diagnostics.bug_capture_enabled"):
			await key_capture(KEY_B, capture)
			var saved := Format.read_report(capture.last_result.path)
			assert_pose(saved.report.player, player.bug_pose())
			assert(loader.validate(saved.report.settings) == report.settings)
			print("BUG_GPU_REPORT=", capture.last_result.path)
			var previous: Dictionary = capture.last_result
			key(KEY_B, true)
			assert(not capture.busy and capture.last_result == previous)
		else:
			key(KEY_B)
			assert(not capture.busy and capture.last_result.is_empty())
		await key_capture(KEY_P, capture)
		print("BUG_GPU_SCREENSHOT=", capture.last_result.path)
	else:
		key(KEY_B, true)
		assert(capture.last_result.is_empty())
		key(KEY_B)
		assert(capture.last_result.has("error") == GameSettings.value("diagnostics.bug_capture_enabled"))
		capture.last_result = {}
		key(KEY_P)
		assert(capture.last_result.has("error") and not capture.busy)
	Format.write_text("res://captures/bug-capture/replay-path.txt", ProjectSettings.globalize_path(first.path))
	print("BUG CAPTURE PASS: schema, fixed seed, pose, numbering, PNG, invalid reports, write failure, input gating")
	quit()

func assert_pose(actual: Dictionary, expected: Dictionary) -> void:
	for field in expected:
		if expected[field] is Array:
			assert(Format.to_vector(actual[field]).is_equal_approx(Format.to_vector(expected[field])), field)
		elif Format.number(expected[field]): assert(is_equal_approx(actual[field], expected[field]), field)
		else: assert(actual[field] == expected[field], field)

func key(code: int, echo := false) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = true
	event.echo = echo
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)

func key_capture(code: int, capture: Node) -> void:
	key(code)
	# A second press while the first awaits drawing must not start another write.
	key(code)
	while capture.busy: await process_frame
	assert(capture.last_result.has("path"), str(capture.last_result))
