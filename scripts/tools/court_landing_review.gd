extends RefCounted
## Reproduce the six November 25 visitor reports and the woodland atmosphere.
const Plan = preload("res://scripts/museum/exposure_plan.gd")
const Structure = preload("res://scripts/museum/exposure_geometry.gd")
const Folders = preload("res://scripts/museum/photo_folders.gd")
const Photos = preload("res://scripts/museum/photo_library.gd")
const Feature = preload("res://scripts/museum/court_photograph.gd")
const Assets = preload("res://scripts/museum/asset_library.gd")
const NegativeCourt = preload("res://scripts/museum/negative_court.gd")
const REPORTS := [
	[1,Vector3(3.605702,1.6000666,-4.177183),.3393701,-.4311111],
	[2,Vector3(-3.404764,1.6009432,-4.897594),-.3539633,-.5688888],
	[3,Vector3(2.163645,-2.899407,-17.127384),2.942555,-.0777775],
	[4,Vector3(-3.466434,-2.899407,-36.850353),-.0606301,.1533336],
	[6,Vector3(5.074028,-5.899586,-64.320984),2.418109,-.0888887],
	[7,Vector3(4.852185,7.600942,-31.385118),-2.469520,-.3111106],
]

static func prepare_album(base: String) -> String:
	var album := ProjectSettings.globalize_path(base.path_join("album"))
	assert(Folders.prepare(album)==OK)
	var visitor := album.path_join("Visitor")
	assert(DirAccess.make_dir_recursive_absolute(visitor)==OK)
	# External files in an isolated visitor folder exercise the normal library path.
	assert(Folders._copy_original("res://sample/art14.jpg",visitor.path_join("01 Landscape.jpg"))==OK)
	assert(Folders._copy_original("res://sample/art11.jpg",visitor.path_join("02 Portrait.jpg"))==OK)
	var alternate := base.path_join("sample-comparison.jpg")
	assert(Folders._copy_original("res://sample/art14.jpg",alternate)==OK)
	var replacement := FileAccess.open(alternate,FileAccess.READ_WRITE)
	var length := replacement.get_length()
	assert(Photos.is_starter_copy("Sample 2/art14.jpg",alternate,length))
	replacement.seek(24)
	var previous := replacement.get_8()
	replacement.seek(24)
	replacement.store_8(previous^1)
	replacement.close()
	assert(not Photos.is_starter_copy("Sample 2/art14.jpg",alternate,length),"A visitor replacement of the same name and byte count stays eligible")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(alternate))
	return album

