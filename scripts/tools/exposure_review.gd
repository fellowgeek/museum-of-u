extends RefCounted
const Plan = preload("res://scripts/museum/exposure_plan.gd")
const Spawn = preload("res://scripts/session/playable_spawn.gd")

static func run(h: SceneTree) -> void:
	var wing: Node3D = h.manager.active_chunks_snapshot()[Vector2i.ZERO]
	assert(wing.get_meta("plan").exposure_wing)
	assert(not h.manager.active_chunks_snapshot()[Vector2i(0,1)].has_node("ExposureWing"))
	check_faces(wing.get_meta("geometry"))
	h.check_root_contact(wing.get_node("ExposureWing/CourtMagnolia"), Plan.CINEMA_Y+.115)
	await h.physics_frame
	await h.physics_frame
	await h.wait_for_art()
	check_reports(h,wing)
	for x in [-4.5,4.5]:
		var y := Plan.COURT_Y if x < 0 else Plan.LOUNGE_Y
		var path := [Vector3(0,0,2),Vector3(0,0,-3),Vector3(x,0,-3),Vector3(x,0,-6),
			Vector3(x,y,-30),Vector3(x,y,-32)]
		h.route(wing,path)
		path.reverse()
		h.route(wing,path)
		var mid := Vector3(x,y*.5,-18)
		var floor_hit: Dictionary = h.ray(wing,mid+Vector3.UP*.25,mid-Vector3.UP*.30)
		assert(floor_hit.collider.is_in_group("museum_floor") and floor_hit.normal.y >= .94)
		await restore(h,wing,mid)
	h.route(wing,[Vector3(-4.5,-4.5,-32),Vector3(-5,-4.5,-37),Vector3(-9.8,-4.5,-37),
		Vector3(-9.8,-4.5,-33.5),Vector3(-12.0,-4.5,-33.5),Vector3(-12.6,-4.5,-36.5)])
	h.route(wing,[Vector3(4.5,6,-32),Vector3(5.1,6,-36),Vector3(10.5,6,-36),Vector3(10.5,6,-39)])
	var upper := [Vector3(10.5,6,-39),Vector3(13.45,6,-40.7),Vector3(13.45,6,-43.3),
		Vector3(12.22,6,-44.2),Vector3(12.22,6,-49.8),Vector3(10.55,6,-52.0),Vector3(10.55,6,-60.3),Vector3(18,6,-61.3)]
	h.route(wing,upper)
	upper.reverse()
	h.route(wing,upper)
	await restore(h,wing,Vector3(12.22,6,-46.2))
	await restore(h,wing,Vector3(18,6,-61.3))
	for x in [-16.5,7.5]:
		var lower := [Vector3(6,-4.5,-39.6),Vector3(6,-4.5,-47),Vector3(x,-4.5,-47),
			Vector3(x,-4.5,-51),Vector3(x,-7.5,-69),Vector3(x,-7.5,-72),
			Vector3(-14.25,-7.5,-72),Vector3(-14.25,-7.5,-81),Vector3(-7.2,-7.5,-81),Vector3(-7.2,-7.5,-86)]
		h.route(wing,lower)
		lower.reverse()
		h.route(wing,lower)
		await restore(h,wing,Vector3(x,-6,-60))
	h.route(wing,[Vector3(-9.85,-4.5,-39.2),Vector3(-10.5,-4.5,-41.1),Vector3(-10.5,-4.5,-44.5)])
	await restore(h,wing,Vector3(-7.2,-7.5,-86))
	for point in [Vector3(4.5,-4.5,-33),Vector3(4.5,6,-33),Vector3(-12.9,-4.5,-37)]:
		await restore(h,wing,point)
	var screen: MeshInstance3D = wing.get_node("ExposureWing/Projection")
	var archive_roof: Dictionary = h.ray(wing,Vector3(-14.2,-1.95,-41.65),Vector3(-14.2,-.9,-41.65))
	assert(not archive_roof.is_empty())
	var archive_clearance: float = wing.to_local(archive_roof.position).y-(screen.position.y+screen.screen_size.y*.5+.05)
	assert(archive_clearance >= .45)
	h.actor.position = Vector3(-12.9,-4.46,-37)
	screen._process(.1)
	var first: int = screen.current_index
	assert(first >= 0 and screen.mesh.material.get_shader_parameter("photograph") == h.manager.library.textures[first])
	assert(not screen.mechanism.playing)
	screen._process(screen.DWELL)
	assert(screen.current_index != first)
	assert(screen.mechanism.playing and screen.mechanism.bus == GameSettings.AUDIO_BUSES.impacts)
	var second: int = screen.current_index
	screen._process(.6)
	assert(screen.lamp.light_color.is_equal_approx(h.manager.library.textures[second].get_meta("projection_tint")))
	assert(screen.beam_material.get_shader_parameter("lamp_tint").is_equal_approx(screen.lamp.light_color))
	screen.mechanism.stop()
	screen._process(screen.DWELL * h.manager.library.textures.size())
	assert(screen.current_index == second and not screen.mechanism.playing)
	h.actor.position = Vector3(4.5,6.04,-33)
	screen.mechanism.stop()
	screen._process(screen.DWELL)
	assert(screen.current_index == second and not screen.mechanism.playing)
	assert(h.manager.museum_room_at(h.actor.position) == "Afterimage Sky Lounge")
	assert(h.manager.museum_room_at(Vector3(4.5,-4.46,-33)) == "Aperture Court")
	assert(h.manager.museum_room_at(Vector3(-12.9,-4.46,-37)) == "Silver Archive")
	h.actor.position = Vector3(-5,-7.46,-87)
	var slides := {}
	var audible := 0
	var basement_clearance := INF
	for projector: Node in wing.get_meta("projectors"):
		if projector.room_name != "Camera Obscura": continue
		projector._process(.1)
		slides[projector.current_index] = true
		if projector.mechanism != null: audible += 1
		var frame_top: float = projector.position.y + projector.screen_size.y*.5 + .07
		var near_batten := -17.0 + roundf((projector.position.x+17.)/1.5)*1.5
		var from := Vector3(near_batten,frame_top+.003,-91.55)
		var hit: Dictionary = h.ray(wing,from,from+Vector3.UP*4.)
		assert(not hit.is_empty())
		basement_clearance = minf(basement_clearance,wing.to_local(hit.position).y-frame_top)
	assert(basement_clearance >= 1.25,"Visible wall between screen and ceiling battens")
	print("SCREEN CLEARANCE PASS: Camera Obscura %.2f m minimum, Silver Archive %.2f m" % [basement_clearance,archive_clearance])
	assert(slides.size() == 3 and audible == 1)
	assert(h.manager.museum_room_at(h.actor.position) == "Camera Obscura")
	h.actor.position = Vector3(18,6.04,-60.5)
	assert(h.manager.museum_room_at(h.actor.position) == "Lantern Cinema")
	assert(h.manager.museum_room_at(Vector3(12.22,6.04,-46.2)) == "Lantern Vestibule")
	var upstairs: Node = wing.get_meta("projectors").back()
	assert(upstairs.room_name == "Lantern Cinema" and is_equal_approx(upstairs.screen_size.x,12.0))
	upstairs._process(.01)
	var held: int = upstairs.current_index
	upstairs._process(upstairs.DWELL)
	assert(upstairs.current_index != held and upstairs.mechanism.playing)
	assert(upstairs.mechanism.global_position.distance_to(wing.to_global(upstairs.lens_position)) < .01)
	upstairs.mechanism.stop()
	if DisplayServer.get_name() != "headless": await hear_slide(h,upstairs)
	assert(h.ray(wing,Vector3(-6,-.1,-60),Vector3(-6,1.2,-60)).is_empty(),"Daylight reaches the triangular court")
	assert(not h.ray(wing,Vector3(-14,-.1,-64),Vector3(-14,1.2,-64)).is_empty(),"Solid roof beside opening")
	var water: MeshInstance3D = wing.get_node("OutdoorGarden/ReflectingPool")
	assert(water.mesh.subdivide_width >= 48 and water.mesh.material.get_shader_parameter("court_view") != null)
	var effects: Node = h.world.get_node("VisualEffects")
	var observer := Camera3D.new()
	h.world.add_child(observer)
	observer.make_current()
	observer.global_position = water.global_position+Vector3(0,1.26,2.4)
	effects._process(0)
	assert(effects.gallery_environment.ssr_enabled == (effects.supports_court_reflections and GameSettings.value("render.quality") != "low"))
	observer.global_position = Vector3(-5,-5.9,-85)
	effects._process(0)
	assert(not effects.gallery_environment.ssr_enabled)
	observer.free()
	for x in [5.25,9.75,14.25]:
		assert(h.ray(wing,Vector3(x+.06,9.75,-37),Vector3(x+.06,10.5,-37)).is_empty(),"Open crown")
		assert(not h.ray(wing,Vector3(x+.4,9.72,-37),Vector3(x+.4,10.5,-37)).is_empty(),"Vault shell")
	if DisplayServer.get_name() != "headless": await views(h,wing)
	print("EXPOSURE PASS: four ramp round trips, two basement levels, upper cinema, restored poses, five projectors, localized slide advances, screen headroom and shell joins")

