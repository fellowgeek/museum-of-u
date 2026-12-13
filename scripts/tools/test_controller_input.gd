extends SceneTree
## In-engine device simulation; never sends desktop keyboard/mouse events.
const Router = preload("res://scripts/player/input_router.gd")
class FakeRouter extends Router:
	var devices: Array[int] = []
	var axes := {}
	var buttons := {}
	func connected_devices() -> Array[int]: return devices.duplicate()
	func device_name(_device: int) -> String: return "Test DualShock"
	func axis_value(axis: JoyAxis) -> float: return axes.get(axis, 0.0)
	func button_down(button: JoyButton) -> bool: return buttons.get(button, false)

class CaptureProbe extends "res://scripts/diagnostics/developer_capture.gd":
	var requests: Array[bool] = []
	func capture(report: bool) -> void: requests.append(report)

var game_input: Node
var actions: Array[StringName] = []

func _init() -> void:
	call_deferred("run")

func joy(button: JoyButton, device: int = 7, pressed: bool = true) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.device = device
	event.button_index = button
	event.pressed = pressed
	return event

func run() -> void:
	game_input = root.get_node("GameInput")
	print("PHYSICAL_CONTROLLERS ", Input.get_connected_joypads())
	for device in Input.get_connected_joypads():
		print("PHYSICAL_CONTROLLER name=", Input.get_joy_name(device), " mapped=", Input.is_joy_known(device))
	var router := FakeRouter.new()
	root.add_child(router)
	router.set_process(false)
	router.controller_action.connect(func(action: StringName): actions.append(action))
	assert(not router.using_controller())
	Input.action_press("move_forward")
	assert(router.movement() == Vector2(0, -1))
	# Startup with held input must wait for neutral, and suppress desktop movement.
	router.devices = [7]
	router.axes[JOY_AXIS_LEFT_Y] = -1.0
	router.buttons[JOY_BUTTON_A] = true
	router.refresh_devices()
	router._process(0.0)
	assert(router.active_device == 7 and not router.armed and router.movement() == Vector2.ZERO)
	router._input(joy(JOY_BUTTON_A))
	assert(actions.is_empty())
	router.axes.clear()
	router.buttons.clear()
	router._process(0.0)
	assert(router.armed and router.movement() == Vector2.ZERO)
	assert(router.deadzone(Vector2(0.1, -0.1)) == Vector2.ZERO)
	router.axes[JOY_AXIS_LEFT_X] = 0.6
	assert(router.movement().is_equal_approx(Vector2(0.5, 0)))
	router.axes[JOY_AXIS_LEFT_Y] = 1.0
	assert(is_equal_approx(router.movement().length(), 1.0))
	router.axes[JOY_AXIS_RIGHT_X] = 1.0
	assert(router.look() == Vector2.RIGHT)
	router.buttons[JOY_BUTTON_B] = true
	router.buttons[JOY_BUTTON_LEFT_STICK] = true
	assert(router.held("crouch") and router.held("sprint"))
	router._input(joy(JOY_BUTTON_X, 8))
	router._input(joy(JOY_BUTTON_X, 7, false))
	assert(actions.is_empty())
	for button in [JOY_BUTTON_A, JOY_BUTTON_X, JOY_BUTTON_START, JOY_BUTTON_BACK, JOY_BUTTON_Y, JOY_BUTTON_TOUCHPAD]:
		router._input(joy(button))
	assert(actions == [&"jump", &"flashlight", &"cursor", &"screenshot", &"interact", &"debug"])
	router.axes[JOY_AXIS_TRIGGER_LEFT] = 1.0
	router._process(0.0)
	assert(actions.size() == 6)
	router.axes[JOY_AXIS_TRIGGER_RIGHT] = 1.0
	for i in 10: router._process(0.0)
	assert(actions.size() == 7 and actions.back() == &"bug_report")
	router.axes[JOY_AXIS_TRIGGER_LEFT] = 0.0
	router._process(0.0)
	router.axes[JOY_AXIS_TRIGGER_LEFT] = 1.0
	router._process(0.0)
	assert(actions.size() == 7)
	router.axes[JOY_AXIS_TRIGGER_LEFT] = 0.0
	router.axes[JOY_AXIS_TRIGGER_RIGHT] = 0.0
	router._process(0.0)
	router.axes[JOY_AXIS_TRIGGER_LEFT] = 1.0
	router.axes[JOY_AXIS_TRIGGER_RIGHT] = 1.0
	router._process(0.0)
	assert(actions.size() == 8)
	# Second pad cannot steal control; loss picks the remaining pad, also neutral-gated.
	router.devices = [7, 8]
	router.refresh_devices()
	assert(router.active_device == 7)
	router.devices = [8]
	router._on_connection_changed(7, false)
	assert(router.active_device == 8 and not router.armed)
	router.devices.clear()
	router._on_connection_changed(8, false)
	assert(not router.using_controller() and router.look() == Vector2.ZERO)
	assert(router.movement() == Vector2(0, -1) and not router.held("crouch"))
	Input.action_release("move_forward")
	router.devices = [7]
	router.axes.clear()
	router.buttons.clear()
	router.refresh_devices()
	router._process(0.0)
	assert(router.armed)
	router._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	router._input(joy(JOY_BUTTON_X))
	assert(not router.armed and router.movement() == Vector2.ZERO and actions.size() == 8)
	router.axes[JOY_AXIS_LEFT_X] = 1.0
	router._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	router._process(0.0)
	assert(not router.armed)
	router.axes.clear()
	router._process(0.0)
	assert(router.armed)
	router.free()
	print("ROUTER PASS: startup, analog/deadzone, priority, button isolation, failover, reconnect, focus")
	var probe := CaptureProbe.new()
	probe._on_controller_action(&"screenshot")
	probe._on_controller_action(&"bug_report")
	assert(probe.requests == [false,true])
	probe.free()
	await integration()
	quit()

