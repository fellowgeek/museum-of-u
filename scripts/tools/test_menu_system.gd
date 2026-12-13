extends SceneTree
## Visit isolation, bounded journal, revision recovery and visitor menus.
const Model=preload("res://scripts/settings/menu_settings.gd")
const Store=preload("res://scripts/saves/save_store.gd")
const Journal=preload("res://scripts/saves/interaction_journal.gd")
func _init() -> void: call_deferred("run")
func run() -> void:
	var launch:=GameSettings.launch_snapshot()
	var a:=launch.duplicate(true)
	a.world.seed=14
	var b:=launch.duplicate(true)
	b.world.seed=-77; b.layout.museum_annexes = true
	assert(GameSettings.begin_run(a).is_empty())
	var identity:=GameSettings.active_generation_id()
	assert(GameSettings.begin_run(b).is_empty())
	assert(GameSettings.active_generation_id()!=identity)
	assert(GameSettings.value("layout.museum_annexes"))
	assert(GameSettings.begin_run(a).is_empty())
	assert(GameSettings.active_generation_id()==identity)
	assert(GameSettings.launch_snapshot()==launch)
	var draft:=a.duplicate(true)
	Model.quality(draft,"low"); Model.quality(draft,"high")
	assert(draft.render.scale==SettingsSchema.RULES["render.scale"][0])
	assert(draft.environment.ssao.enabled)
	assert(draft.layout==a.layout)
	assert(Model.quality_label(draft)=="High")
	var legacy_low:=Model.overlay(draft,{"render":{"quality":"low"}},["Graphics"])
	assert(legacy_low.render.scale==0.65 and legacy_low.layout==draft.layout)
	var journal:=Journal.new()
	journal.change("door",{"open":true})
	journal.advance(600)
	journal.change("door",{"open":true})
	assert(journal.records.door.changed==0.0,"Snapshots/unchanged states do not renew age")
	var saved:=journal.snapshot()
	var restored:=Journal.new(); restored.restore(saved)
	restored.advance(1199.99); assert(restored.records.has("door"))
	restored.advance(0.01); assert(restored.records.is_empty())
	for n in 4100: journal.change(str(n),{"value":n})
	assert(journal.records.size()==4096 and journal.trimmed)
	var byte_limited:=Journal.new()
	for n in 20: byte_limited.change(str(n),{"large":"x".repeat(60000)})
	assert(byte_limited.records.size()<20 and byte_limited.trimmed)
	assert(JSON.stringify(byte_limited.records).to_utf8_buffer().size()<=Journal.MAX_BYTES)
	journal_batch_cases()
	print("JOURNAL MEASURE records=",byte_limited.records.size()," bytes=",JSON.stringify(byte_limited.records).to_utf8_buffer().size())
	var store:=Store.new()
	store.root="res://captures/menu-system/fixtures/"+Store.identifier()
	var data: Dictionary={"version":1,"settings_version":1,"interaction_version":1,"generator":GameSettings.GENERATOR_VERSION,"slot":Store.identifier(),"name":"Test run","settings":a,"seed":14,"original_seed":14,"transitions":0,"pose":{"position":[4.5,0.04,4.5],"rotation":[0,0,0],"neck_rotation":[0,0,0],"camera_rotation":[0,0,0],"crouching":false,"flashlight_on":false},"journal":{"clock":0.0,"records":{},"trimmed":false},"saved":"2026-10-25T12:00:00"}
	data["generation_id"]=GameSettings.identity_for(a,14)
	assert(Store.validate(data).is_empty())
	assert(store.save(data),store.error)
	for n in 5:
		data.saved="2026-10-25T12:00:0"+str(n)
		assert(store.save(data,"auto"),store.error)
	assert(store.revisions(data.slot).size()==2)
	for n in 3: assert(store.save(data,"manual"))
	assert(store.revisions(data.slot).size()==2,"One manual and one autosave per run")
	var legacy:=data.duplicate(true)
	legacy.settings.display.erase("resolution")
	assert(Store.validate(legacy).is_empty())
	assert(store.list_slots().size()==1)
	var folder:=store.root.path_join(data.slot)
	assert(DirAccess.make_dir_absolute(folder.path_join("writer.lock"))==OK)
	assert(not store.save(data),"Second writer must not overwrite this slot")
	DirAccess.remove_absolute(folder.path_join("writer.lock"))
	assert(Store.write_json(folder.path_join("revisions/99999999999999999999-manual-bad.json"),{"version":1}).is_empty())
	assert(store.list_slots()[0].recovery,"Damaged newest revision offers recovery")
	var bad:=data.duplicate(true); bad.settings.world.erase("seed")
	assert(not Store.validate(bad).is_empty(),"Missing world fields reject instead of defaulting")
	bad=data.duplicate(true); bad.pose.position=[NAN,0,0]
	assert(not Store.validate(bad).is_empty())
	bad=data.duplicate(true); bad.version=99
	assert(not Store.validate(bad).is_empty())
	print("SAVE MEASURE bytes=",JSON.stringify(data).to_utf8_buffer().size()," last_write_ms=",store.last_write_ms)
	var future:=data.duplicate(true); future.version=99
	assert(Store.write_json(folder.path_join("revisions/99999999999999999998-manual-future.json"),future).is_empty())
	assert(not store.save(data),"Future revisions must not be overwritten")
	assert(FileAccess.file_exists(folder.path_join("revisions/99999999999999999998-manual-future.json")))
	DirAccess.remove_absolute(folder.path_join("revisions/99999999999999999998-manual-future.json"))
	# Index publication may fail without invalidating the independently published save.
	DirAccess.remove_absolute(folder.path_join("index.json"))
	assert(DirAccess.make_dir_absolute(folder.path_join("index.json"))==OK)
	data.saved="2026-11-04T21:00:00"
	assert(store.save(data,"manual"))
	var recovered: Dictionary=store.list_slots()[0]
	assert(recovered.recovery and recovered.data.saved==data.saved)
	var retained:=store.revisions(data.slot)
	assert(retained.filter(func(entry):return entry.error.is_empty()).size()==2,"Retain one manual and one auto after index failure")
	assert(FileAccess.file_exists(folder.path_join("revisions/99999999999999999999-manual-bad.json")),"Pruning preserves corrupt evidence")
	bad=data.duplicate(true); bad.journal={}
	assert(not store.save(bad),"Reject invalid incoming snapshot")
	assert(store.revisions(data.slot)==retained,"Failed save preserves every published revision")
	assert(DirAccess.remove_absolute(folder.path_join("index.json"))==OK)
	assert(store.delete(data.slot))
	var capacity_slots: Array=[]
	for n in 10:
		data.slot=Store.identifier()
		assert(store.save(data),store.error)
		capacity_slots.append(data.slot)
	assert(not store.has_capacity())
	assert(store.save(data,"auto"),"Existing slots remain writable at capacity")
	var oldest: String = capacity_slots[0]
	var old_revisions := store.revisions(oldest)
	data.slot=Store.identifier()
	var requested: String = data.slot
	assert(DirAccess.make_dir_absolute(store.root.path_join(oldest).path_join("writer.lock")) == OK)
	assert(not store.save(data) and data.slot == requested, "Failed replacement preserves incoming identity")
	assert(store.revisions(oldest) == old_revisions, "Failed replacement preserves the oldest save")
	DirAccess.remove_absolute(store.root.path_join(oldest).path_join("writer.lock"))
	data.name = "Replacement exploration"
	assert(store.save(data, "auto"), store.error)
	assert(data.slot == oldest and store.list_slots().size() == 10, "Full storage reuses the oldest slot")
	assert(store.revisions(oldest).size() == 1 and store.revisions(oldest)[0].data.name == data.name, "Replacement retires the previous exploration only after publication")
	data.slot = Store.identifier()
	assert(store.save(data) and data.slot == capacity_slots[1], "Rotation advances to the next oldest slot")
	assert(DirAccess.make_dir_absolute(store.root.path_join("slots.lock"))==OK)
	assert(not store.save(data),"Global slot reservation excludes competing writers")
	DirAccess.remove_absolute(store.root.path_join("slots.lock"))
	for slot in capacity_slots: assert(store.delete(slot))
	DirAccess.remove_absolute(store.root)
	GameSettings.end_run()
	var application=load("res://scenes/ui/application.tscn").instantiate()
	application.saves.root="res://captures/menu-system/empty-title"
	application.preferences_path="res://captures/menu-system/empty-preferences.json"
	root.add_child(application)
	await process_frame
	assert(get_nodes_in_group("player").is_empty(),"Title must not generate a world")
	assert(application.screen=="main")
	assert(application.content.find_children("*", "TextureRect", true, false)[0].accessibility_name == "Museum of U")
	await controller_menu(application)
	await check_credits(application)
	application.new_game()
	var entries: Array[String] = []
	for child in application.content.get_children():
		if child is Button: entries.append(child.text)
	assert(entries == ["Start", "Back"])
	assert(application.content.find_children("*", "OptionButton", true, false).is_empty())
	DirAccess.remove_absolute(application.preferences_path)
	application.free()
	print("MENU SYSTEM PASS: visit identity, journal and save recovery, visitor menus, offline credits and controller reading")
	quit()

