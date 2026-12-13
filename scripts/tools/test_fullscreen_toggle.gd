extends SceneTree
## Keyboard events stay inside this Godot process; no desktop input injection.
const Router = preload("res://scripts/player/input_router.gd")
class ShortcutProbe extends Router:
	var toggles := 0
	func toggle_fullscreen() -> void: toggles += 1

func _init() -> void:
	call_deferred("run")

func key_event(code: Key = KEY_F11) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	return event

func run() -> void:
	var probe := ShortcutProbe.new()
	root.add_child(probe)
	probe.set_process(false)
	probe.set_process_input(false)
	probe.focused = true
	probe.active_device = 7
	probe._input(key_event())
	assert(probe.toggles == 1, "F11 remains available with a controller selected")
	for variant in ["echo", "ctrl_pressed", "alt_pressed", "meta_pressed", "shift_pressed"]:
		var event := key_event()
		event.set(variant, true)
		probe._input(event)
	var released := key_event()
	released.pressed = false
	probe._input(released)
	probe._input(key_event(KEY_F))
	probe.focused = false
	probe._input(key_event())
	assert(probe.toggles == 1, "Repeats, releases, modifiers, F and unfocused input must not toggle")
	probe.focused = true
	paused = true
	probe._input(key_event())
	assert(probe.toggles == 2, "F11 remains available during paused replay")
	paused = false
	probe.free()
	print("FULLSCREEN SHORTCUT PASS: controller priority, pause, echo/release/modifiers/focus and F isolation")
	if DisplayServer.get_name() == "headless":
		root.get_node("GameInput").toggle_fullscreen()
		quit()
		return
	await graphical()
	quit()

func dispatch_f11() -> void:
	root.get_node("GameInput").focused = true
	Input.parse_input_event(key_event())
	Input.flush_buffered_events()
	var release := key_event()
	release.pressed = false
	Input.parse_input_event(release)
	Input.flush_buffered_events()

func wait_mode(expected: Window.Mode) -> void:
	for tick in range(100):
		await create_timer(0.05).timeout
		if root.mode == expected:
			# Allow the native fullscreen transition and viewport resize to settle.
			await create_timer(0.8).timeout
			assert(root.mode == expected)
			return
	assert(false, "Native window mode transition timed out")

func capture(name: String) -> void:
	await RenderingServer.frame_post_draw
	var directory := "res://captures/fullscreen"
	assert(DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory)) == OK)
	assert(root.get_texture().get_image().save_png(directory.path_join(name + ".png")) == OK)

func graphical() -> void:
	var original_settings := GameSettings.snapshot()
	var world = load("res://scenes/museum/museum.tscn").instantiate()
	root.add_child(world)
	var player = world.get_node("Player")
	player.set_physics_process(false)
	await world.get_node("ChunkManager").finish_preparation()
	world.get_node("ChunkManager").set_process(false)
	await create_timer(0.8).timeout
	if root.mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]:
		dispatch_f11()
		await wait_mode(Window.MODE_WINDOWED)
	# Use a regular window so native tiling and maximum-size margins cannot alter the fixture.
	var desktop := DisplayServer.screen_get_usable_rect(root.current_screen)
	root.size = Vector2i(960, 600).min(desktop.size * 2 / 3)
	root.position = desktop.position + (desktop.size - root.size) / 2
	await create_timer(0.5).timeout
	var original_size := root.size
	var original_position := root.position
	var flashlight_before: bool = player.flashlight.visible
	dispatch_f11()
	await wait_mode(Window.MODE_FULLSCREEN)
	assert(player.flashlight.visible == flashlight_before)
	await capture("fullscreen")
	paused = true
	dispatch_f11()
	await wait_mode(Window.MODE_WINDOWED)
	paused = false
	assert(root.size == original_size, "Fullscreen round trip changed dimensions from %s to %s" % [original_size, root.size])
	assert(root.position == original_position, "Fullscreen round trip changed position from %s to %s" % [original_position, root.position])
	await capture("windowed")
	# Leaving a launch-configured exclusive fullscreen mode uses the same windowed target.
	root.mode = Window.MODE_EXCLUSIVE_FULLSCREEN
	await wait_mode(Window.MODE_EXCLUSIVE_FULLSCREEN)
	dispatch_f11()
	await wait_mode(Window.MODE_WINDOWED)
	assert(GameSettings.snapshot() == original_settings, "Runtime toggle must not mutate launch settings")
	# F is still the keyboard flashlight binding, independent of the display shortcut.
	var input_router := root.get_node("GameInput")
	input_router.active_device = -1
	input_router.focused = true
	Input.parse_input_event(key_event(KEY_F))
	Input.flush_buffered_events()
	assert(player.flashlight.visible != flashlight_before)
	print("FULLSCREEN NATIVE PASS: F11 pipeline, fullscreen/windowed, paused exit, size/position restore, exclusive exit, immutable settings, F flashlight")
	world.queue_free()
	await process_frame
	# The flashlight click may still be queued on the audio mixer.
	await create_timer(0.2, true, false, true).timeout