static func run(h: SceneTree) -> void:
	var wing: Node3D = h.manager.active_chunks_snapshot()[Vector2i.ZERO]
	var room: Node3D = wing.get_node("ExposureWing")
	var feature: Node3D = wing.get_node("CourtPhotograph")
	await h.physics_frame
	await h.physics_frame
	await h.wait_for_art()
	check_guards(h,wing)
	h.check_root_contact(room.get_node("LightwellPalm"),Plan.COURT_Y+.43)
	for item in [["LightwellBench",Plan.COURT_Y],["EastSculptureBench",Plan.CINEMA_Y],
			["WestSculptureBench",Plan.CINEMA_Y],["CourtSculpture",Plan.CINEMA_Y+.74]]:
		var node: Node3D = room.get_node(item[0])
		var bounds: AABB = node.transform * Assets.visual_bounds(node)
		assert(absf(bounds.position.y-item[1])<.012,"Grounded exhibit or bench: "+str(item[0]))
		if item[0]=="CourtSculpture":
			assert(node.get_meta("museum_asset_id")==NegativeCourt.sculpture_id(h.manager.world_seed))
			for x in [bounds.position.x-.045,bounds.end.x+.045]:
				for z in [bounds.position.z-.045,bounds.end.z+.045]:
					var at := Vector3(x,item[1],z)
					var support: Dictionary = h.ray(wing,at+Vector3.UP*.05,at-Vector3.UP*.06)
					assert(not support.is_empty() and absf(wing.to_local(support.position).y-at.y)<.012,"Plinth covers the installed work")
			continue
		var side := Vector3(.0,.065,.13)
		var hit: Dictionary = h.ray(wing,node.position+side,node.position+side-Vector3.UP*.16)
		assert(not hit.is_empty() and absf(wing.to_local(hit.position).y-item[1])<.025)
	h.route(wing,[Vector3(2.54,-4.5,-28),Vector3(2.54,-4.5,-21.7),Vector3(1.9,-4.5,-12.2),Vector3(2.23,-4.5,-10.0),Vector3(2.23,-4.5,-7.15),Vector3(-.9,-4.5,-6.86)])
	h.route(wing,[Vector3(3.1,-7.5,-69.8),Vector3(3.1,-7.5,-57),Vector3(.4,-7.5,-53),Vector3(-5.6,-7.5,-52.32),Vector3(-13.8,-7.5,-52.32),Vector3(-13.8,-7.5,-70.1)])
	var index: int = feature.get_meta("photo_index")
	assert(h.manager.library.entries[index].relative=="Visitor/01 Landscape.jpg")
	assert(feature.face.visible and feature.paper.albedo_texture==h.manager.library.textures[index])
	assert(is_equal_approx(feature.face.mesh.size.x,Feature.APERTURE.x) and feature.face.mesh.size.y<=Feature.APERTURE.y)
	assert(is_equal_approx(feature.face.mesh.size.aspect(),float(h.manager.library.entries[index].width)/h.manager.library.entries[index].height))
	if DisplayServer.get_name() != "headless": await views(h,wing)
	# A failed first choice can still be present in a scan until the next visit.
	h.manager.library.entries[index].unavailable = true
	h.manager._texture_failed(index)
	await h.wait_for_art()
	var portrait: int = feature.get_meta("photo_index")
	assert(h.manager.library.entries[portrait].relative=="Visitor/02 Portrait.jpg")
	assert(feature.face.visible and feature.paper.albedo_texture==h.manager.library.textures[portrait])
	assert(is_equal_approx(feature.face.mesh.size.y,Feature.APERTURE.y))
	assert(is_equal_approx(feature.face.mesh.size.aspect(),float(h.manager.library.entries[portrait].width)/h.manager.library.entries[portrait].height))
	h.manager.library.entries[portrait].unavailable = true
	h.manager._texture_failed(portrait)
	assert(h.manager.library.entries[feature.get_meta("photo_index")].starter_copy)
	var empty: Node = Photos.new()
	feature.select_from(empty)
	assert(not feature.face.visible and not feature.has_meta("photo_index"))
	empty.free()
	var collection := {}
	for seed_value in range(-50,51): collection[NegativeCourt.sculpture_id(seed_value)] = true
	assert(collection.size()==NegativeCourt.COURT_WORKS.size() and not collection.has("jungling"))
	var first: Node3D = room.get_node("CourtSculpture")
	var id: String = first.get_meta("museum_asset_id")
	var pose := first.transform
	var old_wings: Array[Vector2i] = [Vector2i.ZERO]
	h.manager._unload_chunks(old_wings)
	await h.process_frame
	h.manager._load_chunk(Vector2i.ZERO)
	var reloaded: Node3D = h.manager.active_chunks_snapshot()[Vector2i.ZERO].get_node("ExposureWing/CourtSculpture")
	assert(reloaded.get_meta("museum_asset_id")==id and reloaded.transform.is_equal_approx(pose))
	print("COURT SCULPTURE PASS: ",id," seed ",h.manager.world_seed,", grounded at four corners and identical after wing reload, ",collection.size()," eligible works")
	print("COURT REPORTS PASS: three ramp junctions, both courts, grounded furniture, accessible routes, external photograph, portrait fallback and empty mount")