func controller_menu(application: Node) -> void:
	var router = root.get_node("GameInput")
	router.set_process(false)
	router.active_device = 7
	router.focused = true
	router.armed = true
	for frame in 8: await process_frame
	assert(root.gui_get_focus_owner() == application.first_button)
	assert(application.first_button.size.x > 0, "Title actions need a clickable area")
	# Exercise native GUI dispatch, not direct callbacks or synthetic ui actions.
	await menu_button(JOY_BUTTON_A, 8)
	assert(application.screen == "main", "An unselected controller must not activate menus")
	router.armed = false
	await menu_button(JOY_BUTTON_A)
	assert(application.screen == "main", "Held input on connection must remain gated")
	router.armed = true
	await menu_button(JOY_BUTTON_A)
	assert(application.screen == "new", "Cross/A must activate the focused native Button")
	for frame in 8: await process_frame
	assert(root.gui_get_focus_owner()==application.first_button and application.first_button.text=="Start")
	await menu_button(JOY_BUTTON_B)
	assert(application.screen == "main", "Circle/B must return to the main menu")
	for frame in 8: await process_frame
	await menu_button(JOY_BUTTON_DPAD_DOWN)
	assert(root.gui_get_focus_owner() != application.first_button, "D-pad must move menu focus")
	assert(InputMap.action_get_events("ui_accept").any(func(event): return event is InputEventKey))
	assert(InputMap.action_get_events("ui_cancel").any(func(event): return event is InputEventKey))
	application.open_settings(application.main_menu)
	var resolution_row: Control
	for row in application.content.get_children():
		if row.get_meta("setting_path","")=="display.resolution": resolution_row=row
	assert(resolution_row!=null,"Resolution must be available without Advanced")
	var resolution_choice: OptionButton=resolution_row.get_child(1)
	var original_resolution: String = GameSettings.value("display.resolution")
	var other_index := 1 if original_resolution == "native" else 0
	resolution_choice.select(other_index); resolution_choice.item_selected.emit(other_index)
	assert(application.draft.display.resolution == ("1280x720" if other_index == 1 else "native"))
	assert(GameSettings.value("display.resolution") == original_resolution, "Display choice waits for confirmation")
	application.draft.display.resolution = original_resolution
	application.settings_category="Graphics"; application.settings_page()
	var active_tab: Button=application.first_button
	assert(active_tab.button_pressed and active_tab.text=="Graphics")
	var slider: HSlider=application.content.find_children("*","HSlider",true,false)[0]
	slider.grab_focus()
	assert(active_tab.button_pressed,"Category selection persists when focus leaves its tab")
	assert(application.navigation.get_parent()!=application.content,"Category navigation remains outside scrolling form")
	var before:=slider.value
	await menu_button(JOY_BUTTON_DPAD_LEFT)
	assert(slider.value==before-1,"Each controller step moves exactly one percent")
	assert(slider.min_value==0 and slider.max_value==100 and slider.step==1)
	await menu_button(JOY_BUTTON_RIGHT_SHOULDER,8)
	assert(application.settings_category=="Graphics")
	await menu_button(JOY_BUTTON_RIGHT_SHOULDER)
	assert(application.settings_category=="Audio")
	await menu_button(JOY_BUTTON_LEFT_SHOULDER)
	assert(application.settings_category=="Graphics")
	for tab in Model.GALLERY_TABS:
		application.settings_category = tab
		application.advanced = true
		application.settings_page()
		for row in application.content.get_children():
			if row.has_meta("setting_path"):
				assert(Model.category(row.get_meta("setting_path")) == tab)
	application.main_menu()