func integration() -> void:
	var capture := "--controller-capture" in OS.get_cmdline_user_args()
	var scene = load("res://scenes/museum/museum.tscn" if capture else "res://scenes/player/player.tscn").instantiate()
	root.add_child(scene)
	var player = scene.get_node("Player") if capture else scene
	player.set_physics_process(false)
	game_input.set_process(false)
	var guide = player.get_node("UI/HintLabel")
	game_input.active_device = 7
	game_input.focused = true
	game_input.armed = true
	player.velocity = Vector3(2, 1, -2)
	game_input.device_changed.emit()
	assert(player.velocity == Vector3(0, 1, 0))
	assert("Cross / A" in guide.text and guide.modulate.a == 1.0)
	var initial_flashlight: bool = player.flashlight.visible
	game_input._input(joy(JOY_BUTTON_X))
	assert(player.flashlight.visible != initial_flashlight)
	var mouse := InputEventMouseMotion.new()
	mouse.relative = Vector2(80, 80)
	var rotation_before: Vector3 = player.neck.rotation
	player._input(mouse)
	assert(player.neck.rotation == rotation_before)
	game_input._input(joy(JOY_BUTTON_A))
	assert(player._controller_jump)
	var locked: bool = player._cursor_locked
	game_input._input(joy(JOY_BUTTON_START))
	assert(player._cursor_locked != locked)
	game_input._input(joy(JOY_BUTTON_START))
	# Feed only in-engine events to exercise real Godot axis/button state and the player.
	var axis := InputEventJoypadMotion.new()
	axis.device = 7
	axis.axis = JOY_AXIS_LEFT_Y
	axis.axis_value = -0.6
	Input.parse_input_event(axis.duplicate())
	Input.flush_buffered_events()
	assert(game_input.movement().is_equal_approx(Vector2(0, -0.5)))
	player.velocity = Vector3.ZERO
	player._physics_process(1.0 / 60.0)
	assert(player.velocity.z < 0 and absf(player.velocity.z) < player.walk_speed)
	axis.axis = JOY_AXIS_RIGHT_X
	axis.axis_value = 1.0
	Input.parse_input_event(axis.duplicate())
	Input.flush_buffered_events()
	var yaw_before: float = player.neck.rotation.y
	player._physics_process(1.0 / 60.0)
	assert(is_equal_approx(player.neck.rotation.y - yaw_before, -game_input.LOOK_RADIANS_PER_SECOND / 60.0))
	Input.parse_input_event(joy(JOY_BUTTON_B))
	Input.flush_buffered_events()
	player._physics_process(1.0 / 60.0)
	assert(player._is_crouching)
	Input.parse_input_event(joy(JOY_BUTTON_B, 7, false))
	Input.flush_buffered_events()
	for stick_axis in [JOY_AXIS_LEFT_Y, JOY_AXIS_RIGHT_X]:
		axis.axis = stick_axis
		axis.axis_value = 0.0
		Input.parse_input_event(axis.duplicate())
	Input.flush_buffered_events()
	# Stick look is time-scaled, clamped and uses configured invert-Y.
	player._apply_look(Vector2(0.2, 100))
	assert(is_equal_approx(player.camera.rotation.x, -deg_to_rad(85.0)))
	player.invert_y = true
	player._apply_look(Vector2(0, 100))
	assert(is_equal_approx(player.camera.rotation.x, deg_to_rad(85.0)))
	player.invert_y = false
	player.camera.rotation.x = 0
	if not capture:
		var floor_body := StaticBody3D.new()
		var floor_collision := CollisionShape3D.new()
		var floor_shape := BoxShape3D.new()
		floor_shape.size = Vector3(100, 1, 100)
		floor_collision.shape = floor_shape
		floor_body.add_child(floor_collision)
		floor_body.position.y = -0.5
		root.add_child(floor_body)
		player.position = Vector3(0, 0.1, 0)
	player.velocity = Vector3.ZERO
	player.set_physics_process(true)
	for tick in range(30): await physics_frame
	assert(player.is_on_floor() and not player._is_crouching)
	game_input.focused = true
	game_input.armed = true
	game_input._input(joy(JOY_BUTTON_A))
	for tick in range(2): await physics_frame
	assert(player.velocity.y > 0, "Controller jump must launch the grounded player")
	for tick in range(70): await physics_frame
	assert(player.is_on_floor())
	if not capture:
		# Fixed-duration keyboard travel guards desktop speed during XR revisions.
		game_input.active_device = -1
		game_input.armed = true
		player.neck.rotation = Vector3.ZERO
		player.velocity = Vector3.ZERO
		Input.action_press("move_forward")
		var begin: Vector3 = player.position
		for tick in 120: await physics_frame
		Input.action_release("move_forward")
		var distance: float = begin.z - player.position.z
		assert(absf(player.walk_speed - 2.0) < 0.001)
		assert(distance > 3.7 and distance < 4.1, "Desktop walking is 2 m/s, including acceleration")
		print("DESKTOP SPEED PASS: two-second keyboard distance=", distance, " m; configured speed=", player.walk_speed)
		game_input.active_device = 7
		player.velocity = Vector3.ZERO
	assert(absf(player.sprint_speed - 4.0) < 0.001)
	var stamina_before: float = player.stamina
	Input.parse_input_event(joy(JOY_BUTTON_LEFT_SHOULDER))
	axis.axis = JOY_AXIS_LEFT_Y
	axis.axis_value = -1.0
	Input.parse_input_event(axis.duplicate())
	Input.flush_buffered_events()
	for tick in range(5): await physics_frame
	assert(is_equal_approx(player.stamina,stamina_before) and game_input.held("sprint"))
	if not capture:
		# Exceed the former four-second limit, including a restored empty stamina value.
		for keyboard in [false,true]:
			game_input.active_device = -1 if keyboard else 7
			player.position = Vector3(0,0.02,0)
			player.neck.rotation = Vector3.ZERO
			player.velocity = Vector3.ZERO
			player.stamina = 0.0
			if keyboard:
				Input.action_press("sprint")
				Input.action_press("move_forward")
			for tick in 600:
				await physics_frame
				if tick > 30:
					assert(absf(player.velocity.z+player.sprint_speed)<0.02,"Sprint speed must persist with empty stamina beyond the old timeout")
			assert(player.position.z < -39.0 and is_zero_approx(player.stamina))
			if keyboard:
				Input.action_press("crouch")
				for tick in 30: await physics_frame
				assert(player._is_crouching and absf(player.velocity.z+player.crouch_speed)<0.02,"Crouch still takes priority over sprint")
				Input.action_release("crouch")
				Input.action_release("sprint")
				Input.action_release("move_forward")
		game_input.active_device = 7
		print("UNLIMITED SPRINT PASS: ten seconds each keyboard/controller at 4 m/s, empty stamina, crouch priority")
	Input.parse_input_event(joy(JOY_BUTTON_LEFT_SHOULDER, 7, false))
	axis.axis_value = 0.0
	Input.parse_input_event(axis.duplicate())
	Input.flush_buffered_events()
	player.set_physics_process(false)
	if capture:
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://captures/controller/controller-guide.png")
	# Switching still works while replay is paused; controller can resume it.
	if capture:
		var diagnostics = scene.get_node("DeveloperCapture")
		diagnostics.replay_paused = true
		paused = true
		game_input._input(joy(JOY_BUTTON_START))
		assert(not paused and not diagnostics.replay_paused)
	paused = true
	var flash_before_pause: bool = player.flashlight.visible
	game_input._input(joy(JOY_BUTTON_X))
	assert(player.flashlight.visible == flash_before_pause)
	game_input.active_device = -1
	game_input.device_changed.emit()
	assert(not player._controller_jump and "WASD" in guide.text)
	paused = false
	player._input(mouse)
	assert(player.neck.rotation != rotation_before)
	if capture:
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://captures/controller/keyboard-guide.png")
	scene.queue_free()
	await process_frame
	# Allow the audio mixer to release the last footstep after player teardown.
	await create_timer(0.2, true, false, true).timeout
	print("PLAYER PASS: device transition velocity/jump cleanup, hints, flashlight, mouse priority, cursor, look, pause")