static func check_guards(h: SceneTree, wing: Node3D) -> void:
	var geometry: RefCounted = wing.get_meta("geometry")
	# Every end-cap contact at the two foyer corners and both lounge jambs is buried.
	for joint in [[-3.075,-6.,0.],[3.075,-6.,0.],[3.075,-30.,6.],[5.925,-30.,6.]]:
		for dx in [-.057,.057]:
			var x: float = joint[0]+dx
			for height in [.26,.92,1.025]:
				for face in geometry.exposed:
					if face.axis!=2 or absf(face.value-joint[1])>.0002: continue
					assert(not Geometry2D.is_point_in_polygon(Vector2(x,joint[2]+height),PackedVector2Array(face.polygon)),"Buried ramp end at "+str(joint))
			for dz in [-.025,.025]:
				var y: float = joint[2]+Structure.GUARD_TOP
				var slope: float = -.25 if x>0 else .1875
				var on_ramp: bool = dz<0 if joint[1]==-6.0 else dz>0
				if on_ramp: y += dz*slope
				var at := Vector3(x,y,joint[1]+dz)
				var glass_jamb: bool = joint[1]==-30. and dz<0 and x < 5.95
				if glass_jamb:
					# At a mullion the cap is buried. The full guard still closes the aisle side.
					var from := at+Vector3(.32,-.03,0)
					if x>5.: from.x = x-.30
					var hit: Dictionary = h.ray(wing,from,at-Vector3.UP*.03)
					assert(not hit.is_empty(),"Continuous lounge jamb")
				else:
					var hit: Dictionary = h.ray(wing,at+Vector3.UP*.045,at-Vector3.UP*.065)
					assert(not hit.is_empty() and absf(wing.to_local(hit.position).y-y)<.009,"Continuous bronze coping: "+str(at))
	# Glass ends where the mullions begin, including the entrance post and both side returns.
	for joint in [[0,5.94,Vector2(7.51,-30.075)],[0,7.455,Vector2(7.51,-41.925)],
			[2,-39.045,Vector2(3.075,7.51)],[2,-32.955,Vector2(16.425,7.51)]]:
		for face in geometry.exposed:
			if face.axis!=joint[0] or absf(face.value-joint[1])>.0002: continue
			assert(not Geometry2D.is_point_in_polygon(joint[2],PackedVector2Array(face.polygon)),"Hidden glazing contacts")
	print("RAMP JOINS PASS: full-width masonry and caps at the two foyer ends and both lounge jambs, four glazing contacts")

static func picture(h: SceneTree, camera: Camera3D, eye: Vector3, target: Vector3, name: String, settle := 5) -> Image:
	camera.global_position = eye
	camera.look_at(target)
	camera.reset_physics_interpolation()
	h.actor.global_position = eye-Vector3.UP*1.6
	for i in settle: await h.process_frame
	await RenderingServer.frame_post_draw
	var image: Image = h.root.get_texture().get_image()
	assert(image.save_jpg(h.directory.path_join(name+".jpg"),.94)==OK)
	return image