func menu_button(button: JoyButton, device: int = 7) -> void:
	for pressed in [true, false]:
		var event := InputEventJoypadButton.new()
		event.device = device
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await process_frame

func menu_entry(app: Node, label: String) -> Button:
	for child in app.content.get_children():
		if child is Button and child.text == label: return child
	assert(false, "Missing entry " + label)
	return null

func check_credits(app: Node) -> void:
	var credits = app.credits
	menu_entry(app, credits.TITLE).pressed.emit()
	assert(app.screen == "credits")
	menu_entry(app, credits.CONTRIBUTORS).pressed.emit()
	var reader: RichTextLabel = app.first_button
	assert("Vadim Gubey" in reader.text and "Sergej Majboroda" in reader.text)
	assert("Miodrag Sejic" in reader.text and "Royalty Free" in reader.text)
	app.menu_back()
	menu_entry(app, credits.ENGINE).pressed.emit()
	reader = app.first_button
	assert(reader.text == Engine.get_license_text() and "Permission is hereby granted" in reader.text)
	app.menu_back()
	menu_entry(app, credits.COMPONENTS).pressed.emit()
	var components := Engine.get_copyright_info()
	assert(app.content.find_children("*", "Button", false, false).size() == components.size())
	var representative: String = components[-1].name
	menu_entry(app, representative).pressed.emit()
	assert(app.first_button.text == credits.component_text(components[-1]))
	app.menu_back()
	for frame in 8: await process_frame
	assert(root.gui_get_focus_owner() == menu_entry(app, representative))
	assert(app.scroll.get_global_rect().intersects(menu_entry(app, representative).get_global_rect()))
	var license_texts := Engine.get_license_info()
	for component in components:
		var body: String = credits.component_text(component)
		for part in component.parts:
			assert(part.license in body)
			for file in part.files: assert(file in body)
			for holder in part.copyright: assert(holder in body)
			for key in part.license.split(" "):
				if license_texts.has(key): assert(license_texts[key] in body)
	app.menu_back()
	menu_entry(app, credits.LICENSES).pressed.emit()
	assert(app.content.find_children("*", "Button", false, false).size() == license_texts.size() + 1)
	menu_entry(app, credits.BLENDKIT).pressed.emit()
	assert("www.blendkit.com/docs/licenses/" in app.first_button.text)
	app.menu_back()
	menu_entry(app, "Apache-2.0").pressed.emit()
	reader = app.first_button
	for frame in 8: await process_frame
	assert(reader.has_focus() and reader.text == license_texts["Apache-2.0"])
	var bar := reader.get_v_scroll_bar()
	assert(bar.page > 0 and bar.max_value > bar.page)
	await menu_button(JOY_BUTTON_DPAD_DOWN)
	assert(reader.has_focus() and bar.value > 0, "D-pad scrolls the focused notice")
	await menu_button(JOY_BUTTON_B)
	assert(credits.history.back() == credits.LICENSES)
	app.menu_back()
	menu_entry(app, credits.XR).pressed.emit()
	reader = app.first_button
	assert(FileAccess.get_file_as_string(credits.XR_TOOLKIT) in reader.text and "Bastiaan Olij" in reader.text)
	assert(FileAccess.get_file_as_string(credits.XR_HANDS) in reader.text and "DigitalN8m4r3" in reader.text)
	var presets := ConfigFile.new()
	assert(presets.load("res://export_presets.cfg") == OK)
	for section in presets.get_sections():
		if not presets.has_section_key(section, "include_filter"): continue
		var included: PackedStringArray = presets.get_value(section, "include_filter").split(",")
		for notice in [credits.MUSEUM_NOTICE, credits.XR_HANDS, credits.XR_TOOLKIT]:
			assert(notice.trim_prefix("res://") in included, "Export must include " + notice)
	app.menu_back()
	app.menu_back()
	for frame in 8: await process_frame
	assert(app.screen == "main" and root.gui_get_focus_owner() == menu_entry(app, credits.TITLE))

