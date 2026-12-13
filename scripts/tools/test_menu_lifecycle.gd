extends SceneTree
## Actual menu start/save/load isolation and the physical playable-spawn gate.
class SyntheticVRApplication extends "res://scripts/ui/application.gd":
	var allow_vr := true
	var detected := false
	func headset_ready() -> bool: return detected
	func initialize_vr() -> bool: return allow_vr
	func attach_vr_menu(_source_test := false) -> void: super.attach_vr_menu(true)
	func activate_vr_player(player: Node) -> void:
		var rig = preload("res://scripts/tools/test_museum_draft.gd").SourceRig.new()
		rig.player = player
		player.add_child(rig)
		rig.configure_player()
		player.vr = rig
		rig.camera.position.y = 1.65

const Store=preload("res://scripts/saves/save_store.gd")
var started_at := Time.get_ticks_msec()
func _init() -> void: call_deferred("run")
func _process(_delta: float) -> bool:
	if Time.get_ticks_msec() - started_at > 180000:
		push_error("Menu lifecycle did not complete within 180 seconds")
		quit(1)
	return false

func run() -> void:
	var app = SyntheticVRApplication.new() if OS.get_environment("VR_MENU_ONLY") == "1" else load("res://scenes/ui/application.tscn").instantiate()
	app.name = "Application"
	app.preferences_path="res://captures/menu-system/lifecycle-preferences-"+Store.identifier()+".json"
	root.add_child(app)
	app.saves.root="res://captures/menu-system/lifecycle/"+Store.identifier()
	app.preferences={}
	if OS.get_environment("VR_MENU_ONLY") == "1":
		await check_vr_menu(app)
		return
	var settings:=SettingsSchema.defaults()
	settings.render.quality="low"
	var slots: Array=[]
	var music_playbacks: Array[WeakRef] = []
	var a_identity: String=""
	var a_pose: Array=[]
	for seed_value in [1930,1947,1930]:
		var data: Dictionary
		if seed_value==1930 and not slots.is_empty():
			data=slots[0].duplicate(true)
			data.pose.rotation=[0.0,0.4,0.0]
			data.pose.neck_rotation=[0.0,-0.3,0.0]
			data.pose.camera_rotation=[0.2,0.0,0.0]
			data.pose.crouching=true
			data.pose.flashlight_on=true
			data.pose.museum_origin_wing=99996
			data.pose.position[2]+=168.0
			data.settings.display.erase("resolution")
			data.settings.audio.erase("music")
			# Serialize a prior museum visit with its original generation and door IDs.
			data.settings.schema_version = 1
			data.settings.verticality = {"max_tier": 1}
			data.settings.ceilings = {}
			data.settings.props = {}
			data.settings.decals = {"enabled": false, "density_multiplier": 1.0, "wetness_threshold": 0.5}
			data.settings.layout.expansion = {"coverage_region_size_cells": 5, "region_size_cells": 4, "hotel": {"door_count": 2}}
			data.generation_id = GameSettings.stored_identity(data.settings, seed_value)
			assert(data.generation_id.length() == 64 and data.generation_id != a_identity)
			data.journal.records[data.generation_id + ":door:service-test"] = {
				"changed": 0.0, "state": {"kind": "door", "world": data.generation_id, "open": true}}
			assert(Store.validate(data).is_empty())
			var damaged := data.duplicate(true)
			damaged.settings.erase("verticality")
			damaged.generation_id = ""
			assert(not Store.validate(damaged).is_empty())
		else:
			settings.world.seed=seed_value
			data={"version":1,"settings_version":1,"interaction_version":1,"generator":GameSettings.GENERATOR_VERSION,"slot":Store.identifier(),"name":"Fixture "+str(seed_value),"settings":settings.duplicate(true),"seed":seed_value,"original_seed":seed_value,"transitions":0,"created":"2026-10-25","journal":{"clock":0.0,"records":{},"trimmed":false}}
		if slots.is_empty():
			app.preferences={"display":{"resolution":"1280x720"},"audio":{"music":{"gain_db":-31.0,"muted":true}}}
			app.new_setup=settings.duplicate(true); app.run_name="Direct start fixture"
			await app.start_run(data, true)
		else: await app.start_run(data,false)
		if seed_value==1930 and not slots.is_empty():
			assert(GameSettings.run_snapshot().display.resolution == "native", "Legacy runs retain Native under device preferences")
			assert(is_equal_approx(GameSettings.run_snapshot().audio.music.gain_db, -13.9794), "Older saved visits receive the quiet music default")
			assert(app.memory.get_state("door", "service-test").open)
			assert(data.journal.records.has(data.generation_id + ":door:service-test"), "The original save stays intact")
			var restored:Dictionary=app.bookmark()
			for key in ["rotation","neck_rotation","camera_rotation"]:
				assert(app.memory.vec(restored[key]).is_equal_approx(app.memory.vec(data.pose[key])),key)
			assert(restored.crouching and restored.flashlight_on)
			assert(app.world.get_node("ChunkManager").origin_wing==100000,"Saved museum origin restored before geometry/spawn")
			var player=app.world.get_node("Player")
			assert(is_equal_approx(player.collision_shape.shape.height,1.0))
			assert(is_equal_approx(player.collision_shape.position.y,0.5))
		if slots.is_empty():
			assert(GameSettings.value("display.resolution")=="1280x720","New exploration keeps device display preference")
			assert(is_equal_approx(GameSettings.value("audio.music.gain_db"), -31.0) and AudioServer.is_bus_mute(AudioServer.get_bus_index(&"Settings_music")), "A fresh visit keeps the chosen soundtrack level and mute")
		assert(is_instance_valid(app.world),"Playable spawn must succeed for representative seed")
		assert(app.screen=="playing" and not paused)
		app.pause_menu()
		assert(paused)
		var pause_actions: Array=[]
		for child in app.content.get_children():
			if child is Button: pause_actions.append(child.text)
		assert(pause_actions==["Resume","Settings","Credits & Licenses","Enter VR","Exit"])
		if slots.is_empty():
			var paused_world: Node = app.world
			find_button(app, "Credits & Licenses").pressed.emit()
			find_button(app, "Museum contributors").pressed.emit()
			app.menu_back()
			app.menu_back()
			assert(app.screen == "pause" and paused and app.world == paused_world)
			app.open_settings(app.pause_menu)
			await music_slider_output(app)
			await resolution_capture("display-720")
			var previous: Dictionary=app.settings_previous.duplicate(true)
			app.draft.display.window_mode="windowed"
			app.draft.display.resolution="1920x1080"
			app.apply_settings()
			assert(app.display_remaining==15.0)
			app._process(16.0)
			assert(app.display_remaining==0 and app.draft.display.window_mode==previous.display.window_mode)
			assert(app.draft.display.resolution=="1280x720" and root.content_scale_size==Vector2i(1280,720),"Timeout restores rendered resolution")
			var existing_world=app.world
			var resolution_identity:=GameSettings.active_generation_id()
			app.draft.display.resolution="1920x1080"
			app.finish_settings()
			assert(app.display_remaining==15.0)
			assert(Store.read_json(app.preferences_path).display.resolution=="1280x720","Unconfirmed resolution cannot persist")
			for child in app.content.get_children():
				if child is Button and child.text=="Keep": child.pressed.emit(); break
			assert(app.display_remaining==0 and app.world==existing_world,"Resolution changes do not reconstruct the run")
			assert(GameSettings.active_generation_id()==resolution_identity)
			assert(Store.read_json(app.preferences_path).display.resolution=="1920x1080")
			app.resume()
			await resolution_capture("playing-1080")
			app.pause_menu()
			app.open_settings(app.pause_menu)
			app.draft.render.scale=0.7
			var before_reload:=GameSettings.active_generation_id()
			app.apply_settings()
			for frame in 1000:
				await process_frame
				if not app.loading: break
			assert(app.screen=="playing" and not app.loading)
			assert(GameSettings.value("render.scale")==0.7 and GameSettings.active_generation_id()==before_reload)
			assert(FileAccess.file_exists(app.preferences_path))
			app.pause_menu()
		assert(app.save_current(),app.saves.error)
		assert(app.run.pose.museum_origin_wing==app.world.get_node("ChunkManager").origin_wing,"Save captures the integer museum origin")
		assert(app.Store.validate(app.run).is_empty())
		app.slot_menu({"name":app.run.name,"slot":app.run.slot,"data":app.run})
		var save_actions: Array=[]
		for child in app.content.get_children():
			if child is Button: save_actions.append(child.text)
		assert(save_actions==["Load & Play","Delete","Back"])
		assert(not app.first_button.disabled)
		app.pause_menu()
		print("SPAWN MEASURE seed=",seed_value," ",app.run.spawn_check)
		if slots.is_empty(): a_identity=GameSettings.active_generation_id(); a_pose=app.run.pose.position
		elif seed_value==1930:
			assert(a_identity==GameSettings.active_generation_id())
			assert(app.memory.vec(app.run.pose.position).distance_to(app.memory.vec(a_pose))<0.1,"Bookmark retains horizontal location with safe floor clearance")
		slots.append(app.run.duplicate(true))
		app._notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
		assert(app.screen=="exit" and paused)
		assert(app.first_button.text=="Return to Main Menu")
		var exit_actions: Array=[]
		for child in app.content.get_children():
			if child is Button: exit_actions.append(child.text)
		assert(exit_actions==["Return to Main Menu","Quit to Desktop","Back"])
		var before_save: Array=app.saves.revisions(app.run.slot)
		assert(app.save_current(),"Retained internal snapshot support")
		var saved_slot: String=app.run.slot
		var after_save: Array=app.saves.revisions(saved_slot)
		assert(after_save!=before_save,"Internal snapshot publishes a revision")
		app.world.get_node("Player").global_position.x+=0.25
		music_playbacks.append(weakref(app.world.get_node("Music").get_stream_playback()))
		app.first_button.pressed.emit()
		assert(app.screen=="main" and get_nodes_in_group("player").is_empty())
		assert(app.saves.revisions(saved_slot)==after_save,"Default exit must not publish any save or replace progress")
	var deleted: Dictionary={}
	for data in slots:
		if not deleted.has(data.slot): app.saves.delete(data.slot); deleted[data.slot]=true
	DirAccess.remove_absolute(app.saves.root)
	DirAccess.remove_absolute(app.preferences_path)
	app.free()
	await process_frame
	# The audio mixer releases voices on its own clock after the visit ends.
	var deadline := Time.get_ticks_msec() + 2000
	while music_playbacks.any(func(voice: WeakRef): return voice.get_ref() != null) and Time.get_ticks_msec() < deadline:
		await process_frame
	assert(music_playbacks.all(func(voice: WeakRef): return voice.get_ref() == null), "Leaving a visit releases its music playback")
	print("MENU LIFECYCLE PASS: source A→B→A physical route proof, save/load and prior museum door identity, pause ownership, teardown, display timeout, same-identity graphics reload")
	quit()

