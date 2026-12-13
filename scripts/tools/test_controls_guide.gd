extends SceneTree
const Loader = preload("res://scripts/settings/settings_loader.gd")

func _init() -> void:
	call_deferred("run")

func run() -> void:
	var loader := Loader.new()
	assert(loader.validate({}).ui.show_controls_guide)
	assert(not loader.validate({"ui": {"show_controls_guide": false}}).ui.show_controls_guide)
	for invalid in [0, "false", null]:
		assert(loader.validate({"ui": {"show_controls_guide": invalid}}).ui.show_controls_guide)
	assert(loader.validate(JSON.parse_string(FileAccess.get_file_as_string("res://configs/defaults.json"))) == SettingsSchema.defaults())
	var capture := "--guide-capture" in OS.get_cmdline_user_args()
	var scene = load("res://scenes/museum/museum.tscn" if capture else "res://scenes/player/player.tscn").instantiate()
	root.add_child(scene)
	var player = scene.get_node("Player") if capture else scene
	player.set_physics_process(false)
	var guide = player.get_node("UI/HintLabel")
	var crosshair = player.get_node("UI/Crosshair")
	assert(crosshair.visible)
	if not GameSettings.value("ui.show_controls_guide"):
		assert(not guide.visible and guide._fade == null)
	else:
		guide._fade.pause()
		assert(guide.visible and guide.modulate.a == 1.0)
		guide._fade.custom_step(29.9)
		assert(guide.visible and guide.modulate.a == 1.0)
		await capture_frame(capture, "visible")
		guide._fade.custom_step(0.6)
		assert(guide.visible and is_equal_approx(guide.modulate.a, 0.5))
		await capture_frame(capture, "fading")
		guide._fade.custom_step(0.6)
		assert(not guide.visible and is_zero_approx(guide.modulate.a))
		await capture_frame(capture, "hidden")
	assert(crosshair.visible)
	scene.queue_free()
	await process_frame
	print("CONTROLS GUIDE PASS: settings, timing, fade, visibility and independent crosshair")
	quit()

func capture_frame(enabled: bool, stage: String) -> void:
	if not enabled:
		return
	await process_frame
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute("res://captures/controls-guide")
	root.get_texture().get_image().save_png("res://captures/controls-guide/%s.png" % stage)