static func hear_slide(h: SceneTree, projector: Node) -> void:
	var listener := AudioListener3D.new()
	h.world.add_child(listener)
	listener.global_position = Vector3(18,7.2,-58.65)
	listener.make_current()
	var bus := AudioServer.get_bus_index(GameSettings.AUDIO_BUSES.impacts)
	var capture := AudioEffectCapture.new()
	capture.buffer_length = .7
	var slot := AudioServer.get_bus_effect_count(bus)
	AudioServer.add_bus_effect(bus,capture)
	await h.create_timer(.16).timeout
	capture.clear_buffer()
	var before: int = projector.current_index
	projector._process(projector.DWELL)
	assert(projector.current_index != before and projector.mechanism.playing)
	var listener_distance := listener.global_position.distance_to(projector.mechanism.global_position)
	await h.create_timer(.32).timeout
	var peak := 0.0
	var frames := capture.get_frames_available()
	for sample in capture.get_buffer(frames):
		peak = maxf(peak,maxf(absf(sample.x),absf(sample.y)))
	AudioServer.remove_bus_effect(bus,slot)
	listener.free()
	assert(peak > .01,"Audible slide advance at default effects gain")
	print("PROJECTOR AUDIO PASS: seated peak %.1f dBFS at %.2f m (%s, %d frames)" % [linear_to_db(peak),listener_distance,AudioServer.get_driver_name(),frames])