func resolution_capture(label: String) -> void:
	var destination := OS.get_environment("MUSEUM_RESOLUTION_CAPTURE_DIR")
	if DisplayServer.get_name()=="headless" or destination.is_empty(): return
	assert(destination.begins_with("res://captures/"))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(destination))
	for frame in 8: await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	assert(image.get_size()==root.content_scale_size)
	assert(image.save_png(destination.path_join(label+".png"))==OK)

func check_vr_menu(app: Node) -> void:
	app.preferences = {"render":{"quality":"high"}}
	app.try_auto_vr()
	assert(app.vr_menu == null and app.auto_vr_pending, "Missing headset leaves desktop ready for later detection")
	app.detected = true
	app.try_auto_vr()
	await process_frame
	await process_frame
	assert(app.vr_menu != null and app.screen == "main" and not app.auto_vr_pending)
	assert(GameSettings.value("render.quality") == "low", "Detected VR starts in Max Frames despite desktop preferences")
	app.exit_vr()
	app.try_auto_vr()
	await process_frame
	assert(app.vr_menu == null, "Exit VR prevents immediate automatic reentry")
	app.detected = false

	app.new_setup = SettingsSchema.defaults()
	app.new_setup.render.quality = "high"
	app.new_setup.render.fxaa = true
	app.run_name = "VR menu fixture"
	await app.start_new()
	app.set_meta("fixture_slot", app.run.slot)
	assert(app.screen == "playing", "Expected play after load: screen=%s status=%s" % [app.screen, app.status.text])
	var player = app.world.get_node("Player")
	player.set_physics_process(false)
	app.pause_menu()
	app.allow_vr = false
	await app.enter_vr()
	assert(app.vr_menu == null and player.vr == null and app.status.text.contains("unavailable"))
	app.allow_vr = true
	await app.enter_vr()
	player = app.world.get_node("Player")
	player.set_physics_process(false)
	var rig = player.vr
	assert(GameSettings.value("render.quality") == "low" and not GameSettings.value("lighting.shadows_enabled"), "VR defaults to the full Max Frames profile")
	assert(not app.world.get_node("Sun").shadow_enabled and not app.world.get_node("WorldEnvironment").environment.ssao_enabled,"Museum lighting honors the VR Max Frames profile")
	assert(app.world.get_node("Sun").light_energy < .5, "Sunlight through solid walls stays subdued without shadow maps")
	for wing in app.world.get_node("ChunkManager")._active_chunks.values():
		var floors: Array = wing.get_meta("daylight_floors")
		assert(floors.size() == (5 if wing.get_meta("plan").annex == 0 else 4))
		for floor_material: ShaderMaterial in floors:
			assert(floor_material.get_shader_parameter("shadowless"), "Each public room uses its lantern projection in Max Frames")
	for light in get_nodes_in_group("museum_accent_lights"):
		assert(not light.shadow_enabled,"Gallery spotlights honor the VR Max Frames profile")
	assert(rig != null and app.vr_menu != null and app.screen == "pause")
	app.resume()
	var menu = app.vr_menu
	rig.lean_blocked = true
	rig.fade.show()
	menu.tick_input(true, false, 0, 0, 0)
	menu.tick_input(true, true, 0, 0, 0)
	assert(app.screen == "pause" and paused and menu.opened and menu.origin.current and not rig.current)
	assert(not rig.fade.visible, "Gameplay wall fade cannot cover the menu")
	var anchored: Transform3D = menu.panel.global_transform
	menu.head.position.x += 0.1
	assert(menu.panel.global_transform == anchored, "Hover window stays where opened")
	assert(menu.ui.gui_embed_subwindows and app.surface.get_viewport() == menu.ui)
	for i in 4: await process_frame
	await vr_menu_capture(menu, "pause")
	await vr_click(menu, find_button(app, "Credits & Licenses"))
	await vr_click(menu, find_button(app, "Godot XR Tools"))
	var reader: RichTextLabel = app.first_button
	await vr_point(menu, reader.get_global_rect().get_center())
	menu.tick_input(true, false, 0, -1, 0.15)
	for frame in 4: await process_frame
	assert(reader.get_v_scroll_bar().value > 0, "Thumbstick scrolls the notice under the VR pointer")
	await vr_click(menu, find_button(app, "Back"))
	await vr_click(menu, find_button(app, "Back"))
	assert(app.screen == "pause" and paused and menu.opened)
	await vr_click(menu, find_button(app, "Settings"))
	assert(app.screen == "settings")
	for node in app.surface.find_children("*", "Button", true, false):
		assert(node.text not in ["Presets", "Advanced settings", "Display", "World Setup", "Controls & Comfort"])
	assert(find_button(app, "Max Frames") != null and find_button(app, "Balanced") != null)
	await vr_menu_capture(menu, "settings")
	var sliders = app.content.find_children("*", "HSlider", true, false)
	assert(not sliders.is_empty())
	var slider: HSlider = sliders[0]
	var before: float = slider.value
	await vr_point(menu, slider.get_global_rect().get_center())
	menu.tick_input(true, false, 1, 0, 0)
	await vr_point(menu, slider.get_global_rect().position + Vector2(slider.size.x * 0.8, slider.size.y * 0.5), true)
	menu.tick_input(true, false, 0, 0, 0)
	assert(slider.value != before, "Controller pointer drags native slider")
	assert(app.autosave_settings())
	assert(root.screen_space_aa == Viewport.SCREEN_SPACE_AA_DISABLED, "Menu autosave preserves stereo FXAA exclusion")
	# Back from settings follows normal apply logic, never silently discards edits.
	app.menu_back()
	for i in 4: await process_frame
	assert(app.screen == "pause")
	app.confirm("VR fixture", "Controller confirmation", func(): app.set_meta("vr_confirmed", true))
	for i in 4: await process_frame
	assert(app.modal.get_viewport() == app.modal and app.modal.get_parent() == menu.ui)
	await vr_menu_capture(menu, "confirmation")
	var accept: Button = app.modal.get_ok_button()
	var pixel := Vector2(app.modal.position) + accept.get_global_rect().get_center()
	await vr_point(menu, pixel)
	menu.tick_input(true, false, 1, 0, 0)
	menu.tick_input(true, false, 0, 0, 0)
	for i in 4: await process_frame
	assert(app.get_meta("vr_confirmed", false), "Embedded dialog receives the controller click")
	app.file_dialog(false, func(_path): assert(false, "Cancel must not select a file"))
	for i in 4: await process_frame
	app.menu_back()
	for i in 4: await process_frame
	assert(app.screen == "pause", "A dismisses an embedded file picker before resuming")
	for window in menu.ui.get_embedded_subwindows(): assert(not window.visible)
	# Tracking loss while pressing Resume cancels it, and held trigger cannot rearm.
	await vr_point(menu, find_button(app, "Resume").get_global_rect().get_center())
	menu.tick_input(true, false, 1, 0, 0)
	menu.tick_input(false, false, 1, 0, 0)
	menu.tick_input(true, false, 1, 0, 0)
	assert(app.screen == "pause" and not menu.armed)
	await vr_click(menu, find_button(app, "Resume"))
	assert(app.screen == "playing" and not paused and not menu.opened and not rig.input_armed and rig.current and not menu.origin.current)
	assert(rig.fade.visible, "Resume restores the active wall fade")
	rig.lean_blocked = false
	rig.fade.hide()
	# Quality selection uses the real reload path without changing the visit or pose.
	app.pause_menu()
	var identity: String = GameSettings.active_generation_id()
	var position: Vector3 = player.global_position
	app.open_settings(app.pause_menu)
	find_button(app, "Balanced").pressed.emit()
	assert(app.loading and menu.loading_indicator.visible and not menu.panel.visible)
	var spinner_angle: float = menu.loading_indicator.spinner.rotation.z
	await process_frame
	await process_frame
	assert(menu.loading_indicator.spinner.rotation.z != spinner_angle, "Loading indicator animates while the game is paused")
	await vr_menu_capture(menu, "preparing")
	var deadline := Time.get_ticks_msec() + 20000
	while app.loading and Time.get_ticks_msec() < deadline: await process_frame
	assert(not app.loading and app.screen == "playing")
	player = app.world.get_node("Player")
	rig = player.vr
	player.set_physics_process(false)
	assert(rig != null and GameSettings.active_generation_id() == identity and player.global_position.distance_to(position) < 0.1)
	assert(GameSettings.value("render.quality") == "medium")
	assert(not menu.loading_indicator.visible)
	player = app.world.get_node("Player")
	rig = player.vr
	# All termination signals converge on desktop recovery, including while paused.
	for event_name in ["session_stopping", "session_loss_pending", "instance_exiting"]:
		app.pause_menu()
		rig.interface = OpenXRInterface.new()
		rig.connect_session_events()
		rig.interface.emit_signal(event_name)
		await process_frame
		await process_frame
		assert(app.vr_menu == null and player.vr == null and app.screen == "pause" and paused)
		assert(app.canvas.get_parent() == app and player.camera == player.get_node("Neck/Camera3D") and player.camera.current)
		assert(player.flashlight.get_parent() == player.camera and player.get_node("UI").visible)
		await app.enter_vr()
		player = app.world.get_node("Player")
		player.set_physics_process(false)
		rig = player.vr
		assert(rig != null, "Desktop can reenter VR after an interrupted session")
	app.check_vr_tracking(false, 2.0)
	app.check_vr_tracking(true, 0.1)
	assert(app.vr_tracking_lost == 0)
	app.check_vr_tracking(false, 5.1)
	await process_frame
	await process_frame
	assert(app.vr_menu == null and app.screen == "pause", "Sustained head tracking loss recovers without a shutdown signal")
	await app.enter_vr()
	menu = app.vr_menu
	app.return_main()
	assert(not is_instance_valid(app.world) and menu.opened and app.screen == "main")
	await vr_menu_capture(menu, "title")
	app.new_game()
	assert(app.content.find_children("*", "LineEdit", true, false).is_empty(), "VR new game needs no keyboard or seed setup")
	assert(app.new_setup.render.quality == "medium", "New VR explorations keep the quality selected in Settings")
	app.main_menu()
	await vr_click(menu, find_button(app, "Exit VR"))
	assert(app.vr_menu == null and app.canvas.get_parent() == app and app.screen == "main")
	app.detected = true
	app.try_auto_vr()
	await process_frame
	assert(app.vr_menu == null, "Confirmed exit remains on desktop while headset is still detected")
	await app.enter_vr()
	var cancel_data: Dictionary = app.saves.revisions(app.get_meta("fixture_slot"))[0].data
	app.start_run(cancel_data)
	assert(app.loading and app.vr_menu.loading_indicator.visible)
	app.menu_back()
	var cancel_deadline := Time.get_ticks_msec() + 20000
	while app.loading and Time.get_ticks_msec() < cancel_deadline: await process_frame
	assert(not app.loading and not is_instance_valid(app.world) and not app.vr_menu.loading_indicator.visible and app.vr_menu.panel.visible, "Cancelled preparation restores a usable VR error menu")
	app.return_main()
	app.start_vr_launch()
	assert(app.loading and app.vr_menu.loading_indicator.visible and app.validator == null)
	app.menu_back() # Developer loading has no cancel action and must not dereference a validator.
	var launch_deadline := Time.get_ticks_msec() + 20000
	while app.loading and Time.get_ticks_msec() < launch_deadline: await process_frame
	assert(not app.loading and app.screen == "playing" and not app.vr_menu.loading_indicator.visible)
	app.return_main()
	app.saves.delete(app.get_meta("fixture_slot"))
	var fixture_root: String = app.saves.root
	var preferences_file: String = app.preferences_path
	app.free()
	DirAccess.remove_absolute(fixture_root)
	DirAccess.remove_absolute(preferences_file)
	var drain_until := Time.get_ticks_msec() + 250
	while Time.get_ticks_msec() < drain_until: await process_frame
	print("VR MENU PASS: ray buttons/slider/dialog, simplified settings/new game, quality reload, enter/exit VR, signal and tracking-loss desktop recovery, anchored window and held/focus gates")
	quit()

