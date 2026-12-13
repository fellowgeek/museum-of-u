extends SceneTree
## Desktop sizing must account for Retina scale and keep window chrome on screen.
func _init() -> void: call_deferred("run")

func run() -> void:
	var desired := Vector2i(1920, 1080)
	assert(GameSettings.fitted_window_size(desired, 1.0, Vector2i(2560, 1400), Vector2i(0, 32)) == desired)
	assert(GameSettings.fitted_window_size(desired, 2.0, Vector2i(6720, 3720), Vector2i(0, 64)) == Vector2i(3840, 2160))
	assert(GameSettings.fitted_window_size(desired, 2.0, Vector2i(3456, 2170), Vector2i(0, 64)) == Vector2i(3456, 2106))
	assert(GameSettings.fitted_window_size(desired, 1.0, Vector2i(1366, 728), Vector2i(0, 32)) == Vector2i(1366, 696))
	var launch := GameSettings.launch_snapshot()
	var identity := GameSettings.active_generation_id()
	var settings := SettingsSchema.defaults()
	if launch.display.resolution != "native":
		var launch_size := Vector2i(int(launch.display.resolution.get_slice("x", 0)), int(launch.display.resolution.get_slice("x", 1)))
		assert(root.content_scale_size == launch_size, "Launch applies its resolved resolution")
		if DisplayServer.get_name() != "headless":
			await process_frame
			await RenderingServer.frame_post_draw
			assert(root.get_texture().get_image().get_size() == launch_size)
			print("LAUNCH RESOLUTION PIXELS ", OS.get_name(), " ", launch_size)
	# A screen-filling fitted window is reported as maximized by macOS. Use a
	# smaller request here to distinguish ordinary windowed and fullscreen modes.
	settings.display.width=1280
	settings.display.height=720
	for mode in ["windowed","fullscreen","exclusive_fullscreen"]:
		settings.display.window_mode = mode
		for resolution in ["1280x720","1920x1080","native"]:
			settings.display.resolution = resolution
			GameSettings.presentation(settings)
			GameSettings.apply_viewport(root)
			if DisplayServer.get_name()!="headless":
				var expected_mode: int = {"windowed":Window.MODE_WINDOWED,"fullscreen":Window.MODE_FULLSCREEN,"exclusive_fullscreen":Window.MODE_EXCLUSIVE_FULLSCREEN}[mode]
				var deadline := Time.get_ticks_msec()+5000
				while root.mode!=expected_mode and Time.get_ticks_msec()<deadline:
					await create_timer(0.1).timeout
				for frame in 8: await process_frame
				await RenderingServer.frame_post_draw
				if root.mode!=expected_mode:
					push_error("Window mode did not settle: requested %s, actual %s" % [mode,root.mode])
					quit(1)
					return
			assert(root.content_scale_mode == (Window.CONTENT_SCALE_MODE_CANVAS_ITEMS if resolution=="native" else Window.CONTENT_SCALE_MODE_VIEWPORT))
			if resolution!="native":
				var expected := Vector2i(int(resolution.get_slice("x",0)),int(resolution.get_slice("x",1)))
				assert(root.content_scale_size==expected and root.content_scale_aspect==Window.CONTENT_SCALE_ASPECT_KEEP)
				if DisplayServer.get_name()!="headless":
					var pixels := root.get_texture().get_image().get_size()
					assert(pixels==expected,"Rendered pixels must match the selected preset in every window mode")
					print("RESOLUTION PIXELS ",mode," ",resolution," window=",root.size," backing=",pixels)
			elif DisplayServer.get_name()!="headless":
				var pixels := root.get_texture().get_image().get_size()
				print("RESOLUTION PIXELS ",mode," native window=",root.size," backing=",pixels)
				assert(pixels==root.size,"Native restores the actual window backing resolution")
	settings.display.resolution="1280x720"
	GameSettings.presentation(settings)
	GameSettings.apply_render_quality(root,true)
	assert(root.content_scale_mode==Window.CONTENT_SCALE_MODE_CANVAS_ITEMS,"Desktop fixed resolution must not constrain XR")
	assert(is_equal_approx(root.scaling_3d_scale,settings.render.scale))
	GameSettings.apply_render_quality(root,false)
	assert(root.content_scale_size==Vector2i(1280,720),"Desktop resolution is restored after XR")
	assert(GameSettings.launch_snapshot()==launch and GameSettings.active_generation_id()==identity)
	GameSettings.presentation({})
	GameSettings.apply_viewport(root)
	print("WINDOW SIZING PASS: Retina fitting, preset backing dimensions, window/fullscreen, native restoration, XR exclusion and immutable identity")
	quit()