static func views(h: SceneTree, wing: Node3D) -> void:
	h.root.size = Vector2i(1440,900)
	h.actor.get_node("UI").hide()
	var camera := Camera3D.new()
	h.world.add_child(camera)
	camera.make_current()
	camera.fov = 75
	for report in REPORTS:
		var direction := Basis(Vector3.UP,report[2])*Basis(Vector3.RIGHT,report[3])*Vector3.FORWARD
		for shift in [0.,.14]:
			var eye: Vector3 = report[1]+Vector3.RIGHT.rotated(Vector3.UP,report[2])*shift
			await picture(h,camera,wing.to_global(eye),wing.to_global(eye+direction),"report-%03d-%.2f"%[report[0],shift])
	camera.fov = 58
	for joint in [["foyer-east",Vector3(3.075,1.02,-6),.72],["foyer-west",Vector3(-3.075,1.02,-6),-.72],
			["lounge-east",Vector3(5.925,7.03,-30),-.73],["lounge-west",Vector3(3.075,7.03,-30),.73],
			["glass-corner",Vector3(16.42,7.06,-41.93),-.88],["cinema-threshold",Vector3(12,7.06,-42.04),1.10]]:
		for side in [-1,1]:
			for shift in [0.,.14]:
				var eye: Vector3 = joint[1]+Vector3(joint[2]+shift,.52,side*1.36)
				if joint[0]=="glass-corner" and side==-1:
					eye = joint[1]+Vector3(1.52+shift,.52,.68)
				await picture(h,camera,wing.to_global(eye),wing.to_global(joint[1]),"%s-%d-%.2f"%[joint[0],side,shift])
	await picture(h,camera,wing.to_global(Vector3(.09,-5.90,-58.65)),wing.to_global(Vector3(-3.15,-5.93,-54.1)),"sculpture")
	var plinth: Vector3 = wing.get_node("ExposureWing/CourtSculpture").position
	for side in [-1,1]:
		for shift in [0.,.14]:
			var eye := plinth+Vector3(side*1.63+shift,.83,side*1.44)
			await picture(h,camera,wing.to_global(eye),wing.to_global(plinth),"plinth-%d-%.2f"%[side,shift])
	await picture(h,camera,wing.to_global(Vector3(1.48,-2.90,-14.8)),wing.to_global(Vector3(-.58,-2.4,-9.62)),"palm-court")
	await picture(h,camera,wing.to_global(Vector3(-3.8,-2.8,-34.2)),wing.to_global(Vector3(-3,-1.82,-41.91)),"feature-photograph")
	await picture(h,camera,wing.to_global(Vector3(-13.8,-5.75,-52.8)),wing.to_global(Vector3(-14.7,-5.5,-51.0)),"cast-surface")
	for shift in [0.,.14]:
		await picture(h,camera,wing.to_global(Vector3(-12.6+shift,-5.88,-54.5)),wing.to_global(Vector3(-15.,-5.03,-58.2)),"runoff-ramp-%.2f"%shift)
	await picture(h,camera,wing.to_global(Vector3(4.1,-5.9,-67.8)),wing.to_global(Vector3(1.6,-7.34,-63.)),"court-floor")
	var garden: Node3D = wing.get_node("OutdoorGarden")
	var effects: Node = h.world.get_node("VisualEffects")
	var env: Environment = effects.gallery_environment
	var sun: DirectionalLight3D = h.world.get_node("Sun")
	var gallery_key := sun.light_energy
	var saved := env.fog_enabled
	assert(effects.woodland_weight==0. and not env.volumetric_fog_enabled,"Gallery air inside the court")
	for spot in [["glade",Vector3(31.2,1.93,13.4),Vector3(43,1.86,21.5)],
			["deep-woods",Vector3(53,2.02,7.4),Vector3(72,2.05,21.4)]]:
		var eye := garden.to_global(spot[1])
		var target := garden.to_global(spot[2])
		env.fog_enabled = true
		var misty := await picture(h,camera,eye,target,spot[0],20)
		assert(effects.woodland_weight>.9)
		var daylight := sun.light_energy
		if sun.shadow_enabled: assert(daylight > gallery_key)
		else: assert(is_equal_approx(daylight,gallery_key))
		assert(env.volumetric_fog_enabled==(effects.supports_court_reflections and GameSettings.value("render.quality")!="low"))
		env.fog_enabled = false
		var clear := await picture(h,camera,eye,target,spot[0]+"-clear",20)
		assert(is_equal_approx(sun.light_energy,daylight),"Disabling mist keeps the same outdoor lighting")
		assert(effects.woodland_weight==0 and not env.volumetric_fog_enabled)
		misty.resize(128,80,Image.INTERPOLATE_LANCZOS)
		clear.resize(128,80,Image.INTERPOLATE_LANCZOS)
		var distant := light_difference(misty,clear,Rect2i(16,16,96,34))
		var near := light_difference(misty,clear,Rect2i(16,58,96,22))
		assert(distant>.012 and distant>near+.003,"Mist separates the distant trees while retaining nearby contrast")
		print("FOREST LIGHT PASS: %s, distant +%.1f%%, foreground +%.1f%%" % [spot[0],100.*distant,100.*near])
	env.fog_enabled = saved
	await picture(h,camera,wing.to_global(Vector3(4.5,7.58,-32.5)),wing.to_global(Vector3(5,7.1,-28)),"lounge-return",12)
	assert(effects.woodland_weight==0 and is_equal_approx(env.fog_density,.0008))
	assert(is_equal_approx(sun.light_energy,gallery_key),"Restore the gallery key on return")
	print("WOODLAND ATMOSPHERE PASS: glade and deep forest, fog switch, quality path and gallery return")
	camera.free()

static func light_difference(mist: Image, clear: Image, area: Rect2i) -> float:
	var difference := 0.0
	for y in range(area.position.y,area.end.y):
		for x in range(area.position.x,area.end.x):
			difference += mist.get_pixel(x,y).get_luminance()-clear.get_pixel(x,y).get_luminance()
	return difference / area.get_area()
