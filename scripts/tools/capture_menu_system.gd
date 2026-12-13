extends SceneTree

var destination := OS.get_environment("MUSEUM_MENU_CAPTURE_DIR")

func _init() -> void: run.call_deferred()

func capture(app: Node, name: String, size: Vector2i) -> void:
	root.size = size
	await create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	assert(frame.get_size() == size, "Capture must match the requested window dimensions")
	assert(frame.save_png(destination.path_join(name + "-" + str(size.x) + ".png")) == OK)
	assert(app.surface.is_visible_in_tree())

func run() -> void:
	if destination.is_empty(): destination = "res://captures/menu-system"
	assert(destination.begins_with("res://captures/"))
	assert(DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(destination)) == OK)
	var app = load("res://scenes/ui/application.tscn").instantiate()
	app.preferences_path = destination.path_join("capture-preferences.json")
	root.add_child(app)
	await create_timer(0.5).timeout
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_size = Vector2i.ZERO
	for size in [Vector2i(800, 600), Vector2i(1600, 900)]:
		app.main_menu()
		await capture(app, "title", size)
		app.new_game()
		await capture(app, "new-visit", size)
		app.credits.open(app, app.main_menu)
		await capture(app, "credits", size)
		app.credits.enter(app, app.credits.LICENSES)
		app.credits.enter(app, "Apache-2.0")
		await capture(app, "license", size)
	app.free()
	print("MUSEUM MENU CAPTURE PASS: title, new visit, credits and license reader at two window sizes")
	quit()