func music_slider_output(app: Node) -> void:
	var original: Dictionary = app.draft.duplicate(true)
	var original_page: String = app.settings_category
	app.settings_category = "Audio"
	app.settings_page()
	var slider: HSlider
	for row in app.content.get_children():
		if row.get_meta("setting_path","") == "audio.music.gain_db":
			slider = row.find_children("*","HSlider",true,false)[0]
	assert(slider != null and paused)
	var player: AudioStreamPlayer = app.world.get_node("Music")
	var actual_track := player.stream
	var playhead := player.get_playback_position()
	# A constant-amplitude reference on the playing museum node avoids comparing
	# differently orchestrated passages of a real track at different volumes.
	var tone := AudioStreamWAV.new()
	tone.format = AudioStreamWAV.FORMAT_16_BITS
	tone.mix_rate = 22050
	var pcm := PackedByteArray()
	pcm.resize(44100)
	for i in 22050: pcm.encode_s16(i*2,roundi(8000*sin(TAU*441*i/22050.0)))
	tone.data = pcm
	tone.loop_mode = AudioStreamWAV.LOOP_FORWARD
	tone.loop_end = 22050
	player.stream = tone
	player.play()
	var capture := AudioEffectCapture.new()
	capture.buffer_length = .5
	var master := AudioServer.get_bus_index(&"Master")
	var effect := AudioServer.get_bus_effect_count(master)
	AudioServer.add_bus_effect(master,capture)
	var rms := []
	for value in [80,20,0]:
		slider.value = value
		var music_bus := AudioServer.get_bus_index(player.bus)
		assert(music_bus != master and AudioServer.is_bus_mute(music_bus) == (value == 0))
		await create_timer(.11).timeout
		capture.clear_buffer()
		await create_timer(.14).timeout
		var samples := capture.get_buffer(capture.get_frames_available())
		assert(samples.size()>200,"The audio driver mixed real PCM frames")
		var sum := 0.0
		for sample in samples: sum += sample.length_squared()*.5
		rms.append(sqrt(sum/samples.size()))
	assert(rms[0]>.03 and absf(rms[1]/rms[0]-.25)<.02 and rms[2]<.0001,"Music slider must change the real master output: "+str(rms))
	print("MUSIC SLIDER OUTPUT PASS: actual master RMS at 80%, 20%, mute = ",rms)
	AudioServer.remove_bus_effect(master,effect)
	player.stream = actual_track
	player.play(playhead)
	app.draft=original
	assert(app.autosave_settings())
	app.settings_category=original_page
	app.settings_page()