func journal_batch_cases() -> void:
	var journal := Journal.new()
	journal.begin_batch()
	journal.begin_batch()
	for n in 4100: journal.change("id_%04d" % n,{"value":n})
	journal.end_batch()
	var snapshot := journal.snapshot()
	assert(Journal.validate(snapshot).is_empty(),"A snapshot inside a batch must enforce exact bounds")
	assert(snapshot.records.size()==4096 and not snapshot.records.has("id_0003") and snapshot.records.has("id_0004"),"Equal-age eviction uses stable lexical identity order")
	journal.end_batch()
	journal.clock = 600.0
	journal.begin_batch()
	journal.change("id_0004",{"value":4})
	journal.change("id_0005",{"value":-5})
	journal.end_batch()
	assert(journal.records.id_0004.changed==0.0 and journal.records.id_0005.changed==600.0,"Only actual changes renew retention")
	journal.advance(1200.0)
	assert(journal.records.size()==1 and journal.records.has("id_0005"),"Active-time expiry remains exact after a batch")
	journal.erase("id_0005")
	assert(journal.snapshot().records.is_empty())
	var payload := {"nested":{"text":"é\"\n\\".repeat(12000)}}
	journal.begin_batch()
	for n in 16: journal.change("é\"_%02d" % n,payload)
	payload.nested.text="changed by caller"
	journal.end_batch()
	assert(journal.trimmed and journal.records.size()<16)
	assert(Journal.validate(journal.snapshot()).is_empty(),"UTF-8 and JSON escaping count toward the exact byte cap")
	assert(journal.records.values()[0].state.nested.text!="changed by caller","Payloads remain detached")
	var roundtrip := Journal.new()
	roundtrip.restore(JSON.parse_string(JSON.stringify(journal.snapshot())))
	assert(roundtrip.snapshot()==journal.snapshot(),"JSON restore preserves batch state and timestamps")
	journal.begin_batch()
	journal.change("oversized",{"text":"x".repeat(Journal.MAX_BYTES+1)})
	journal.end_batch()
	assert(not journal.records.has("oversized") and Journal.validate(journal.snapshot()).is_empty(),"An individual oversize change must be evicted, never published")
	print("JOURNAL BATCH PASS: nested boundaries, lexical eviction, exact UTF-8 byte cap, unchanged ages, expiry, detached payloads and JSON restore")