static func check_plaster(neighbor: Node3D) -> void:
	for x in [-21.087,-21.034,-20.967,-20.913]:
		for height in [.41,2.13,5.84,7.20]:
			var count := 0
			for face in neighbor.get_meta("geometry").exposed:
				if face.axis != 2 or face.direction != 1 or absf(face.value-18.1) > .0002: continue
				if Geometry2D.is_point_in_polygon(Vector2(x,height),PackedVector2Array(face.polygon)):
					var paint: Color = face.material.get_shader_parameter("plaster_color")
					assert(paint.is_equal_approx(Color("717c6a")) or paint.is_equal_approx(Color("d9d2bf")),"Report 041 plaster")
					count += 1
			assert(count == 1)

static func plaster_report(h: SceneTree) -> void:
	var neighbor: Node3D = h.manager.active_chunks_snapshot()[Vector2i(0,1)]
	assert(h.manager.world_seed == 2079827498 and neighbor.get_meta("plan").variant == 4)
	check_plaster(neighbor)
	if DisplayServer.get_name() != "headless":
		await views(h,h.manager.active_chunks_snapshot()[Vector2i.ZERO],true)
	print("REPORT 041 PASS: a single receiving-wall finish at four heights")

static func check_reports(h: SceneTree, wing: Node3D) -> void:
	var neighbor: Node3D = h.manager.active_chunks_snapshot()[Vector2i(0,1)]
	if neighbor.get_meta("plan").variant == 4: check_plaster(neighbor)
	for x in [-6.09,-6.03,6.03,6.09]:
		for y in [-4.28,-2.15,-.31]:
			assert(not h.ray(wing,Vector3(x,y,-6.4),Vector3(x,y,-5.6)).is_empty(),"Report 044 retaining-wall return")
	for y in [-4.29,-2.8,-1.51]:
		var corner := Vector3(-18,y,-30)
		for delta in [Vector3(.23,0,-.012),Vector3(.012,0,-.23),Vector3(.19,0,-.17)]:
			assert(not h.ray(wing,corner+delta,corner-delta).is_empty(),"Report 045 wall junction")
	for x in [-15.13,-15.022,6.022,6.13]:
		for z in [-51.05,-50.955]:
			var at := Vector3(x,Plan.COURT_Y+1.06,z)
			var hit: Dictionary = h.ray(wing,at+Vector3.UP*.22,at-Vector3.UP*.22)
			assert(not hit.is_empty() and absf(wing.to_local(hit.position).y-at.y)<.012,"Report 046 continuous coping")