func find_button(app: Node, label: String) -> Button:
	for node in app.surface.find_children("*", "Button", true, false):
		if node.text == label: return node
	assert(false, "Missing menu action: " + label)
	return null

func vr_point(menu: Node3D, pixel: Vector2, held := false) -> void:
	var point: Vector3 = menu.panel.to_global(Vector3((pixel.x / menu.PIXELS.x - 0.5) * menu.SIZE.x, (0.5 - pixel.y / menu.PIXELS.y) * menu.SIZE.y, 0))
	menu.pointer.global_position = menu.head.global_position + Vector3(0.15, -0.15, 0)
	menu.pointer.look_at(point)
	menu.tick_input(true, false, 1 if held else 0, 0, 0)
	for i in 2: await process_frame

func vr_click(menu: Node3D, control: Control) -> void:
	for i in 4: await process_frame
	await vr_point(menu, control.get_global_rect().get_center())
	menu.tick_input(true, false, 1, 0, 0)
	menu.tick_input(true, false, 0, 0, 0)
	for i in 4: await process_frame

func vr_menu_capture(menu: Node3D, label: String) -> void:
	if OS.get_environment("VR_MENU_CAPTURE") != "1": return
	assert(DisplayServer.get_name() != "headless")
	var directory := OS.get_environment("VR_CAPTURE_DIR")
	if directory.is_empty(): directory = "res://captures/vr-menu"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(directory.path_join("menu-" + label + ".png")) == OK)
	if menu.opened and not menu.loading_indicator.visible:
		assert(menu.ui.get_texture().get_image().save_png(directory.path_join("ui-" + label + ".png")) == OK)