static func check_faces(geometry: RefCounted) -> void:
	# Every sampled plane contains one exposed face, or none at a buried join.
	for sample in [[Vector3(-14,.46,-58.62),1,-1],[Vector3(-14,.76,-58.62),1,1],
		[Vector3(-6,.46,-59.5),1,0],[Vector3(-9.10,-2.0,-37.37),1,-1],
		[Vector3(-15.1,-4.20,-75.27),1,-1],[Vector3(-4.25,-.95,-84.53),1,-1],
		[Vector3(-4.25,-.65,-84.53),1,1],[Vector3(-4.5,-.11,-6),2,0],
		[Vector3(-4.5,-4.62,-30),2,0],[Vector3(4.5,5.88,-30),2,0],
		[Vector3(-16.5,-4.62,-51),2,0],[Vector3(9.0,-.65,-50.20),0,-1],
		[Vector3(6.055,-1.98,-6),2,-1],[Vector3(-15.084,-3.472,-51),2,0],
		[Vector3(-17.98,-2.66,-30),2,-1],[Vector3(-18.02,-2.66,-30),2,0],[Vector3(13.21,5.89,-42),2,0],
		[Vector3(12.67,8.56,-42.09),1,-1],[Vector3(12.72,8.72,-47.89),1,-1],
		[Vector3(20.03,12.9,-53.79),1,-1],[Vector3(20.03,13.2,-53.79),1,1]]:
		var at: Vector3 = sample[0]
		var axis: int = sample[1]
		var uv := Vector2(at[(axis+1)%3],at[(axis+2)%3])
		var count := 0
		for face in geometry.exposed:
			if face.axis != axis or absf(face.value-at[axis]) > .0001: continue
			if Geometry2D.is_point_in_polygon(uv,PackedVector2Array(face.polygon)):
				assert(face.direction == sample[2],"Face normal or hidden contact at "+str(at))
				count += 1
		assert(count == (0 if sample[2] == 0 else 1),"Single closed surface at "+str(at))

static func restore(h: SceneTree, wing: Node3D, local: Vector3) -> void:
	var desired := wing.to_global(local+Vector3.UP*.04)
	var result: Dictionary = await h.manager.museum_spawn(h.actor,desired,Spawn.new())
	assert(not result.is_empty() and result.position.distance_to(desired) < .09,"Restore at intended floor: " + str(local))

static func views(h: SceneTree, wing: Node3D, plaster_only := false) -> void:
	h.root.size = Vector2i(1440,900)
	h.actor.get_node("UI").hide()
	var camera := Camera3D.new()
	camera.fov = 64
	h.world.add_child(camera)
	camera.make_current()
	# The fixed review album and camera poses put these patches inside each slide.
	var screen_patches := {
		"archive": Rect2i(60,44,10,10),
		"camera-obscura": Rect2i(10,45,9,10),
		"lantern-cinema": Rect2i(43,40,10,12),
	}
	var shots := [
		["arrival",Vector3(1.3,1.6,3.4),Vector3(-.5,1.35,-13)],
		["lightwell",Vector3(3.95,2.55,-10),Vector3(-.9,-1.0,-28)],
		["court",Vector3(-3.85,-2.50,-22.2),Vector3(-1.15,-1.8,-37)],
		["meridian",Vector3(-2.15,-2.9,-16.8),Vector3(.3,-2.04,-25)],
		["herbarium",Vector3(-6.65,-2.9,-34),Vector3(-2.75,-1.9,-41.5)],
		["archive",Vector3(-11.85,-2.92,-31.75),Vector3(-15.1,-2.95,-37.2)],
		["darkroom-bench",Vector3(-14.75,-2.91,-35.93),Vector3(-17.34,-3.03,-35.59)],
		["sky-lounge",Vector3(4.2,7.62,-30.9),Vector3(10.5,7.58,-38.2)],
		["sky-return",Vector3(15.6,7.6,-39.3),Vector3(6,7.47,-32.5)],
		["ridge-seats",Vector3(5.32,7.57,-35.15),Vector3(8.60,7.35,-39.6)],
		["negative-court",Vector3(-12.1,-5.88,-71.9),Vector3(-5.8,-3.25,-59.9)],
		["negative-balcony",Vector3(1.2,-2.88,-48.05),Vector3(-6.9,-3.37,-63.9)],
		["triangle-tree",Vector3(1.32,-5.88,-65.8),Vector3(-6.46,-3.45,-60.88)],
		["camera-obscura",Vector3(-13.1,-5.9,-78.7),Vector3(-4.9,-4.18,-92.3)],
		["basement-seated",Vector3(-4.53,-6.32,-84.9),Vector3(-4.5,-4.43,-92.88)],
		["cyanotype-passage",Vector3(-7.55,-2.92,-46.88),Vector3(-3.23,-2.89,-42.24)],
		["optical-case",Vector3(-5.35,-5.92,-78.95),Vector3(-7.66,-5.88,-75.52)],
		["lounge-console",Vector3(11.05,7.57,-33.10),Vector3(9.72,7.01,-30.55)],
		["lantern-lobby",Vector3(13.22,7.58,-41.2),Vector3(14.0,7.52,-45.03)],
		["lantern-cinema",Vector3(11.32,7.62,-49.89),Vector3(18.2,8.64,-65.7)],
		["lantern-row",Vector3(22.55,7.19,-54.92),Vector3(17.85,8.65,-65.84)],
		["lantern-curtain",Vector3(25.37,7.59,-56.8),Vector3(22.5,8.66,-64.65)],
		["beam-upper",Vector3(10.3,7.65,-54.1),Vector3(18.1,8.02,-53.1)],
		["beam-basement",Vector3(6.75,-5.93,-83.7),Vector3(-5.6,-5.60,-82.3)],
		["beam-archive",Vector3(-16.56,-2.88,-37.7),Vector3(-13.85,-3.04,-36.7)],
		["projection-booth",Vector3(.62,-5.9,-76.1),Vector3(-5.2,-4.48,-92.4)],
		["triptych",Vector3(-4.5,-5.91,-80.4),Vector3(-4.5,-4.05,-92.9)]]
	for pose in [[44,Vector3(3.933,-2.899,-8.841),-2.414,-.0022],
		[45,Vector3(-16.043,-2.899,-35.466),2.10574,-.166667],
		[46,Vector3(-15.992,-2.899,-49.998),-.616483,-.52222],
		[41,Vector3(19.1654,1.59945,61.488),-2.69997,.187456]]:
		if pose[0] == 41 and h.manager.world_seed != 2079827498: continue
		var facing := Basis(Vector3.UP,pose[2])*Basis(Vector3.RIGHT,pose[3])*Vector3.FORWARD
		for shift in [0.,.14]:
			var eye: Vector3 = pose[1]+Vector3.RIGHT.rotated(Vector3.UP,pose[2])*shift
			shots.append(["report-%d-%.2f"%[pose[0],shift],eye,eye+facing])
	# Both faces of an opening and neighboring camera translations expose thin
	# reveals, slope/landing cracks, glass surrounds and the roof's edge faces.
	for joint in [
		["arch",Vector3(1.38,3.15,0),Vector3(.78,-.43,1.7)],
		["court-landing",Vector3(-3.16,-4.48,-30),Vector3(-.7,1.04,1.6)],
		["sky-landing",Vector3(5.88,6.01,-30),Vector3(-.7,1.08,1.6)],
		["archive-jamb",Vector3(-9.10,-2.10,-36.02),Vector3(1.26,-.42,-.75)],
		["sky-corner",Vector3(3.1,8.98,-41.9),Vector3(1.10,-.62,1.40)],
		["vault",Vector3(9.87,9.97,-36),Vector3(.8,-.92,1.3)],
		["concrete-portal",Vector3(4.57,-1.74,-42.1),Vector3(.8,-.76,1.3)],
		["triangle-reveal",Vector3(-6,.62,-52.25),Vector3(.8,-1.4,1.3)],
		["clerestory-return",Vector3(8.96,-.67,-50.20),Vector3(-1.35,.48,.6)],
		["cinema-jamb",Vector3(-12.78,-4.23,-75.3),Vector3(-.7,-.75,1.4)],
		["retaining-return",Vector3(6.09,-2.11,-5.95),Vector3(-.72,-.33,-1.1)],
		["archive-corner",Vector3(-17.98,-1.51,-30.02),Vector3(.75,-.7,-.87)],
		["coping-elbow",Vector3(-15.08,-3.44,-50.97),Vector3(-.78,.74,.78)],
		["upper-threshold",Vector3(12.02,8.55,-42.08),Vector3(.83,-.63,1.08)],
		["upper-cinema-jamb",Vector3(13.62,8.71,-47.88),Vector3(-.57,-.66,1.1)],
		["baffle-head",Vector3(16.45,9.17,-45.05),Vector3(-.64,-.68,1.4)],
		["upper-eave",Vector3(9.01,12.88,-59.02),Vector3(.78,-.72,1.12)]]:
		for side in [-1,1]:
			for shift in [0.0,.14]:
				var offset: Vector3 = joint[2]*side+Vector3(shift,0,shift*.33)
				if "landing" in joint[0]: offset.y = 1.12
				if joint[0] in ["concrete-portal","cinema-jamb","archive-jamb","upper-threshold","upper-cinema-jamb"]: offset.y = -.63
				if joint[0] == "coping-elbow": offset.y = .70
				shots.append(["%s-%d-%.2f"%[joint[0],side,shift],joint[1]+offset,joint[1]])
	var garden: Node3D = wing.get_node("OutdoorGarden")
	for pose in [["water",Vector3(16.45,1.58,1.67),Vector3(11.25,.38,5.2)],
		["inlet",Vector3(10.9,1.3,2.47),Vector3(9.05,.60,4.80)],
		["grazing",Vector3(18.18,.98,4.35),Vector3(9,.47,4.95)]]:
		shots.append([pose[0],wing.to_local(garden.to_global(pose[1])),wing.to_local(garden.to_global(pose[2]))])
	if plaster_only:
		shots = shots.filter(func(s: Array) -> bool: return str(s[0]).begins_with("report-41-"))
		var neighbor: Node3D = h.manager.active_chunks_snapshot()[Vector2i(0,1)]
		for side in [-1,1]:
			for shift in [0.,.14]:
				var corner := Vector3(-21,2.05,18)
				var at := corner+Vector3(.84+shift,-.41,side*1.42)
				shots.append(["plaster-%d-%.2f"%[side,shift],wing.to_local(neighbor.to_global(at)),wing.to_local(neighbor.to_global(corner))])
	for shot in shots:
		camera.fov = 56.0 if shot[0] in ["ridge-seats","triangle-tree","darkroom-bench"] else 64.0
		if str(shot[0]).begins_with("report-"): camera.fov = 75.0
		camera.global_position = wing.to_global(shot[1])
		camera.look_at(wing.to_global(shot[2]))
		camera.reset_physics_interpolation()
		h.actor.global_position = camera.global_position - Vector3.UP*1.58
		if shot[0] in ["archive","camera-obscura","lantern-cinema"] or str(shot[0]).begins_with("beam-"):
			await h.create_timer(.65).timeout
		var compare_beam := str(shot[0]).begins_with("beam-")
		if compare_beam:
			for projector: Node in wing.get_meta("projectors"): projector.set_process(false)
		for i in 4: await h.process_frame
		await RenderingServer.frame_post_draw
		var lit: Image = h.root.get_texture().get_image()
		assert(lit.save_jpg(h.directory.path_join(shot[0]+".jpg"),.95) == OK)
		if screen_patches.has(shot[0]):
			var sample := lit.duplicate() as Image
			sample.resize(100,100,Image.INTERPOLATE_LANCZOS)
			var floor_light := mean_luminance(sample,Rect2i(20,80,55,14))
			var ceiling_light := mean_luminance(sample,Rect2i(22,6,51,16))
			var slide_light := mean_luminance(sample,screen_patches[shot[0]])
			assert(floor_light>.015 and floor_light<.19,"%s floor and furniture keep low, visible fill"%shot[0])
			assert(ceiling_light>.012 and ceiling_light<.11,"%s ceiling stays in shadow"%shot[0])
			assert(slide_light>.23 and slide_light>2.75*maxf(floor_light,ceiling_light),"%s screen leads the room in brightness"%shot[0])
			print("SCREEN CONTRAST PASS: %s slide %.1f, floor %.1f, ceiling %.1f (0–255)"%[shot[0],255.*slide_light,255.*floor_light,255.*ceiling_light])
		if compare_beam:
			var beams: Array[Node] = h.get_nodes_in_group("museum_projection_beams")
			for item in beams: item.hide()
			for i in 4: await h.process_frame
			await RenderingServer.frame_post_draw
			var unlit: Image = h.root.get_texture().get_image()
			assert(unlit.save_jpg(h.directory.path_join(shot[0]+"-unlit.jpg"),.95)==OK)
			for item in beams: item.show()
			for projector: Node in wing.get_meta("projectors"): projector.set_process(true)
			var bright := 0
			var samples := 0
			for y in range(8,lit.get_height(),16):
				for x in range(8,lit.get_width(),16):
					if lit.get_pixel(x,y).get_luminance()-unlit.get_pixel(x,y).get_luminance() > 12./255.: bright += 1
					samples += 1
			var fraction := float(bright)/samples
			assert(fraction > .04,"Projected light must read from the side aisle")
			print("BEAM PASS: %s brightened %.1f%% of the matched view" % [shot[0],fraction*100.0])
	camera.free()

static func mean_luminance(image: Image, area: Rect2i) -> float:
	var total := 0.
	for y in range(area.position.y,area.end.y):
		for x in range(area.position.x,area.end.x):
			total += image.get_pixel(x,y).get_luminance()
	return total/area.get_area()
