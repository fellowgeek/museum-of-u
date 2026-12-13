extends SceneTree
## External-photo invariants, physical museum routes, exposed faces and source views.
const Photos = preload("res://scripts/museum/photo_library.gd")
const Folders = preload("res://scripts/museum/photo_folders.gd")
const Geometry = preload("res://scripts/museum/museum_geometry.gd")
const Builder = preload("res://scripts/museum/gallery_builder.gd")
const AssetReview = preload("res://scripts/museum/asset_review.gd")
var world: Node3D
var manager: Node3D
var actor: CharacterBody3D
var directory := "res://captures/museum-draft"
class SourceRig extends "res://scripts/vr/vr_game.gd":
	func _ready() -> void: pass

func _init() -> void:
	var override:=OS.get_environment("MUSEUM_DRAFT_CAPTURE_DIR")
	if not override.is_empty():
		assert(override.begins_with("res://captures/"))
		directory=override
	call_deferred("run")

func watchdog() -> void:
	var deadline:=Time.get_ticks_msec()+360000
	while Time.get_ticks_msec()<deadline: await process_frame
	push_error("Museum draft harness timed out")
	quit(1)

func photo_checks() -> void:
	var fixture:=ProjectSettings.globalize_path(directory.path_join("fixtures"))
	DirAccess.make_dir_recursive_absolute(fixture.path_join("sub"))
	var image:=Image.create(4,2,false,Image.FORMAT_RGB8)
	image.fill(Color.BLACK); image.set_pixel(0,0,Color.RED)
	var expected: Array[Vector2i]=[Vector2i(0,0),Vector2i(3,0),Vector2i(3,1),Vector2i(0,1),Vector2i(0,0),Vector2i(1,0),Vector2i(1,3),Vector2i(0,3)]
	for orientation in range(1,9):
		var changed:=image.duplicate() as Image
		Photos.orient(changed,orientation)
		assert(changed.get_size()==(Vector2i(2,4) if orientation>=5 else Vector2i(4,2)))
		assert(changed.get_pixelv(expected[orientation-1]).is_equal_approx(Color.RED),"EXIF orientation %d"%orientation)
	assert(image.save_png(fixture.path_join("photo10.png"))==OK)
	assert(image.save_png(fixture.path_join("photo2.png"))==OK)
	assert(image.save_png(fixture.path_join(".hidden.png"))==OK)
	var exif:=PackedByteArray([255,216,255,225,0,34,69,120,105,102,0,0,73,73,42,0,8,0,0,0,1,0,18,1,3,0,1,0,0,0,6,0,0,0,0,0,0,0])
	exif.append_array(image.save_jpg_to_buffer(1.0).slice(2))
	var file:=FileAccess.open(fixture.path_join("sub/portrait.jpg"),FileAccess.WRITE)
	file.store_buffer(exif); file.close()
	file=FileAccess.open(fixture.path_join("broken.jpg"),FileAccess.WRITE)
	file.store_string("not an image"); file.close()
	var found:=Photos.scan(fixture)
	assert(found.entries.size()==3 and found.rejected.size()==1)
	assert(found.entries[0].relative=="photo2.png" and found.entries[1].relative=="photo10.png")
	assert(found.entries[2].width==2 and found.entries[2].height==4 and found.entries[2].orientation==6)
	var decoded:=Photos.decode(found.entries[2])
	assert(decoded!=null and decoded.get_size()==Vector2i(2,4) and decoded.has_mipmaps())
	assert(not Photos.header(image.save_webp_to_buffer(true)).is_empty(),"WebP header")
	var huge:=image.save_png_to_buffer()
	for i in range(16,24): huge[i]=255
	assert(Photos.header(huge).is_empty(),"Reject excessive dimensions before decode")
	assert(Photos.header(PackedByteArray([255,216,255,225,255,255])).is_empty(),"Truncated JPEG segment")
	print("PHOTO LIBRARY PASS: recursive/natural scan, corrupt/oversized rejection, JPEG EXIF headers, all eight orientation transforms, PNG/WebP and mipmapped decode")

func photo_folder_checks() -> String:
	var fixture := ProjectSettings.globalize_path(directory).path_join("install-%d" % Time.get_ticks_usec())
	var home := fixture.path_join("User")
	var personal := home.path_join("Museum of U")
	var install := fixture.path_join("Applications")
	assert(DirAccess.make_dir_recursive_absolute(install) == OK)
	assert(SettingsLoader.default_path(install.path_join("Museum of U.app/Contents/MacOS/Museum of U"), false, "").get_base_dir() == install)
	assert(SettingsLoader.default_path("C:/Games/Museum of U.exe", false, "").get_base_dir() == "C:/Games")
	assert(Folders.select_directory([], home, install) == personal)
	var portable := install.path_join("Photos")
	assert(DirAccess.make_dir_recursive_absolute(portable.path_join("My album")) == OK)
	var photo := portable.path_join("My album/original.png")
	var image := Image.create(3, 2, false, Image.FORMAT_RGB8)
	assert(image.save_png(photo) == OK)
	var original := FileAccess.get_sha256(photo)
	assert(DirAccess.dir_exists_absolute(Folders.select_directory([], home, install).path_join("My album")))
	assert(Folders.prepare(portable) == OK and not DirAccess.dir_exists_absolute(portable.path_join("Sample")))
	assert(FileAccess.get_sha256(photo) == original)

	# Exercise the title's first-run work before the visitor even starts a visit.
	var app = load("res://scenes/ui/application.tscn").instantiate()
	app.photos_path = personal
	app.preferences_path = fixture.path_join("preferences.json")
	app.auto_vr_pending = false
	root.add_child(app)
	assert(app.screen == "main" and app.photo_setup_task >= 0)
	var visit_scan := Thread.new()
	assert(visit_scan.start(Photos.prepare_and_scan.bind(personal)) == OK)
	while not WorkerThreadPool.is_task_completed(app.photo_setup_task) or visit_scan.is_alive(): await process_frame
	var first_visit: Dictionary = visit_scan.wait_to_finish()
	app.free()
	assert(Folders.select_directory([], home, install) == personal)
	for args in [["--photos", portable], ["--photos=" + portable]]:
		assert(Folders.select_directory(PackedStringArray(args), home, install) == portable)
	var samples := Photos.scan(Folders.SAMPLES)
	assert(not samples.entries.is_empty() and samples.rejected.is_empty())
	assert(first_visit.entries.size() == samples.entries.size() and first_visit.rejected.is_empty())
	for i in samples.entries.size():
		var entry: Dictionary = first_visit.entries[i]
		assert(entry.relative == "Sample/" + samples.entries[i].relative)
		assert(FileAccess.get_sha256(entry.path) == FileAccess.get_sha256(samples.entries[i].path))
	assert(Photos.decode(first_visit.entries[0]) != null)
	assert(DirAccess.get_directories_at(personal) == PackedStringArray(["Sample"]))

	# A failed installation can retry without replacing existing notes or private files.
	var empty := fixture.path_join("Empty")
	assert(DirAccess.make_dir_recursive_absolute(empty.path_join("Sample")) == OK)
	var note := FileAccess.open(empty.path_join("Sample/notes.txt"), FileAccess.WRITE)
	note.store_string("Visitor's album")
	note.close()
	var source := fixture.path_join("Small samples")
	assert(DirAccess.make_dir_absolute(source) == OK)
	assert(Folders.prepare(empty, source) == ERR_FILE_NOT_FOUND)
	assert(DirAccess.make_dir_absolute(source.path_join("Series")) == OK)
	assert(image.save_png(source.path_join("Series/example.png")) == OK)
	assert(Folders.prepare(empty, source) == OK and Folders.prepare(empty, source) == OK)
	assert(FileAccess.get_file_as_string(empty.path_join("Sample/notes.txt")) == "Visitor's album")
	assert(FileAccess.file_exists(empty.path_join("Sample 2/Series/example.png")))
	assert(Photos.scan(empty).entries.size() == 1)
	print("PHOTO FOLDERS PASS: home, portable, both overrides, title startup, ", samples.entries.size(), " byte-identical samples, personal albums and safe retry")
	return personal

func check_packed_samples(fixture: String) -> void:
	# Mount a small fixture to exercise FileAccess and DirAccess on a virtual pack.
	var mounted := "res://museum-photo-fixture"
	var pack_path := fixture.path_join("samples-fixture.pck")
	var original := Folders.SAMPLES.path_join(Folders.photo_paths(Folders.SAMPLES)[0])
	var relative := "Series/" + original.get_file()
	var pack := PCKPacker.new()
	assert(pack.pck_start(pack_path) == OK)
	assert(pack.add_file(mounted.path_join(relative), ProjectSettings.globalize_path(original)) == OK)
	assert(pack.flush() == OK)
	assert(ProjectSettings.load_resource_pack(pack_path, false))
	var album := fixture.path_join("From pack")
	assert(Folders.prepare(album, mounted) == OK)
	var expected := FileAccess.get_sha256(original)
	assert(expected.length() == 64 and FileAccess.get_sha256(mounted.path_join(relative)) == expected)
	assert(FileAccess.get_sha256(album.path_join("Sample").path_join(relative)) == expected)
	print("PACKED SAMPLES PASS: original bytes copied from a mounted Godot pack")

func ray(wing: Node3D, a: Vector3, b: Vector3) -> Dictionary:
	return actor.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(wing.to_global(a),wing.to_global(b),1,[actor.get_rid()]))

func route(wing: Node3D, points: Array) -> void:
	var capsule:=CapsuleShape3D.new(); capsule.radius=.38; capsule.height=1.8
	var space:=actor.get_world_3d().direct_space_state
	for i in range(points.size()-1):
		var a: Vector3=points[i]; var b: Vector3=points[i+1]
		var query:=PhysicsShapeQueryParameters3D.new(); query.shape=capsule; query.exclude=[actor.get_rid()]
		query.transform.origin=wing.to_global(a+Vector3.UP*.94)
		query.motion=wing.global_basis*(b-a)
		var fraction := space.cast_motion(query)[0]
		if fraction < .999:
			query.transform.origin += query.motion * minf(1.0,fraction+.012)
			query.motion = Vector3.ZERO
			for contact in space.intersect_shape(query):
				print("ROUTE CONTACT ",contact.collider.get_path()," near ",wing.to_local(query.transform.origin))
		assert(fraction>=.999,"Clear turning route: %s to %s (variant %s)"%[a,b,wing.get_meta("layout_variant")])
		for t in 10:
			var p:=a.lerp(b,float(t)/10)
			assert(not ray(wing,p+Vector3.UP*.2,p-Vector3.UP*.3).is_empty(),"Route floor continuity")

func check_root_contact(tree: Node3D, soil_height: float) -> void:
	var base_points: Array[Vector3] = []
	var root_space := tree.get_parent_node_3d().global_transform.affine_inverse()
	for mesh: MeshInstance3D in tree.find_children("*","MeshInstance3D",true,false):
		var transform := root_space * mesh.global_transform
		for surface in mesh.mesh.get_surface_count():
			for vertex: Vector3 in mesh.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]:
				var point := transform * vertex
				if point.y < soil_height+.56: base_points.append(point)
	assert(not base_points.is_empty())
	var center := Vector3.ZERO
	for point in base_points: center += point
	center /= base_points.size()
	var core_low := INF
	for point in base_points:
		if Vector2(point.x-center.x,point.z-center.z).length() < .18: core_low = minf(core_low,point.y)
	print("TREE_ROOT_CONTACT ",tree.get_meta("museum_asset_id",tree.name)," core=",core_low)
	assert(core_low <= soil_height, "The trunk core must enter the soil.")

func geometry_checks(wing: Node3D) -> void:
	assert(wing.find_children("*","Label3D",true,false).is_empty(),"No physical wall text remains")
	var geometry: RefCounted=wing.get_meta("geometry")
	for child in wing.get_children():
		if child.is_in_group("museum_court_trees"):
			check_root_contact(child, child.get_meta("soil_height"))
	var plan: RefCounted=wing.get_meta("plan")
	if plan.annex >= 0: service_exterior_checks(plan,geometry)
	var benches:=0; var exhibits:=0; var plants:=0; var accents:=0; var shadowed:=0
	for child in wing.get_children():
		if child.is_in_group("museum_accent_lights"):
			accents+=1
			if child.shadow_enabled: shadowed+=1
			assert(child.distance_fade_enabled and child.distance_fade_shadow<=18,"Local shadow cost is distance bounded")
			var pos: Vector3 = child.position
			var owner_id: int = plan.cells.get(Vector2i(floori(pos.x/3),floori(pos.z/3)),-1)
			assert(owner_id >= 0)
			for edge in plan.boundaries:
				if edge.room != owner_id: continue
				var along: float = pos[2-edge.axis]
				if along >= edge.start-.28 and along <= edge.end+.28:
					assert(absf(pos[edge.axis]-edge.value) >= .28,"Report 025: spotlight housing and stem clear the finished wall")
		if child.is_in_group("museum_benches"):
			benches+=1
			assert(child.get_meta("museum_asset_id") =="carved_bench")
			assert(child.scale.is_equal_approx(Vector3.ONE))
			var bounds: AABB=child.transform*AssetReview.visual_bounds(child)
			assert(absf(bounds.position.y)<.005)
		if child.is_in_group("museum_exhibits"):
			exhibits+=1
			var plinth: AABB=child.get_meta("plinth")
			var bounds: AABB=child.transform*AssetReview.visual_bounds(child)
			assert(absf(bounds.position.y-plinth.end.y)<.005,"Exhibit rests on its display surface")
			for mesh: MeshInstance3D in child.find_children("*","MeshInstance3D",true,false):
				var transform: Transform3D=wing.global_transform.affine_inverse()*mesh.global_transform
				for surface in mesh.mesh.get_surface_count():
					for vertex: Vector3 in mesh.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]:
						var p: Vector3=transform*vertex
						if p.y>bounds.position.y+.025: continue
						assert(p.x>=plinth.position.x-.01 and p.x<=plinth.end.x+.01 and p.z>=plinth.position.z-.01 and p.z<=plinth.end.z+.01,"Display base fits its pedestal: "+str(child.get_meta("museum_asset_id")))
			var front: Vector3=child.basis*Vector3(sin(child.get_meta("asset_front_yaw")),0,cos(child.get_meta("asset_front_yaw")))
			var toward: Vector3=child.get_meta("view_target")-child.position; toward.y=0
			assert(front.normalized().dot(toward.normalized())>=.707,"Sculpture faces the closest cardinal viewing direction")
			assert(absf(child.rotation.y-snappedf(child.rotation.y,PI/2))<.001,"Statue base aligns to 90-degree room axes")
		if child.has_meta("museum_asset_id"):
			assert(child.get_meta("museum_asset_id")!="decorative_vases","Slotted vase removed")
			if child.is_in_group("museum_plants"): plants+=1
	assert(benches==(7 if plan.annex >= 0 else 6) and exhibits>=15 and plants>=15,"Furnished room density")
	var expected_accents := 10 if plan.variant>=3 else 9
	if plan.annex >= 0: expected_accents += 2
	assert(accents==expected_accents and shadowed==(5 if GameSettings.value("lighting.shadows_enabled") else 0),"Accent lights honor the shadow quality switch")
	circulation_checks(wing)
	var planes: Dictionary={}
	for face in geometry.exposed:
		var key: String="%d:%.4f"%[face.axis,face.value]
		if not planes.has(key): planes[key]=[]
		for other in planes[key]:
			for intersection in Geometry2D.intersect_polygons(PackedVector2Array(face.polygon),PackedVector2Array(other.polygon)):
				assert(Geometry.area(Array(intersection))<.0002,"Overlapping exposed faces at %s: %s with %s, intersection %s" % [key,face.polygon,other.polygon,intersection])
		planes[key].append(face)
	for room_data in plan.rooms:
		var sky: Rect2=room_data.sky; var center:=sky.get_center(); var h: float=room_data.height
		if sky.has_area(): assert(ray(wing,Vector3(center.x,h-.5,center.y),Vector3(center.x,h+2,center.y)).is_empty(),"Open skylight")
		if sky.has_area():
			var rib_z := sky.position.y + .375
			var foot := sky.size.x * .5 + .14
			for x in [center.x, center.x - foot + .03, center.x + foot - .03]:
				for side in [-1.0, 1.0]:
					var low := Vector3(x, h + .26, rib_z)
					var high := Vector3(x, h + 2.4, rib_z)
					var hit := ray(wing, low if side > 0 else high, high if side > 0 else low)
					assert(not hit.is_empty(), "The lantern crown and both spring points close from either side")
			for sign_x in [-1.0, 1.0]:
				var seat := Vector3(center.x + sign_x * foot, h + .49, rib_z)
				var covered := false
				for face in geometry.exposed:
					if face.axis == 0 and absf(face.value-seat.x) < .0001:
						if Geometry2D.is_point_in_polygon(Vector2(seat.y, seat.z), PackedVector2Array(face.polygon)):
							covered = true
				assert(not covered, "Each rib seats in an open socket without a buried bronze face")
		for sx in ([-1,1] if sky.has_area() else []):
			for sz in [-1,1]:
				var corner:=Vector2(sky.position.x if sx<0 else sky.end.x,sky.position.y if sz<0 else sky.end.y)
				for side in [-1,1]:
					for inside in [false,true]:
						var p: Vector2=corner-Vector2(sx,sz)*1.5*(.6 if inside else .1)
						assert(ray(wing,Vector3(p.x,h+.125-side,p.y),Vector3(p.x,h+.125+side,p.y)).is_empty()==inside,"Rounded roof closure from both sides")
		# Each footprint is floored and roofed beyond the actual opening.
		for rect: Rect2 in room_data.rects:
			var p:=rect.position+Vector2(.4,.4)
			assert(not ray(wing,Vector3(p.x,.2,p.y),Vector3(p.x,-.3,p.y)).is_empty())
			if not sky.has_point(p): assert(not ray(wing,Vector3(p.x,h-.5,p.y),Vector3(p.x,h+.5,p.y)).is_empty(),"Stepped roof closure")
	for portal in plan.portals:
		var normal:=Vector3.RIGHT if portal.turn else Vector3.BACK
		var along:=Vector3.BACK if portal.turn else Vector3.RIGHT
		for side in [-1,1]:
			for y in [1.6,3.75]: assert(ray(wing,portal.at+Vector3.UP*y-normal*side,portal.at+Vector3.UP*y+normal*side).is_empty(),"Arch clearance")
			assert(not ray(wing,portal.at+Vector3.UP*4.1-normal*side,portal.at+Vector3.UP*4.1+normal*side).is_empty(),"Arch spandrel closure")
			assert(not ray(wing,portal.at+along*1.65+Vector3.UP*1.6-normal*side,portal.at+along*1.65+Vector3.UP*1.6+normal*side).is_empty(),"Jamb closure")
	for opening in plan.windows:
		var normal: Vector3 = opening.inward.abs()
		var along := Vector3(normal.z,0,normal.x)
		for side in [-1,1]:
			for offset in [Vector3.UP*2 + along*.4, Vector3.UP*opening.bottom + along*(opening.width*.5-.12),
					Vector3.UP*(opening.top-.05), Vector3.UP*(opening.top-1.05) + along*.3]:
				var at: Vector3 = opening.at + offset
				assert(not ray(wing,at+normal*side,at-normal*side).is_empty(),"Window closure from side %d at %s in %s" % [side,at,opening.at])
	# Trim stays inside the room whose ceiling/base it follows, including 6/9 m transitions.
	for solid in geometry.solids:
		if not solid.has("trim_room"): continue
		var bounds: AABB=solid.bounds
		for x in [bounds.position.x+.001,bounds.end.x-.001]:
			for z in [bounds.position.z+.001,bounds.end.z-.001]:
				assert(plan.cells.get(Vector2i(floori(x/3),floori(z/3)),-1)==solid.trim_room,"Trim must not protrude through a corner into another room")
	for edge in plan.boundaries:
		for value in [edge.start,edge.end]:
			var sign_along:=-1 if value==edge.start else 1
			var along:=Vector3.BACK if edge.axis==0 else Vector3.RIGHT
			var corner:=Vector3(edge.value,0,value) if edge.axis==0 else Vector3(value,0,edge.value)
			var probe: Vector3=corner+along*sign_along*.3+Vector3(edge.inward)*.3
			var concave: bool=plan.cells.get(Vector2i(floori(probe.x/3),floori(probe.z/3)),-1)==edge.room
			for tier in [[.09,.15],[.25,.11],[.355,.08]]:
				var inset: float=.1+tier[1]/2
				var sample: Vector3=corner+Vector3(edge.inward)*inset+along*sign_along*inset*(1 if concave else -1)
				sample.y=plan.rooms[edge.room].height-tier[0]
				var covered:=false
				for solid in geometry.solids:
					if solid.get("trim_room",-1)==edge.room and solid.bounds.has_point(sample): covered=true
				assert(covered,"Every cornice tier joins at convex and concave room corners")
	for arch in geometry.arches:
		assert(arch.surround.albedo_color.get_luminance()<.4,"Arch outline has contrast without a flashlight")
		var axis:=2 if arch.turn else 0
		for face in geometry.exposed:
			if face.axis!=axis or absf(absf(face.value-arch.at[axis])-arch.width/2)>.001: continue
			var center:=Vector2.ZERO
			for point: Vector2 in face.polygon: center+=point
			center/=face.polygon.size()
			var at:=Vector3.ZERO; at[axis]=face.value; at[(axis+1)%3]=center.x; at[(axis+2)%3]=center.y
			if at.y>.1 and at.y<arch.spring-.1 and absf(at[2-axis]-arch.at[2-axis])<.18:
				assert(face.material==arch.surround,"Stone continues through each jamb without an old plaster stripe")
	var slots: Array=wing.get_meta("photo_slots")
	assert(slots.size()==Builder.ORIGINAL_CAPACITY+(Builder.ANNEX_CAPACITY if plan.annex >= 0 else 0))
	var interior:=0
	for i in slots.size():
		var slot: Dictionary=slots[i]; var normal:=Vector3(sin(slot.yaw),0,cos(slot.yaw))
		if slot.partition: interior+=1
		assert(is_equal_approx(slot.at.y,1.75),"All photos occupy a single eye-level row")
		var tangent:=Vector3(normal.z,0,-normal.x)
		var center: float=slot.at.z if absf(normal.x)>.5 else slot.at.x
		assert(center-(slot.max_width+Builder.FRAME_BORDER)/2>=slot.span.x+slot.margin-.001 and center+(slot.max_width+Builder.FRAME_BORDER)/2<=slot.span.y-slot.margin+.001,"Full frame fits with wall/partition/opening margins")
		for offset in [-1,0,1]:
			var back: Vector3=slot.at+tangent*offset*(slot.max_width+Builder.FRAME_BORDER)/2+normal*.015
			var hit:=ray(wing,back+normal*.02,back-normal*.03)
			assert(not hit.is_empty() and hit.position.distance_to(wing.to_global(back))<.002,"Frame back rests flush against its supporting wall")
		var eye: Vector3=slot.at+normal*2.4; eye.y=1.6
		route(wing,[Vector3(eye.x-.12,0,eye.z),Vector3(eye.x+.12,0,eye.z)])
		for y in [.875,1.75,2.625]:
			for side in [-1,0,1]:
				var target: Vector3=Vector3(slot.at.x,y,slot.at.z)+normal*.12+tangent*side*slot.max_width/2
				assert(ray(wing,eye,target).is_empty(),"Unobstructed picture view, including lower corners: %s"%slot.at)
		for ratio in [.25,1.0,4.0]:
			var sample:=Builder.frame(wing,{"width":ratio*100,"height":100,"title":"No visible caption"},i)
			var size: Vector2=sample.get_meta("image_size")
			assert(size.x<=slot.max_width+.001 and size.y<=1.75+.001 and is_equal_approx(size.x/size.y,ratio),"Portrait/square/panorama fit their allotted wall area")
			assert(sample.find_children("*","Label3D",true,false).is_empty(),"Photos have no text labels")
			sample.free()
		for j in range(i+1,slots.size()):
			var other: Dictionary=slots[j]
			if absf(slot.yaw-other.yaw)<.01:
				var delta: Vector3=slot.at-other.at
				if absf(delta.dot(normal))<.01:
					assert(absf(delta.dot(tangent))>=(slot.max_width+other.max_width)/2+Builder.FRAME_BORDER+.39,"Adjacent frame rails retain visible separation")
	assert(interior==8,"Both sides of two central gallery walls carry art")
	for room_id in 4:
		var directions: Dictionary={}; var count:=0
		for slot in slots:
			if slot.room!=room_id: continue
			count+=1
			if not slot.partition: directions[roundi(slot.yaw/(PI/2))]=true
		if room_id in [0,3]:
			assert(count==Builder.ORIGINAL_CAPACITY/2 and directions.size()>=3,"Pictures cover gallery walls in multiple directions")
		else: assert(count==0,"Sculpture hall and garden lounge remain free of pictures")
	if plan.annex >= 0:
		var annex_slots = slots.filter(func(slot): return slot.room == 7)
		assert(annex_slots.size() == Builder.ANNEX_CAPACITY)
		var main_room := annex_slots.filter(func(slot): return slot.at.x >= 12)
		assert(main_room.size() >= 4,"At least half the new collection hangs inside the exhibition room")
		for slot in annex_slots:
			var normal := Vector3(sin(slot.yaw),0,cos(slot.yaw))
			var tangent := Vector3(normal.z,0,-normal.x).abs()
			var frame_size: Vector3 = tangent*(slot.max_width+Builder.FRAME_BORDER) + Vector3.UP*(1.75+Builder.FRAME_BORDER) + normal.abs()*.08
			var frame_space := AABB(Vector3(slot.at)+normal*.055-frame_size*.5,frame_size)
			for solid in geometry.solids:
				if solid.get("trim_room",-1)==7:
					assert(not frame_space.intersects(solid.bounds),"Exhibition wall rails clear the largest possible framed print")
		# The wall dividing Storage from Preparation ends behind the tiled plant wall.
		for z in [29.96,30.04]:
			var tiled := false
			for face in geometry.exposed:
				if face.axis != 0 or face.direction < 0 or absf(face.value-plan.service_anchor-12.10)>.001: continue
				if Geometry2D.is_point_in_polygon(Vector2(1.56,z),PackedVector2Array(face.polygon)):
					tiled = face.material is ShaderMaterial and face.material.shader==preload("res://assets/shaders/museum_service_tile.gdshader")
					break
			assert(tiled,"No exposed plaster end cap interrupts the tiled plant-room wall")
		storage_print_checks(wing)
	assert(not ray(wing,Vector3(0,1.6,5),Vector3(0,1.6,40)).is_empty(),"The wing cannot be traversed in a straight line")
	route(wing,[Vector3(0,0,5),Vector3(0,0,10.5),Vector3(-8,0,10.5),Vector3(-11,0,11),Vector3(-15,0,11),Vector3(-16.5,0,14),Vector3(-16.5,0,22),Vector3(-11,0,23),Vector3(-11,0,31.5),Vector3(0,0,31.5),Vector3(-2.5,0,33),Vector3(-2.5,0,38),Vector3(0,0,39),Vector3(0,0,41.5)])
	# Both sides of the central tree remain usable, independent of the through route.
	route(wing,[Vector3(-11,0,24),Vector3(-18,0,24),Vector3(-18,0,34),Vector3(-11,0,34),Vector3(-11,0,24)])
	print("MUSEUM PLAN PASS: variant %d reversed=%s; turning routes, 28 single-row gallery frames, 8 double-sided-wall frames, sculpture facing/density, roof/window/arch closure and exposed faces"%[plan.variant,wing.get_meta("reversed")])

func footprint(bounds: AABB) -> Rect2:
	return Rect2(Vector2(bounds.position.x,bounds.position.z),Vector2(bounds.size.x,bounds.size.z))

func storage_print_checks(wing: Node3D) -> void:
	var stored_count := 0
	for holder in wing.get_children():
		if not holder.has_meta("stored_size"): continue
		var size: Vector2 = holder.get_meta("stored_size")
		var top: Vector3 = holder.transform*Vector3(0,size.y*.5,.015)
		var foot: Vector3 = holder.transform*Vector3(0,-size.y*.5,.015)
		assert(absf(top.z-30.1)<.001 and absf(foot.y)<.001 and foot.z>top.z+.22,"Stored art rests on its lower rail and leans against the wall")
		var low: Vector3 = foot.lerp(top,.235/top.y)
		assert(low.z >= 30.18,"Leaning frames clear the projecting baseboard")
		assert(wing.get_meta("plan").room_at(foot)=="Storage")
		var bounds: AABB = holder.transform*AABB(Vector3(-size.x*.5,-size.y*.5,.015),Vector3(size.x,size.y,.08))
		for furniture in wing.get_children():
			if not furniture.has_meta("museum_asset_id") or furniture.position.y>.1: continue
			assert(not bounds.grow(.12).intersects(furniture.transform*AssetReview.visual_bounds(furniture)),"Stored pictures have their own clear bay")
		var original: int = Builder.STORAGE_PHOTOS[stored_count]
		var print_node: Node3D = wing.get_node("Photo_%d"%original)
		assert(print_node.get_meta("photo_index")==holder.get_meta("photo_index"),"Stored copies share their collection entry")
		var source: Dictionary = manager.library.entries[holder.get_meta("photo_index")]
		var image_size: Vector2 = holder.get_meta("image_size")
		assert(is_equal_approx(image_size.aspect(),float(source.width)/source.height),"Storage mats preserve the entire photograph")
		stored_count += 1
	assert(stored_count == 2)

func circulation_checks(wing: Node3D) -> void:
	var plan: RefCounted=wing.get_meta("plan")
	var obstacles: Array[Dictionary]=[]
	for model in wing.get_children():
		if not model.has_meta("museum_asset_id") or model.is_in_group("museum_court_trees"): continue
		var bounds: AABB=model.transform*AssetReview.visual_bounds(model)
		if model.has_meta("plinth"): bounds=bounds.merge(model.get_meta("plinth"))
		obstacles.append({"model":model,"bounds":bounds})
		if model.position.y<.1:
			for x in [bounds.position.x+.01,bounds.end.x-.01]:
				for z in [bounds.position.z+.01,bounds.end.z-.01]:
					assert(plan.cells.has(Vector2i(floori(x/3),floori(z/3))),"Furnishing footprint remains inside every room plan: %s at %s, corner %s"%[model.get_meta("museum_asset_id"),model.position,Vector2(x,z)])
		var room_id: int=plan.cells.get(Vector2i(floori(model.position.x/3),floori(model.position.z/3)),-1)
		if room_id==1: assert(model.is_in_group("museum_exhibits"),"Sculpture-only room")
		if room_id==2: assert(model.is_in_group("museum_benches") or model.is_in_group("museum_plants"),"Garden lounge contains only seating and plants")
	for item in obstacles:
		var model: Node3D=item.model
		if model.get_meta("museum_asset_id") == "utility_ladder":
			for other in obstacles:
				if other.model == model or other.model.position.y>.1: continue
				assert(not item.bounds.grow(.23).intersects(other.bounds),"Report 026: the deployed ladder clears the shelves and adjacent floor furnishings")
		if model.is_in_group("museum_exhibits"):
			var display_ring:=footprint(item.bounds).grow(.60)
			route(wing,[Vector3(display_ring.position.x,0,display_ring.position.y),Vector3(display_ring.end.x,0,display_ring.position.y),Vector3(display_ring.end.x,0,display_ring.end.y),Vector3(display_ring.position.x,0,display_ring.end.y),Vector3(display_ring.position.x,0,display_ring.position.y)])
		if not model.is_in_group("museum_benches"): continue
		var rect:=footprint(item.bounds)
		for other in obstacles:
			if other.model==model: continue
			var other_rect:=footprint(other.bounds)
			var dx:=maxf(0,maxf(rect.position.x-other_rect.end.x,other_rect.position.x-rect.end.x))
			var dz:=maxf(0,maxf(rect.position.y-other_rect.end.y,other_rect.position.y-rect.end.y))
			assert(Vector2(dx,dz).length()>=1.25,"Bench needs 1.25 m clearance from %s at %s (bench %s, gap %.3f)"%[other.model.get_meta("museum_asset_id"),other.model.position,model.position,Vector2(dx,dz).length()])
		var ring:=rect.grow(.65)
		var points: Array=[]
		for p in [ring.position,Vector2(ring.end.x,ring.position.y),ring.end,Vector2(ring.position.x,ring.end.y),ring.position]: points.append(Vector3(p.x,0,p.y))
		route(wing,points)
		var toward: Vector3=model.get_meta("view_target")-model.position; toward.y=0
		assert(model.basis.z.normalized().dot(toward.normalized())>.86,"Bench faces its display or tree")
		assert(not str(model.get_meta("view_subject")).is_empty())
		var eye: Vector3=model.position+Vector3.UP*1.4
		var target: Vector3=model.get_meta("view_target")
		var hit:=ray(wing,eye,target.lerp(eye,.2))
		assert(hit.is_empty(),"Bench view cannot terminate at a blank wall or unrelated prop")
	for bounds: AABB in wing.get_meta("partitions"):
		# Visitor passes at either end and stands on both viewing sides.
		var rect:=footprint(bounds).grow(.70)
		route(wing,[Vector3(rect.position.x,0,rect.position.y),Vector3(rect.end.x,0,rect.position.y),Vector3(rect.end.x,0,rect.end.y),Vector3(rect.position.x,0,rect.end.y),Vector3(rect.position.x,0,rect.position.y)])
	print("MUSEUM CIRCULATION PASS: six seats, 1.25 m furnishing gaps, walkable seat/partition perimeters and meaningful views")

func service_checks(wing: Node3D) -> void:
	var plan: RefCounted=wing.get_meta("plan")
	var x: float=plan.service_anchor
	var entry: Vector3=plan.service_doors[0].at
	actor.position=wing.to_global(Vector3(0,.04,5))
	var doors: Array=[]
	for child in wing.get_children():
		if child.is_in_group("interactive_doors"): doors.append(child)
	assert(doors.size()==(7 if plan.annex >= 0 else 3),"Service door count follows the active layout")
	for door in doors:
		for side in [-1,1]:
			for jamb in [-1,1]:
				var sample: Vector3=door.transform*Vector3(jamb*(Builder.DOOR_HALF_WIDTH+.01),.1,side*.14)
				var covered:=false
				for solid in wing.get_meta("geometry").solids:
					if solid.has("trim_room") and solid.bounds.has_point(sample): covered=true
				assert(covered,"Baseboard reaches each door frame on both accessible sides")
		assert(door.animation!=null and door.duration>.5,"Authored hinge and handle animation retained")
		for side in [-1,1]:
			for offset in [-.58,.58]:
				var from: Vector3=wing.to_local(door.to_global(Vector3(offset,1.5,side*.7)))
				var to: Vector3=wing.to_local(door.to_global(Vector3(offset,1.5,-side*.7)))
				assert(not ray(wing,from,to).is_empty(),"Door jamb closes against gallery/back-hall walls")
			assert(not ray(wing,wing.to_local(door.to_global(Vector3(0,2.55,side*.7))),wing.to_local(door.to_global(Vector3(0,2.55,-side*.7)))).is_empty(),"Door lintel closes from both sides")
		door.interact()
	for frame in 65: await physics_frame
	for door in doors: assert(door.target_open and not door.moving,"All service doors open")
	route(wing,[entry-Vector3.RIGHT,entry+Vector3.RIGHT*1.5,Vector3(x+1.5,0,37.5),Vector3(x+1.5,0,34.5),Vector3(x+5,0,34.5),Vector3(x+1.5,0,34.5),Vector3(x+1.5,0,25.5),Vector3(x+5,0,25.5),Vector3(x+1.5,0,25.5),Vector3(x+1.5,0,37.5),entry-Vector3.RIGHT])
	if plan.annex >= 0:
		var aisle := 24.5 if plan.annex == 1 else 21.35
		route(wing,[Vector3(-8.5,0,19.5),Vector3(-4,0,19.5),Vector3(aisle,0,19.5),
			Vector3(aisle,0,10.5),Vector3(aisle,0,19.5),Vector3(x+1.5,0,19.5),
			Vector3(x+1.5,0,25.5),Vector3(x+5.0,0,25.5)])
		route(wing,[Vector3(x+5.0,0,25.5),Vector3(x+5.0,0,26.95),Vector3(x+9.1,0,26.95),
			Vector3(x+10.35,0,25.5),Vector3(x+13.1,0,25.5),Vector3(x+19.15,0,25.5),
			Vector3(x+19.15,0,28.5),Vector3(x+22.35,0,28.5),Vector3(x+22.35,0,34.5),
			Vector3(x+10.1,0,34.5)])
		assert(plan.room_at(Vector3(x+16,0,26))=="Plant Room" and plan.room_at(Vector3(x+22.5,0,32))=="Pipe Passage")
		assert(not ray(wing,Vector3(x+17.35,1.86,29.7),Vector3(x+17.35,1.86,31.4)).is_empty(),"Tank has a solid vessel matching its visible body")
		for y in [.74,1.26,1.78]:
			assert(not ray(wing,Vector3(x+23.15,y,30.5),Vector3(x+23.73,y,30.5)).is_empty(),"All three pipe runs stop the player inside the service rack")
	for room_id in [5,6]:
		var area:=0.0
		for rect: Rect2 in plan.rooms[room_id].rects: area+=rect.get_area()
		assert(area>=72,"Service rooms have ample working and storage space")
	for point in [Vector3(x+1.5,0,24.5),Vector3(x+11,0,31),Vector3(x+4,0,21.5)]:
		assert(not ray(wing,point+Vector3.UP*.1,point-Vector3.UP*.3).is_empty(),"Backstage floor continuity")
		assert(not ray(wing,point+Vector3.UP*2.9,point+Vector3.UP*3.3).is_empty(),"Backstage ceiling closure")
	if DisplayServer.get_name()!="headless" and OS.get_environment("MUSEUM_OVERVIEWS_ONLY")!="1": await service_captures(wing,doors,"open")
	for door in doors: door.interact()
	for frame in 65: await physics_frame
	for door in doors: assert(not door.target_open and not door.moving)
	if DisplayServer.get_name()!="headless" and OS.get_environment("MUSEUM_OVERVIEWS_ONLY")!="1": await service_captures(wing,doors,"closed")
	print("MUSEUM SERVICE PASS: animated doors, both-side jamb/lintel closure, backstage round-trip and floor/ceiling continuity")

func service_captures(wing: Node3D, doors: Array, state: String) -> void:
	root.size=Vector2i(1440,960); actor.get_node("UI").hide()
	var camera:=Camera3D.new(); camera.near=.05; camera.fov=65
	world.add_child(camera); camera.make_current()
	for i in doors.size():
		for side in [-1,1]:
			for shift in [0.0,.16]:
				var full:=OS.get_environment("MUSEUM_SERVICE_DETAILS_ONLY")=="1"
				camera.position=doors[i].to_global(Vector3(.7+shift,1.45 if full else 1.7,side*(2.1 if full else 1.5)))
				camera.look_at(doors[i].to_global(Vector3(.1,1.2 if full else 1.7,0)))
				for frame in 6: await process_frame
				RenderingServer.force_draw(false)
				assert(root.get_texture().get_image().save_png(directory.path_join("service-%d-%s-%s-%d-%d-%.2f.png"%[wing.get_meta("layout_variant"),str(wing.get_meta("reversed")),state,i,side,shift]))==OK)
	camera.free()

func wait_for_art() -> void:
	var deadline:=Time.get_ticks_msec()+20000
	while manager.library.textures.size()<manager.library.wanted.size():
		assert(Time.get_ticks_msec()<deadline,"Photo decode deadline")
		await create_timer(.01).timeout

func check_music(tracks: Array[AudioStreamMP3], custom := false) -> void:
	var player: AudioStreamPlayer = world.get_node("Music")
	assert(player.playing)
	assert(is_equal_approx(player.pitch_scale,.95))
	assert(player.bus == &"Settings_music" and is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(player.bus)),-13.9794))
	paused = true
	for i in tracks.size() + 1:
		var track := player.stream as AudioStreamMP3
		var expected := tracks[i % tracks.size()]
		assert(track != null and not track.loop and track.get_length() > 1.0)
		if custom:
			assert(track.resource_path.is_empty() and track.data == expected.data, "Play the external MP3 in filename order")
		else:
			assert(track == expected, "Play the bundled MP3 in soundtrack order")
		if i == tracks.size(): break
		player.seek(track.get_length()-.25)
		assert(player.get_playback_position() > track.get_length()-1,"Mixer reached the end of the actual file")
		var deadline := Time.get_ticks_msec()+3500
		while Time.get_ticks_msec()<deadline:
			await process_frame
			if player.playing and player.get_playback_position()<1.0: break
		assert(player.playing and player.get_playback_position()<1.0,"End of track advances and the playlist wraps during pause")
	paused = false
	print("MUSEUM MUSIC PASS: %s, %d tracks, transitions and wrap while paused, 0.95x and independent 20%% music bus" % ["external" if custom else "bundled", tracks.size()])

func check_custom_music(base: String, tracks: Array[AudioStreamMP3]) -> void:
	for folder in ["Music", "music"]:
		var library := base.path_join("playlist-" + ("upper" if folder == "Music" else "lower"))
		var music_dir := library.path_join(folder)
		assert(DirAccess.make_dir_recursive_absolute(music_dir) == OK)
		var expected: Array[AudioStreamMP3] = [tracks[1]]
		assert(FileAccess.open(music_dir.path_join("song2.MP3"), FileAccess.WRITE).store_buffer(tracks[1].data))
		if folder == "Music":
			assert(FileAccess.open(music_dir.path_join("song10.mp3"), FileAccess.WRITE).store_buffer(tracks[0].data))
			expected.append(tracks[0])
		world = load("res://scenes/museum/museum.tscn").instantiate()
		world.get_node("ChunkManager").photo_directory_override = library
		root.add_child(world)
		world.get_node("Player").set_physics_process(false)
		await check_music(expected, true)
		world.get_node("Music").stop()
		world.free()
		await create_timer(.25).timeout

func vr_checks() -> void:
	actor.position=Vector3(-4,.04,10.5)
	var rig:=SourceRig.new()
	rig.player=actor; actor.add_child(rig); rig.configure_player()
	actor.vr=rig; rig.camera.position.y=1.65; rig.rotation.y=PI/2
	rig.tick_controls(true,0,0)
	for frame in 110:
		await physics_frame
		rig.update_physical_body()
		rig.walk(Vector2(0,1),1.0/60)
		assert(not rig.lean_blocked,"Museum arch must not block the tracked head")
	assert(actor.position.x < -6.5 and actor.is_on_floor(),"Synthetic VR body crosses arched threshold")
	assert(absf(rig.camera.global_position.y-actor.position.y-1.65)<.02)
	actor.position.z+=Builder.STRIDE*5; rig.global_position.z+=Builder.STRIDE*5
	var head_before: Vector3=rig.camera.global_position-actor.global_position
	var logical_before: Vector2i=manager.world_to_chunk_coords(actor.position)
	manager.rebase_if_needed()
	assert(manager.origin_wing==5 and manager.world_to_chunk_coords(actor.position)==logical_before)
	assert((rig.camera.global_position-actor.global_position).is_equal_approx(head_before),"Floating origin retains tracked head offset")
	# Return the test world to its initial origin without changing door identities.
	actor.position.z-=Builder.STRIDE*5; rig.global_position.z-=Builder.STRIDE*5
	manager.rebase_if_needed()
	assert(manager.origin_wing==0)
	rig.restore_desktop()
	await process_frame
	assert(actor.vr==null and actor.camera==actor.get_node("Neck/Camera3D"))
	actor.position=Vector3(0,.04,5)
	print("MUSEUM VR PASS: shared rig/player integration, arched threshold, retained tracked height and desktop restoration; synthetic poses only")

func wing_join_checks() -> void:
	var wing: Node3D=manager._active_chunks[Vector2i(0,400)]
	route(wing,[Vector3(0,0,39),Vector3(0,0,45)])
	print("MUSEUM WING JOIN PASS: alternating wings share a clear arched threshold")

func report_25_26_views(wing: Node3D) -> void:
	root.size = Vector2i(1280, 720)
	actor.get_node("UI").hide()
	var camera := Camera3D.new()
	camera.fov = 75
	world.add_child(camera)
	camera.make_current()
	for door in wing.get_children():
		if door.is_in_group("interactive_doors") and door.state_key.ends_with(":store"): door.interact()
	for frame in 65: await physics_frame
	# Original player camera poses, captured on the same seed in the first wing.
	for pose in [[25,Vector3(-16.964588,1.600941,13.360694),.704202,1.479535],
			[26,Vector3(17.816242,1.600941,35.065437),-.161007,2.381403]]:
		camera.rotation = Vector3(pose[2],pose[3],0)
		for shift in [0.0,.16]:
			camera.position = pose[1] + camera.basis.x * shift
			for frame in 4: await process_frame
			RenderingServer.force_draw(false)
			assert(root.get_texture().get_image().save_jpg(directory.path_join("report-%d-%.2f.jpg" % [pose[0],shift]),.96) == OK)
	camera.free()
	print("MUSEUM REPORT VIEWS: source camera poses 025 and 026, with lateral translations")

func join_faces(geometry: RefCounted, seam: float, mirror: bool) -> Dictionary:
	var planes := {}
	for face in geometry.exposed:
		# In the neighbor's local frame both X and Z reverse about the join.
		var axis: int = face.axis
		var value: float = face.value
		var poly := PackedVector2Array()
		var min_z := INF
		var max_z := -INF
		for uv: Vector2 in face.polygon:
			var point := Vector3.ZERO
			point[axis] = face.value
			point[(axis+1)%3] = uv.x
			point[(axis+2)%3] = uv.y
			if mirror:
				point.x = -point.x
				point.z = 2*seam-point.z
			min_z = minf(min_z,point.z)
			max_z = maxf(max_z,point.z)
			value = point[axis]
			poly.append(Vector2(point[(axis+1)%3],point[(axis+2)%3]))
		if min_z > seam+.20 or max_z < seam-.20: continue
		var key := Vector2i(axis,roundi(value*10000))
		if not planes.has(key): planes[key] = []
		planes[key].append(poly)
	return planes

func streamed_join_checks(first: Node3D, next: Node3D) -> void:
	var seam := 0.0 if first.get_meta("reversed") else Builder.STRIDE
	var near_geo: RefCounted = first.get_meta("geometry")
	var far_geo: RefCounted = next.get_meta("geometry")
	var near_planes := join_faces(near_geo,seam,false)
	var far_planes := join_faces(far_geo,seam,true)
	for key in near_planes:
		for a: PackedVector2Array in near_planes[key]:
			for b: PackedVector2Array in far_planes.get(key,[]):
				for overlap in Geometry2D.intersect_polygons(a,b):
					assert(Geometry.area(Array(overlap))<.0002,"Cross-wing coplanar faces: plane %s, overlap %s"%[key,overlap])
	for g in [near_geo,far_geo]:
		for solid in g.solids:
			var b: AABB = solid.bounds
			if seam == 0:
				assert(b.position.z >= -.0001,"Wall ends stay inside their wing")
			else: assert(b.end.z <= seam+.0001,"Wall ends stay inside their wing")
	for wing in [first,next]:
		for child in wing.get_children():
			if child is MeshInstance3D and child.mesh is ArrayMesh:
				var bounds: AABB = child.transform*child.get_aabb()
				if seam == 0:
					assert(bounds.position.z >= -.0001,"Rendered arch and trim end at the shared plane")
				else: assert(bounds.end.z <= seam+.0001,"Rendered arch and trim end at the shared plane")
		if seam == Builder.STRIDE and wing.get_meta("plan").variant == 3:
			check_reported_wall_finish(wing.get_meta("geometry"), -8.97, Color("717c6a"))
			check_reported_wall_finish(wing.get_meta("geometry"), 8.35, Color("d9d2bf"))
			var parapet := Vector3(-8.97,7.4,seam)
			assert(not ray(wing,parapet+Vector3.BACK,parapet-Vector3.BACK).is_empty(),"The taller garden wall closes above its neighbor's roof")
	var threshold := Vector3(0,0,seam)
	route(first,[threshold-Vector3.BACK*1.8,threshold+Vector3.BACK*1.8])
	for side in [-1,1]:
		var normal: Vector3 = Vector3.BACK*side
		for sample in [Vector3(1.53,1.4,seam),Vector3(0,4.15,seam)]:
			assert(not ray(first,sample+normal*.7,sample-normal*.7).is_empty(),"Both halves of the jamb and crown close")
	print("MUSEUM SHARED WALL PASS: ",first.name," / ",next.name," share continuous floors, distinct wall faces and an open passage")

func service_exterior_checks(plan: RefCounted, geometry: RefCounted) -> void:
	const PLASTER = preload("res://assets/shaders/museum_plaster.gdshader")
	const TILES = preload("res://assets/shaders/museum_service_tile.gdshader")
	for face in geometry.exposed:
		if face.axis == 1 or not face.material is ShaderMaterial or face.material.shader != TILES: continue
		var center := Vector2.ZERO
		for point: Vector2 in face.polygon: center += point
		center /= face.polygon.size()
		var probe := Vector3.ZERO
		probe[face.axis] = face.value + face.direction*.025
		probe[(face.axis+1)%3] = center.x
		probe[(face.axis+2)%3] = center.y
		var room: int = plan.room_id_at(probe)
		assert(room >= 0 and probe.y <= plan.rooms[room].height+.001,"A tiled face points outdoors at %s" % probe)
	for edge in plan.walls:
		if edge.room not in [8,9] or edge.neighbor >= 0: continue
		var axis: int = edge.axis
		for side in [-1.0,1.0]:
			var normal: Vector3 = edge.inward*side
			var plane: float = edge.value+.1*normal[axis]
			for h: float in [.74,2.1,edge.height-.63]:
				var at := Vector3(0,h,0)
				at[2-axis] = (edge.start+edge.end)*.5+.035
				var matches := 0
				for face in geometry.exposed:
					if face.axis!=axis or face.direction!=normal[axis] or absf(face.value-plane)>.001: continue
					var uv := Vector2(at[(axis+1)%3],at[(axis+2)%3])
					if not Geometry2D.is_point_in_polygon(uv,PackedVector2Array(face.polygon)): continue
					assert(face.material is ShaderMaterial and face.material.shader == (PLASTER if side<0 else TILES),"Service interior and exterior finishes at %s" % at)
					if side<0:
						assert(face.material.get_shader_parameter("plaster_color").is_equal_approx(Color("d9d2bf")))
					matches += 1
				assert(matches==1,"One exposed wall surface on each side of the service shell")

func check_reported_wall_finish(geometry: RefCounted, x: float, expected: Color) -> void:
	for face in geometry.exposed:
		if face.axis != 2 or face.direction != -1 or absf(face.value - (Builder.STRIDE-.1)) > .0001: continue
		if not Geometry2D.is_point_in_polygon(Vector2(x,3),PackedVector2Array(face.polygon)): continue
		assert(face.material is ShaderMaterial and face.material.get_shader_parameter("plaster_color").is_equal_approx(expected),"Reported wall carries the occupied room's plaster at x=%s"%x)
		return
	assert(false,"Missing plaster at the reported wall position x=%s"%x)

func reported_wing_join_views() -> void:
	assert(manager.world_seed == -1166061396)
	manager._last_player_chunk = Vector2i(0,2)
	manager._update_chunks(true)
	await wait_for_art()
	root.size = Vector2i(1920,1080)
	actor.get_node("UI").hide()
	var camera := Camera3D.new()
	camera.fov = 75
	world.add_child(camera)
	camera.make_current()
	var views := []
	for pose in [[28,Vector3(-12.198366,1.600841,112.705505),.182571,-2.893837],
			[29,Vector3(-3.117380,1.600847,119.588318),.106500,-2.080628]]:
		var basis := Basis.from_euler(Vector3(pose[2],pose[3],0))
		for shift in [-.16,0.0,.16]:
			var at: Vector3 = pose[1]+basis.x*shift
			views.append(["report-%d-%.2f"%[pose[0],shift],at,at-basis.z])
	# Inspect the material seam, threshold, jamb, spring and 6/9 m ceiling edges.
	for target in [Vector3(-9,3.0,126),Vector3(8.35,3,126),Vector3(1.52,.17,126),
			Vector3(1.52,2.98,126),Vector3(0,3.99,126),Vector3(-8.9,5.97,126),Vector3(-8.9,8.68,126)]:
		for side in [-1,1]:
			for shift in [0.0,.16]:
				var camera_at: Vector3 = target+Vector3(.81+shift,.47 if target.y<1 else -.43,side*1.25)
				views.append(["seam-%d"%views.size(),camera_at,target])
	# The other end joins two arrival galleries. Check the 6 m roof and arch there too.
	for target in [Vector3(1.51,.17,84),Vector3(1.51,2.95,84),Vector3(0,3.96,84),Vector3(4.4,5.72,84)]:
		for side in [-1,1]:
			for shift in [0.0,.16]:
				var camera_at: Vector3 = target+Vector3(.75+shift,.48 if target.y<1 else -.48,side*1.28)
				views.append(["arrival-%d"%views.size(),camera_at,target])
	# Approach the narrow end of the recorded picture wall from within its room.
	for side in [-1,1]:
		for shift in [0.0,.16]:
			var target := Vector3(8.35,2.95,126)
			views.append(["picture-wall-%d"%views.size(),target+Vector3(-.9-shift,-.45,side*1.3),target])
	for v in views:
		camera.position = v[1]
		camera.look_at(v[2])
		for frame in 4: await process_frame
		RenderingServer.force_draw(false)
		assert(root.get_texture().get_image().save_jpg(directory.path_join(v[0]+".jpg"),.94)==OK)
	camera.free()
	print("MUSEUM WING JOIN VIEWS: 028/029, shifts and both sides of the complete boundary, ",views.size()," views")

func hall_models(wing: Node3D) -> Array[Node3D]:
	var models: Array[Node3D] = []
	var plan: RefCounted = wing.get_meta("plan")
	for child in wing.get_children():
		if child.is_in_group("museum_exhibits") and plan.room_id_at(child.position) == 1:
			models.append(child)
	return models

func sculpture_views(wing: Node3D, index: int) -> void:
	root.size = Vector2i(1280,720)
	actor.get_node("UI").hide()
	var camera := Camera3D.new()
	world.add_child(camera)
	camera.make_current()
	var views := [
		["entrance", Vector3(-7.8,1.62,11.8), Vector3(-16.5,1.35,8.3), 64],
		["window", Vector3(-19.8,1.62,13.5), Vector3(-12.5,1.3,6.8), 65],
		["long", Vector3(-13.4,1.66,3.7), Vector3(-17.1,1.3,13.6), 64],
	]
	for model in hall_models(wing):
		var bounds: AABB = model.transform*AssetReview.visual_bounds(model)
		var toward: Vector3 = model.get_meta("view_target")-model.position
		toward.y = 0
		toward = toward.normalized()
		var eye: Vector3 = model.position+toward*(1.7+bounds.size.y*.55)+toward.cross(Vector3.UP)*.45
		eye.y = 1.62
		views.append([model.get_meta("museum_asset_id"),eye,bounds.get_center(),55])
	for view in views:
		camera.fov = view[3]
		camera.position = wing.to_global(view[1])
		camera.look_at(wing.to_global(view[2]))
		for frame in 4: await process_frame
		RenderingServer.force_draw(false)
		assert(root.get_texture().get_image().save_jpg(directory.path_join("%d-%s.jpg"%[index,view[0]]),.95)==OK)
	camera.free()
	print("MUSEUM SCULPTURE VIEWS: wing ",index,", ",views.size()," views")

func annex_views(wing: Node3D) -> void:
	var plan: RefCounted = wing.get_meta("plan")
	assert(plan.annex >= 0)
	root.size = Vector2i(1280,720)
	actor.get_node("UI").hide()
	var camera := Camera3D.new()
	camera.fov = 66
	world.add_child(camera)
	camera.make_current()
	var a: float = plan.service_anchor
	var views := [
		["public-entrance",Vector3(-9.4,1.55,22),Vector3(-4.5,1.58,19.5)],
		["east-passage",Vector3(-4.8,1.6,19.1),Vector3(12,1.95,20.4)],
		["lightcourt",Vector3(5.6,1.56,18.9),Vector3(-1.4,1.8,21.9)],
		["exhibition",Vector3(15.7,1.63,19.1),Vector3(22,2.35,11.0)],
		["inside",Vector3(22.9,1.6,17.5),Vector3(16.4,2.25,10.3)],
		["reverse",Vector3(20.2,1.58,8.4 if plan.annex!=0 else 10.0),Vector3(21.2,2.26,18.8)],
		["collection",Vector3(17,1.62,20.4),Vector3(23.8,1.9,15.2)],
		["plant",Vector3(a+12.8,1.6,25.15),Vector3(a+16.4,2.0,30.2)],
		["vessels",Vector3(a+19.5,1.55,26.5),Vector3(a+15.4,2.05,31.4)],
		["gauges",Vector3(a+15.1,1.64,28.3),Vector3(a+14.15,1.7,31.1)],
		["pipes",Vector3(a+22.1,1.62,25.2),Vector3(a+23.2,1.67,37.8)],
		["pipe-turn",Vector3(a+14.15,1.6,35.25),Vector3(a+22.8,1.7,38.4)],
		["storage",Vector3(a+6.7,1.6,34.9),Vector3(a+9.1,.85,30.3)],
		["storage-detail",Vector3(a+7.8,1.32,32.8),Vector3(a+9.05,.7,30.34)],
		["ladder",Vector3(a+6.4,1.62,35.15),Vector3(a+4.7,.85,37.8)]]
	# Inspect both sides of every new opening at eye level and at its head.
	for door in wing.get_children():
		if not door.is_in_group("interactive_doors"): continue
		if not door.target_open: door.interact()
		if door.state_key.get_slice(":",3) in ["store","prep","hall"]: continue
		var axis: Vector3 = door.basis.z
		var along: Vector3 = door.basis.x
		for side in [-1,1]:
			for shift in [0.0,.16]:
				for y in [.18,2.44]:
					var target: Vector3 = door.position+along*.53+Vector3.UP*y
					views.append(["door-%d"%views.size(), target+axis*side*1.2+along*(.61+shift)+Vector3.UP*(.52 if y<1 else -.54),target])
	for frame in 65: await physics_frame
	for side in [-1,1]:
		for shift in [0.0,.16]:
			for target in [Vector3(-6,3.64,19.5),Vector3(-6,.19,20.82),Vector3(a+12,5.68,27),Vector3(a+12,1.55,30),Vector3(a+21,2.67,29),Vector3(15,plan.rooms[7].height-.33,18)]:
				views.append(["join-%d"%views.size(),target+Vector3(side*1.1,.48 if target.y<1 else -.47,-.7-shift if target.y<1 else .7+shift),target])
			for glazing in plan.windows:
				if glazing.at.x != 24 and glazing.get("axis",0) != 2: continue
				var normal: Vector3 = glazing.inward.abs()
				var along := Vector3(normal.z,0,normal.x)
				for y in [glazing.bottom, glazing.top]:
					var jamb: Vector3 = glazing.at + along*(glazing.width*.5) + Vector3.UP*y
					var camera_offset: Vector3 = normal*side*1.25 + Vector3.UP*(.52 if y<2 else -.64) + along*(-.85+shift)
					views.append(["window-%d"%views.size(),jamb+camera_offset,jamb])
			if plan.annex == 0:
				var spring := Vector3(21.14,6.51,15.375)
				views.append(["lantern-%d"%views.size(),spring+Vector3(side*.85,side*.62,.68+shift),spring])
			elif plan.annex == 1:
				var beam := Vector3(26.86,4.32,13.5)
				views.append(["beam-%d"%views.size(),beam+Vector3(-.75,-.65,side*(.70+shift)),beam])
			else:
				var capital := Vector3(22.65,5.54,10.5)
				views.append(["capital-%d"%views.size(),capital+Vector3(side*.85,-.75,.65+shift),capital])
	for view in views:
		camera.position = wing.to_global(view[1])
		camera.look_at(wing.to_global(view[2]))
		for frame in 3: await process_frame
		RenderingServer.force_draw(false)
		assert(root.get_texture().get_image().save_jpg(directory.path_join("%d-%s.jpg" % [plan.annex,view[0]]),.96)==OK)
	camera.free()
	print("MUSEUM ANNEX GPU: ",plan.rooms[7].name," views=",views.size())

func daylight_views(wing: Node3D, index: int, details: bool) -> void:
	root.size = Vector2i(1440, 900)
	actor.get_node("UI").hide()
	var camera := Camera3D.new()
	camera.fov = 68
	world.add_child(camera)
	camera.make_current()
	var views := [
		["arrival", Vector3(-.4, 1.62, 1.25), Vector3(.8, 2.2, 8)],
		["salon", Vector3(-4.9, 1.62, 16.1), Vector3(3, 2.25, 4)],
		["sculpture", Vector3(-7.6, 1.62, 12), Vector3(-17.5, 2.0, 7)],
		["winter-garden", Vector3(-19.5, 1.62, 22.2), Vector3(-13.8, 3.1, 31.5)],
		["garden-loggia", Vector3(-8.6, 1.62, 23.2), Vector3(-19, 2.6, 31.0)],
		["sculpture-window", Vector3(-14.0, 1.62, 13.0), Vector3(-22.5, 2.2, 8.7)],
		["gallery-entrance", Vector3(-3.9, 1.62, 1.15), Vector3(.5, 1.95, 9.1)],
		["lantern-gallery", Vector3(-3.65, 1.58, 12.1), Vector3(3.3, 2.15, 5.0)],
		["through-arch", Vector3(-8.75, 1.58, 11.1), Vector3(3.1, 1.8, 8.8)],
		["garden-window", Vector3(-10, 1.58, 19.5), Vector3(-18, 2.8, 31.8)],
		["park-window", Vector3(1.2, 1.62, 6.6), Vector3(6, 2.25, 4.5)],
		["cross-gallery", Vector3(-4.65, 1.62, 30.8), Vector3(3, 2.05, 35.0)],
	]
	var plan: RefCounted = wing.get_meta("plan")
	if details:
		for opening in plan.windows:
			var normal: Vector3 = opening.inward.abs()
			var along := Vector3(normal.z,0,normal.x)
			for side in [-1.0, 1.0]:
				for shift in [0.0, .18]:
					var rim: Vector3 = opening.at + Vector3.UP*opening.top + along*(opening.width*.5)
					views.append(["window-%d"%views.size(),rim+normal*side*1.7-Vector3.UP*.85+along*(-1.5+shift),rim])
					views.append(["sill-%d"%views.size(),opening.at+normal*side*.53+Vector3.UP*2.25+along*shift,opening.at+Vector3.UP*opening.bottom+along*(opening.width*.5-.1)])
		for room in plan.rooms:
			if not room.sky.has_area(): continue
			var center: Vector2 = room.sky.get_center()
			var roof := Vector3(center.x, room.height, center.y)
			for side in [-1.0, 1.0]:
				for shift in [0.0, .18]:
					var spring := roof + Vector3(room.sky.size.x / 2 + .14, .51, .375)
					views.append(["roof-%d" % views.size(), spring + Vector3(-1.7, side * 1.1, 1.2 + shift), spring])
		for side in [-1.0, 1.0]:
			for shift in [0.0, .18]:
				for at in [Vector3(-17.25, .235, 42), Vector3(-17.25, 8.60, 42),
						Vector3(-16.5, 5.67, 18), Vector3(-16.5, 8.64, 18),
						Vector3(plan.service_anchor, 2.65, 33), Vector3(plan.service_anchor, 5.66, 33),
						Vector3(-16.75, .065, 8.75)]:
					var toward := Vector3(side * 1.2, .55, .85 + shift) if at.z == 33 else Vector3(.85 + shift, .55, side * 1.2)
					if at.y > 1: toward.y = -.6
					if at.y < .1: toward.x = -1.2 - shift
					views.append(["join-%d" % views.size(), at + toward, at])
	for view in views:
		camera.position = wing.to_global(view[1])
		camera.look_at(wing.to_global(view[2]))
		for frame in 3: await process_frame
		RenderingServer.force_draw(false)
		var path := directory.path_join("%d-%s.jpg" % [index, view[0]])
		var shot := root.get_texture().get_image()
		assert(shot.save_jpg(path, .96) == OK)
		if index == 0 and view[0] == "lantern-gallery":
			assert(shot.save_png(directory.path_join("title-backdrop.png")) == OK)
	camera.free()

func captures(wing: Node3D, index: int) -> void:
	root.size=Vector2i(1440,960); actor.get_node("UI").hide()
	var camera:=Camera3D.new(); camera.near=.05; camera.fov=70
	world.add_child(camera); camera.make_current()
	var views: Array=[
		["arrival",Vector3(1,1.7,2),Vector3(-3,2.3,11)],
		["sculpture-gallery",Vector3(-7.5,1.7,11),Vector3(-18,2.1,7)],
		["horse-display",Vector3(-11,1.65,11),Vector3(-11,1.5,8)],
		["tree-court",Vector3(-16.5,1.7,20),Vector3(-14,3,31)],
		["tree-roots",Vector3(-13.3,.6,28.3),Vector3(-15,.45,30)],
		["tree-roots-shift",Vector3(-13.15,.6,28.3),Vector3(-15,.45,30)],
		["arrival-statues",Vector3(-.5,1.7,6),Vector3(-3.2,1.7,5)],
		["seated-front",Vector3(-15,1.7,6),Vector3(-15,1.6,3)],
		["cross-gallery",Vector3(-4,1.7,31.5),Vector3(3,2,36)],
		["arrival-seat",Vector3(.5,1.7,2.5),Vector3(3.1,1,4.5)],
		["garden-seats",Vector3(-19,1.7,23),Vector3(-15,2.2,31)],
		["garden-wall",Vector3(-15,1.7,32),Vector3(-6,3,38)],
		["picture-seat",Vector3(-3,1.7,25),Vector3(0,1.4,30)],
		["gallery-salon",Vector3(-2,1.7,29),Vector3(4,3,33)],
	]
	var anchor: float=wing.get_meta("plan").service_anchor
	views.append_array([
		["storage-overview",Vector3(anchor+4.7,1.6,35),Vector3(anchor+8,1.4,32)],
		["preparation-overview",Vector3(anchor+4.7,1.6,25.5),Vector3(anchor+8,1.3,27)],
		["hall-overview",Vector3(anchor+1.5,1.6,37.5),Vector3(anchor+1.5,1.6,25)]])
	if wing.get_meta("layout_variant")>=3:
		var z: float=[13.5,9.0,15.0][wing.get_meta("layout_variant")-3]
		views.append(["gallery-bay",Vector3(4,1.7,z-2),Vector3(6.0 if wing.get_meta("layout_variant")==5 else 8.5,1.8,z)])
	if OS.get_environment("MUSEUM_SERVICE_DETAILS_ONLY")=="1":
		var x: float=wing.get_meta("plan").service_anchor
		var entry: Vector3=wing.get_meta("service_at")
		views=[
			["back-hall",Vector3(x+1.5,1.6,37.5),Vector3(x+1.5,1.5,25)],
			["storage-room",Vector3(x+4.7,1.6,35),Vector3(x+8,1.4,32)],
			["storage-reverse",Vector3(x+10,1.6,31),Vector3(x+4,1.4,37)],
			["preparation-room",Vector3(x+4.7,1.6,25.5),Vector3(x+8,1.3,27)],
			["preparation-reverse",Vector3(x+10,1.6,28.5),Vector3(x+4,1.3,23)]]
		for side in [-1,1]:
			for shift in [0.0,.16]:
				views.append(["hall-ceiling-%d-%.2f"%[side,shift],entry+Vector3(side*(1.5+shift),2.5,-1),entry+Vector3.UP*3.1])
				views.append(["hall-threshold-%d-%.2f"%[side,shift],entry+Vector3(side*(.8+shift),.35,-.4),entry+Vector3.UP*.08])
		for view in views:
			camera.position=wing.to_global(view[1]); camera.look_at(wing.to_global(view[2]))
			for frame in 6: await process_frame
			RenderingServer.force_draw(false)
			assert(root.get_texture().get_image().save_png(directory.path_join("wing-%d-%s.png"%[index,view[0]]))==OK)
		camera.free()
		return
	if index%2==0 and OS.get_environment("MUSEUM_OVERVIEWS_ONLY")!="1":
		# Plan-specific concave exterior/interior joins and ceiling terminations.
		for corner in [Vector3(-6,3,18),Vector3(-6,6,24),Vector3(-21,9,24),Vector3(6,6,30)]:
			for side in [-1,1]:
				for shift in [0.0,.18]: views.append(["corner-%s-%d-%.2f"%[str(corner).replace(", ","_"),side,shift],corner+Vector3(side*(1.4+shift),-.8,side*1.5),corner])
	if index==0 and OS.get_environment("MUSEUM_OVERVIEWS_ONLY")!="1":
		views.append_array([
			["carved-bench",Vector3(1.8,1.3,6),Vector3(3.1,.65,4.5)],
			["replacement-bench",Vector3(-14,1.4,6),Vector3(-15,1.3,3)],
			["statue-front",Vector3(-1.5,1.7,9),Vector3(1.8,1.7,10.8)],
			["bust-front",Vector3(-16,1.8,23),Vector3(-19.5,1.8,22)],
			["tree-island",Vector3(-11.5,1.7,26),Vector3(-15,2.6,30)],
			["storage",Vector3(6.7,1.65,39),Vector3(8.55,1.2,38.5)]])
		for portal in wing.get_meta("plan").portals:
			var normal:=Vector3.RIGHT if portal.turn else Vector3.BACK
			var along:=Vector3.BACK if portal.turn else Vector3.RIGHT
			for side in [-1,1]:
				for shift in [0.0,.18]: views.append(["arch-%d-%d-%.2f"%[views.size(),side,shift],portal.at+normal*side*1.8+along*(1.1+shift)+Vector3.UP*1.8,portal.at+along*.7+Vector3.UP*3.2])
		for portal in wing.get_meta("plan").portals:
			var normal:=Vector3.RIGHT if portal.turn else Vector3.BACK
			var along:=Vector3.BACK if portal.turn else Vector3.RIGHT
			for side in [-1,1]:
				for shift in [0.0,.18]:
					views.append(["base-trim-%d"%views.size(),portal.at+normal*side*(1.4+shift)+along*2.1+Vector3.UP*.65,portal.at+along*1.5+Vector3.UP*.18])
		for side in [-1,1]:
			for shift in [0.0,.18]:
				for height in [6.0,9.0]:
					views.append(["cornice-transition-%d"%views.size(),Vector3(-19+shift,height-.7,18+side*1.8),Vector3(-19,height-.2,18)])
		for bounds: AABB in wing.get_meta("partitions"):
			var center:=bounds.get_center(); var turn:=bounds.size.z>bounds.size.x
			var normal:=Vector3.RIGHT if turn else Vector3.BACK
			var along:=Vector3.BACK if turn else Vector3.RIGHT
			for side in [-1,1]:
				for shift in [0.0,.18]: views.append(["partition-%d"%views.size(),center+normal*side*2+along*(2.6+shift)+Vector3.UP*.6,center+along*2.4+Vector3.UP*1.1])
		for room_data in wing.get_meta("plan").rooms:
			if not room_data.sky.has_area(): continue
			var corner:=Vector3(room_data.sky.position.x,room_data.height,room_data.sky.position.y)
			for side in [-1,1]:
				for shift in [0.0,.18]: views.append(["roof-%d"%views.size(),corner+Vector3(2+shift,side*1.4,2),corner+Vector3(.4,0,.4)])
		for window in wing.get_meta("plan").windows:
			var normal: Vector3 = window.inward.abs()
			var along := Vector3(normal.z,0,normal.x)
			for side in [-1,1]:
				for shift in [0.0,.18]: views.append(["window-%d"%views.size(),window.at+normal*side*1.7+Vector3.UP*1.8+along*(-1.7+shift),window.at+Vector3.UP*3])
		for side in [-1,1]:
			for shift in [0.0,.18]: views.append(["door-%d"%views.size(),Vector3(6+side*1.8,1.65,37.7+shift),Vector3(6,1.3,39)])
	if index%2==0 and OS.get_environment("MUSEUM_OVERVIEWS_ONLY")!="1":
		var corners: Dictionary={}
		var plan: RefCounted=wing.get_meta("plan")
		for edge in plan.boundaries:
			for value in [edge.start,edge.end]:
				var corner:=Vector3(edge.value,plan.rooms[edge.room].height,value) if edge.axis==0 else Vector3(value,plan.rooms[edge.room].height,edge.value)
				var key:="%s:%d"%[corner,edge.room]
				if corners.has(key): continue
				corners[key]=true
				var along:=Vector3.BACK if edge.axis==0 else Vector3.RIGHT
				var toward:=1 if value==edge.start else -1
				for shift in [0.0,.16]:
					views.append(["trim-join-%d"%views.size(),corner+Vector3(edge.inward)*(1.3+shift)+along*toward*.9-Vector3.UP*.7,corner+Vector3(edge.inward)*.15-Vector3.UP*.15])
	if index==0 and OS.get_environment("MUSEUM_ARCH_REVIEW_ONLY")=="1":
		for portal in wing.get_meta("plan").portals:
			var normal:=Vector3.RIGHT if portal.turn else Vector3.BACK
			var along:=Vector3.BACK if portal.turn else Vector3.RIGHT
			for side in [-1,1]:
				for shift in [0.0,.18]: views.append(["arch-final-%d"%views.size(),portal.at+normal*side*1.8+along*(1.1+shift)+Vector3.UP*1.8,portal.at+along*.7+Vector3.UP*3.2])
	for view in views:
		camera.position=wing.to_global(view[1]); camera.look_at(wing.to_global(view[2]))
		for frame in 6: await process_frame
		RenderingServer.force_draw(false)
		assert(root.get_texture().get_image().save_png(directory.path_join("wing-%d-%s.png"%[index,view[0]]))==OK)
	if OS.get_environment("MUSEUM_REPORT_REVIEW") in ["1","17"] and index<2:
		# Saved coordinates are a source regression fixture, not a cross-version replay.
		camera.fov=75
		var flashlight:=actor.flashlight.duplicate() as SpotLight3D
		camera.add_child(flashlight)
		for number in (range(17,23) if OS.get_environment("MUSEUM_REPORT_REVIEW")=="17" else range(10,17)):
			var report_wing:=1 if number in [15,16,20] else 0
			if index!=report_wing: continue
			var path:="res://build/bug-reports/bug-report-%03d/report.json"%number
			assert(FileAccess.file_exists(path),"Report fixture needed for source review")
			var report: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
			var pose: Dictionary=report.player
			var at:=Vector3(pose.position[0],pose.position[1]+pose.neck_position[1],pose.position[2])
			for shift in [0.0,.16]:
				camera.position=at+Vector3(shift,0,0)
				camera.rotation=Vector3(pose.camera_rotation[0],pose.neck_rotation[1],0)
				flashlight.visible=pose.flashlight_on
				for frame in 6: await process_frame
				RenderingServer.force_draw(false)
				assert(root.get_texture().get_image().save_png(directory.path_join("report-%02d-%.2f.png"%[number,shift]))==OK)

	camera.free()

func fence_join_checks(garden: Node3D) -> void:
	var solids: Array[AABB] = []
	for side in [-1.0,1.0]:
		var z: float = side*1.85
		solids.append(AABB(Vector3(0,0,z-.1),Vector3(6,1.06,.20)))
		solids.append(AABB(Vector3(0,1.06,z-.115),Vector3(6,.09,.23)))
	var terminal_posts := 0
	var layout := preload("res://scripts/museum/outdoor_garden.gd").fence_layout()
	for group in ["FencePosts","FenceRails","TimberScreen"]:
		var batch: MultiMesh = garden.get_node(group).multimesh
		var cube := batch.mesh.get_aabb()
		assert(batch.instance_count == layout[group].size())
		for index in batch.instance_count:
			var placement: Transform3D = layout[group][index]
			if DisplayServer.get_name() != "headless":
				assert(placement.is_equal_approx(batch.get_instance_transform(index)))
			var piece := placement*cube
			for other in solids:
				assert(not piece.intersects(other),"Reported fence members and stone caps must have separate volumes: %s, %s" % [piece,other])
			solids.append(piece)
			if group == "FencePosts" and piece.get_center().x<6.1 and absf(absf(piece.get_center().z)-1.85)<.001:
				assert(absf(piece.position.x-6.018)<.001,"A terminal post clears the end of the cap by 18 mm")
				terminal_posts += 1
	assert(terminal_posts == 2)

func back_woods_checks(garden: Node3D) -> void:
	var plan = preload("res://scripts/museum/outdoor_plan.gd")
	var stems := 0
	for trunk in garden.get_node("TreeTrunks").get_children():
		if trunk.position.x >= plan.DEEP_WOODS_X: stems += 1
	assert(stems >= 36,"The new public woods have a substantial stand of collidable trees")
	var ground: ArrayMesh = garden.get_node("WoodlandGround").mesh
	var arrays := ground.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var weights: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	for i in vertices.size():
		if vertices[i].x >= plan.DEEP_WOODS_X: assert(weights[i].r==0,"The added forest floor has no gravel trail")
	# Flood the physical floor with two-meter capsule sweeps starting on the gravel loop.
	var floor_points := {}
	for x in range(32,80,2):
		for z in range(0,32,2):
			var hit := ray(garden,Vector3(x,2.8,z),Vector3(x,-.6,z))
			if not hit.is_empty() and hit.collider.is_in_group("woodland_ground") and hit.normal.y>.94:
				floor_points[Vector2i(x,z)] = hit.position
	var capsule := CapsuleShape3D.new()
	capsule.radius = .38
	capsule.height = 1.8
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = capsule
	query.exclude = [actor.get_rid()]
	var space := garden.get_world_3d().direct_space_state
	var pending: Array[Vector2i] = [Vector2i(34,24)]
	var visited := {Vector2i(34,24):true}
	var deep := 0
	while not pending.is_empty():
		var key: Vector2i = pending.pop_back()
		var from: Vector3 = floor_points[key]
		if key.x >= plan.DEEP_WOODS_X: deep += 1
		query.transform.origin = from+Vector3.UP*.98
		for step: Vector2i in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN]:
			var next := key+2*step
			if visited.has(next) or not floor_points.has(next): continue
			query.motion = Vector3(floor_points[next])-from
			if space.cast_motion(query)[0] < .999: continue
			visited[next] = true
			pending.append(next)
	assert(deep >= 185 and visited.has(Vector2i(58,10)) and visited.has(Vector2i(70,24)),"Both sun pockets and most of the back woods are reachable from the loop")
	print("BACK WOODS PASS: ",stems," tree trunks; ",deep," connected two-meter samples beyond the former boundary")

func woodland_root_checks(garden: Node3D, index: int) -> void:
	const Planting = preload("res://scripts/museum/woodland_planting.gd")
	const Terrain = preload("res://scripts/museum/outdoor_terrain.gd")
	var planting := Planting.new()
	# The headless renderer does not retain MultiMesh transforms.
	var fixture := Node3D.new()
	planting.plant(fixture, hash([manager.world_seed,index,"woodland"]))
	fixture.free()
	var ground: MeshInstance3D = garden.get_node("WoodlandGround")
	var shade: Texture2D = ground.material_override.get_shader_parameter("planting")
	assert(shade.get_size() == Vector2(Planting.MAP_SIZE), "Each garden owns a local planting mask")
	for group: Array in planting.batches["rock"].values():
		for rock: Transform3D in group:
			assert(not planting.overlaps_trunk(rock),"A planted trunk must not emerge through an outcrop")
	var pieces := 0
	for kind in ["log","stump"]:
		for group: Array in planting.batches[kind].values():
			for item: Transform3D in group:
				var p := Vector2(item.origin.x,item.origin.z)
				assert(planting.allowed(p,1.64), "Deadwood stays clear of the path and both courts")
				var half_length := 1.43 if kind=="log" else .68
				for x: float in [-half_length,0.,half_length]:
					var contact := item*Vector3(x,0,0)
					assert(contact.y < Terrain.surface_height_at(Vector2(contact.x,contact.z)), "Both ends and center sit below terrain")
				pieces += 1
	assert(pieces > 0)
	print("WOODLAND COVER PASS wing=",index," grounded pieces=",pieces)
	var reports := {
		42: [Vector2(32.10127,38.27807),Vector3(-52.54670,1.865279,6.639096),Vector2(-.0919604,.0084823)],
		43: [Vector2(17.14704,27.97062),Vector3(-41.67192,.942994,11.75885),Vector2(-.269494,-1.212533)],
	}
	var hits := {}
	var count := 0
	for kind: String in Planting.STEMS:
		var feet := Planting.roots(kind)
		assert(not feet.is_empty(), "The tree has measurable roots: " + kind)
		for instances: Array in planting.batches[kind].values():
			for tree: Transform3D in instances:
				count += 1
				for foot in feet:
					var at := tree*foot
					var height := Terrain.surface_height_at(Vector2(at.x,at.z))
					assert(at.y <= height-.024, "The bark must meet the woodland surface: %s at %s" % [kind,at])
				if index != 0 or manager.world_seed != 465843256 or kind != "fir": continue
				for number: int in reports:
					if Vector2(tree.origin.x,tree.origin.z).distance_to(reports[number][0]) < .001:
						hits[number] = tree
	assert(count >= 100, "Grounding covers the walkable and scenic woods")
	print("WOODLAND ROOTS PASS wing=",index," trees=",count," four models, including scenic trees")
	if index != 0 or manager.world_seed != 465843256: return

	assert(hits.size() == reports.size(), "Both reported trees are still in their seeded positions")
	var excluded: Array[RID] = [actor.get_rid(),garden.get_node("TreeTrunks").get_rid(),
		garden.get_node("GardenBoundary").get_rid(),garden.get_node("PoolGuard").get_rid()]
	var space := garden.get_world_3d().direct_space_state
	for number: int in reports:
		var tree: Transform3D = hits[number]
		var center := Vector2(tree.origin.x,tree.origin.z)
		var old_origin := Terrain.height_at(center,Terrain.path_distance(center))-.025
		var old_gap := -INF
		var new_gap := -INF
		for foot in Planting.roots("fir"):
			var at := tree*foot
			var point := garden.to_global(at)
			var query := PhysicsRayQueryParameters3D.create(point+Vector3.UP,point-Vector3.UP,1,excluded)
			var hit := space.intersect_ray(query)
			assert(not hit.is_empty() and hit.collider.is_in_group("woodland_ground"), "Report %d: root ray reaches woodland terrain" % number)
			var terrain_y: float = garden.to_local(hit.position).y
			new_gap = maxf(new_gap, at.y-terrain_y)
			old_gap = maxf(old_gap, at.y-terrain_y+old_origin-tree.origin.y)
		assert(old_gap > .04 and new_gap <= -.020, "Report %d: original root gap closes against the terrain mesh" % number)
		print("WOODLAND REPORT PASS ",number,": previous gap=",snappedf(old_gap,.001)," m, root overlap=",snappedf(-new_gap,.001)," m")
	if DisplayServer.get_name() != "headless":
		await woodland_root_views(garden,reports,hits)

func woodland_root_views(garden: Node3D, reports: Dictionary, trees: Dictionary) -> void:
	root.size=Vector2i(1280,720)
	var camera := Camera3D.new()
	camera.fov=75
	world.add_child(camera)
	camera.make_current()
	actor.get_node("UI").hide()
	for number: int in reports:
		var report: Array = reports[number]
		var eye: Vector3 = report[1]
		camera.rotation=Vector3(report[2].x,report[2].y,0)
		var lateral := camera.basis.x
		for shift in [0.0,.16,-.16]:
			camera.position=eye+lateral*shift
			for frame in 4: await process_frame
			RenderingServer.force_draw(false)
			assert(root.get_texture().get_image().save_jpg(directory.path_join("tree-report-%03d-%+.2f.jpg"%[number,shift]),.95)==OK)
		var tree: Transform3D = trees[number]
		var base := garden.to_global(tree.origin+Vector3.UP*.27)
		var toward := (Vector3(eye.x,base.y,eye.z)-base).normalized()
		for side in [1.0,-1.0]:
			var offset := toward.rotated(Vector3.UP,side*.9)*1.85
			camera.position=base+offset+Vector3.UP*.55
			camera.look_at(base)
			for frame in 4: await process_frame
			RenderingServer.force_draw(false)
			assert(root.get_texture().get_image().save_jpg(directory.path_join("tree-report-%03d-oblique-%+.0f.jpg"%[number,side]),.95)==OK)
	camera.free()

func outdoor_review() -> void:
	var plan = preload("res://scripts/museum/outdoor_plan.gd")
	manager.set_process(false)
	# Both orientations and both west-wall positions. A second seed covers the remaining plans.
	for index in [0,3,6,9]:
		manager._last_player_chunk = Vector2i(0,index)
		manager._update_chunks(true)
		await physics_frame
		await physics_frame
		var wing: Node3D = manager._active_chunks[Vector2i(0,index)]
		var garden := wing.get_node("OutdoorGarden") as Node3D
		var seats := garden.find_children("GardenSeat*","Node3D",false,false)
		assert(seats.size() == 3 and seats[0].get_meta("museum_asset_id") == "marina_bench")
		for seat in seats:
			assert(seat.scale.is_equal_approx(Vector3.ONE) and not seat.find_children("*","StaticBody3D",true,false).is_empty())
		for seat in seats.slice(1):
			assert(seat.get_meta("museum_asset_id") == "hardwood_park_bench")
			var target := Vector3(plan.GLADE.x,0,plan.GLADE.y) - Vector3(seat.position)
			assert(seat.basis.z.dot(target.normalized()) > .98,"Modeled backrests face the clearing")
		var points := [Vector3(-1.1,0,0),Vector3(6.8,0,0),Vector3(16,0,.7)]
		var curve: Curve2D = plan.trail()
		for i in ceili(curve.get_baked_length()):
			var q := curve.sample_baked(i)
			points.append(Vector3(q.x,0,q.y))
		points.append_array([Vector3(12,0,8.2),Vector3(7.35,0,7.0),Vector3(7.35,0,0),Vector3(-1.1,0,0)])
		var local_route := []
		for p: Vector3 in points: local_route.append(garden.transform*p)
		route(wing,local_route)
		assert(manager.museum_room_at(garden.to_global(Vector3(-.25,0,0))) == "Garden Lounge")
		assert(manager.museum_room_at(garden.to_global(Vector3(3,0,0))) == "Reflection Court")
		assert(manager.museum_room_at(garden.to_global(Vector3(28,0,5))) == "Forest Walk")
		assert(manager.museum_room_at(garden.to_global(Vector3(38,0,20))) == "Woodland Court")
		assert(manager.museum_room_at(garden.to_global(Vector3(60,0,20))) == "Deep Woods")
		assert(manager.outdoor_garden_at(garden.to_global(Vector3(72,0,20))) == garden)
		assert(manager.outdoor_garden_at(garden.to_global(Vector3(81,0,20))) == null)
		fence_join_checks(garden)
		back_woods_checks(garden)
		await woodland_root_checks(garden,index)
		for edge in [[Vector3(79,1,18),Vector3(82,1,18)],[Vector3(20,1,-2),Vector3(20,1,-4)],
				[Vector3(20,1,31),Vector3(20,1,34)],[Vector3(7,1,15),Vector3(5,1,15)]]:
			assert(not ray(garden,edge[0],edge[1]).is_empty(),"The woodland perimeter stops a visitor before the terrain ends")
		for direction in [-1.0,1.0]:
			for y in [.18,1.6,3.79]:
				assert(ray(garden,Vector3(direction*.43,y,.02),Vector3(-direction*.43,y,.02)).is_empty())
			for p in [Vector3(0,.24,1.54),Vector3(0,3.44,1.65),Vector3(0,4.14,.09),Vector3(0,8.84,.12)]:
				assert(not ray(garden,p+Vector3.RIGHT*direction*.5,p-Vector3.RIGHT*direction*.5).is_empty(),"The jamb, arch shoulders and exterior wall close on both faces")
		for x in [-.21,-.05,.055,.16,2.3,5.96,6.04,10.26]:
			var hit := ray(garden,Vector3(x,.22,.048),Vector3(x,-.33,.048))
			assert(not hit.is_empty() and hit.collider.is_in_group("museum_floor") and absf(hit.position.y)<.006,"Flush continuous gallery and garden floor")
		assert(not ray(garden,Vector3(7.6,.25,4.75),Vector3(9.2,.25,4.75)).is_empty(),"Pool rim keeps the walk outside the water")
		for edge in [[Vector2(8,3.95),Vector2(9.6,3.95)],[Vector2(18,4.8),Vector2(16.4,4.8)],
				[Vector2(13,2.6),Vector2(13,4.1)],[Vector2(13,7),Vector2(13,5.5)]]:
			for height in [.61,1.20,3.4,33.0]:
				var hit := ray(garden,Vector3(edge[0].x,height,edge[0].y),Vector3(edge[1].x,height,edge[1].y))
				assert(not hit.is_empty() and hit.collider == garden.get_node("PoolGuard") and absf(hit.normal.y)<.001,"A jump meets the pool guard at %s, height %s: %s" % [edge,height,hit])
			var jump := PhysicsShapeQueryParameters3D.new()
			var capsule := CapsuleShape3D.new()
			capsule.height = 1.8
			capsule.radius = .38
			jump.shape = capsule
			jump.transform.origin = garden.to_global(Vector3(edge[0].x,1.65,edge[0].y))
			jump.motion = garden.global_basis*Vector3(edge[1].x-edge[0].x,0,edge[1].y-edge[0].y)
			jump.exclude = [actor.get_rid()]
			assert(garden.get_world_3d().direct_space_state.cast_motion(jump)[0]<.95,"The airborne visitor capsule cannot cross the pool railing")
		assert(ray(garden,Vector3(13,35,4.9),Vector3(13,.23,4.9)).is_empty(),"The water has no horizontal collision surface")
		var work := garden.get_node("WoodlandSculpture") as Node3D
		var choices := preload("res://scripts/museum/outdoor_garden.gd").GARDEN_WORKS
		assert(work.get_meta("museum_asset_id")==choices[posmod(hash([manager.world_seed,index,"woodland"]),choices.size())],"A revisit restores the same selected sculpture")
		assert(plan.trail().get_closest_point(Vector2(work.position.x,work.position.z)).distance_to(Vector2(work.position.x,work.position.z))>2.4)
		for kind in ["maple","fir","birch_23"]:
			var batch := garden.get_node(kind) as MultiMeshInstance3D
			var mesh := batch.multimesh.mesh
			var wind := false
			for surface in mesh.get_surface_count():
				var material := mesh.surface_get_material(surface)
				if material is ShaderMaterial and material.shader.code.contains("woodland_sway"):
					wind = true
					if kind != "birch_23": assert(material.get_shader_parameter("spray") is Texture2D)
			assert(wind,"The leaf surface uses the wind shader on " + kind)
		if index == 0:
			await outdoor_audio_checks(garden)
			if manager.world_seed == 1515555273: await outdoor_report_views(garden)
			var desired := garden.to_global(Vector3(37.8,.04,20.1))
			var saved: Dictionary = await manager.museum_spawn(actor,desired,preload("res://scripts/session/playable_spawn.gd").new())
			assert(not saved.is_empty() and saved.position.distance_to(desired)<.03,"Restore a saved outdoor visit in place")
			var old_pool := garden.to_global(Vector3(13,.20,4.9))
			saved = await manager.museum_spawn(actor,old_pool,preload("res://scripts/session/playable_spawn.gd").new())
			assert(not saved.is_empty() and garden.to_local(saved.position).z < plan.POOL.position.y-.5,"An old basin save returns to the poolside walk")
			var pocket: Vector2 = plan.SUN_POCKETS[1]
			var moss := ray(garden,Vector3(pocket.x,2,pocket.y),Vector3(pocket.x,-.5,pocket.y))
			var deep_save: Vector3 = moss.position + Vector3.UP*.04
			saved = await manager.museum_spawn(actor,deep_save,preload("res://scripts/session/playable_spawn.gd").new())
			assert(not saved.is_empty() and saved.position.distance_to(deep_save)<.03,"A saved off-trail visit restores in the same woods")
			var scenery := garden.to_global(Vector3(84,.04,20))
			saved = await manager.museum_spawn(actor,scenery,preload("res://scripts/session/playable_spawn.gd").new())
			assert(not saved.is_empty() and saved.position.distance_to(Vector3(0,.04,5))<.03,"Restore an unreachable scenic position to the museum entrance")
		if DisplayServer.get_name() != "headless" and index in [0,3]:
			await outdoor_views(garden,index)
		if index == 3 and manager.world_seed == 1277263287:
			var neighbor: Node3D = manager._active_chunks[Vector2i(0,2)]
			service_exterior_checks(neighbor.get_meta("plan"),neighbor.get_meta("geometry"))
			if DisplayServer.get_name() != "headless": await court_report_views(neighbor)
		print("OUTDOOR ROUTE PASS wing=",index," variant=",wing.get_meta("layout_variant")," gate=",garden.position," trail=",snappedf(curve.get_baked_length(),.1)," m")
	print("OUTDOOR PASS: loop, both courts, enclosure, water, threshold closure, save restore and soundtrack")

func outdoor_audio_checks(garden: Node3D) -> void:
	var mixer: AudioStreamPlayer = world.get_node("Music")
	var bus := AudioServer.get_bus_index(mixer.bus)
	var gain := AudioServer.get_bus_volume_db(bus)
	var muted := AudioServer.is_bus_mute(bus)
	var track: AudioStream = mixer.stream
	var default_birds := preload("res://assets/audio/outdoor/woodland_birds.ogg")
	assert(default_birds.loop and absf(default_birds.get_length()-60.5)<.02)
	assert(not mixer.layers.is_empty() and mixer.layers[0].stream != null)
	var folder := ProjectSettings.globalize_path(directory.path_join("sound-fixture"))
	DirAccess.make_dir_recursive_absolute(folder)
	assert(mixer.load_recording([folder],"missing") == null)
	var recording := AudioStreamWAV.new()
	recording.format = AudioStreamWAV.FORMAT_16_BITS
	var samples := PackedByteArray()
	samples.resize(22050)
	recording.data = samples
	assert(recording.save_to_wav(folder.path_join("birds.wav")) == OK)
	var override: AudioStreamWAV = mixer.load_recording([folder],"birds")
	assert(override.loop_mode == AudioStreamWAV.LOOP_FORWARD)
	var bird: AudioStreamPlayer = mixer.layers[0]
	# A replay can start in the woods with the outdoor soundtrack fully up.
	actor.global_position = garden.to_global(Vector3(-1,.04,0))
	mixer._process(mixer.FADE_SECONDS)
	actor.global_position = garden.to_global(Vector3(7.1,.04,0))
	mixer._process(.75)
	assert(mixer.volume_linear>.05 and mixer.volume_linear<1 and bird.playing)
	var midway := mixer.volume_linear
	actor.global_position = garden.to_global(Vector3(-1,.04,0))
	mixer._process(.25)
	assert(mixer.volume_linear > midway,"Turning at the threshold reverses the fade continuously")
	actor.global_position = garden.to_global(Vector3(13,.04,1))
	mixer._process(3.0)
	assert(mixer.volume_linear < .0001 and mixer.playing and mixer.stream == track)
	assert(garden.get_node("Inlet").playing and bird.playing)
	assert(garden.get_node("Inlet").stream.loop_mode == AudioStreamWAV.LOOP_FORWARD)
	actor.global_position = garden.to_global(Vector3(-1,.04,0))
	mixer._process(3.0)
	assert(is_equal_approx(mixer.volume_linear,1) and not bird.playing and not garden.get_node("Inlet").playing)
	assert(AudioServer.get_bus_volume_db(bus) == gain and AudioServer.is_bus_mute(bus) == muted)
	print("OUTDOOR AUDIO PASS: bundled bird montage, optional WAV loops, absent overrides, spatial water, reversible three-second fade, uninterrupted playlist and saved bus")

func outdoor_report_views(garden: Node3D) -> void:
	# Eye, pitch/yaw and normalized points on the missing ground in Erfan's captures.
	var reports := [
		[32,Vector3(-23.236124,1.600943,39.754086),Vector2(-.367635,2.655832),[Vector2(.49,.50),Vector2(.56,.48)]],
		[35,Vector3(-44.815754,1.6775706,40.768108),Vector2(-.0316938,-2.363855),[Vector2(.66,.62),Vector2(.74,.58)]],
	]
	var cam := Camera3D.new()
	cam.fov=75
	world.add_child(cam)
	cam.make_current()
	actor.get_node("UI").hide()
	# The open rail’s taller movement barrier has no visible surface.
	var excluded: Array[RID] = [actor.get_rid(),garden.get_node("GardenBoundary").get_rid(),garden.get_node("PoolGuard").get_rid()]
	for report in reports:
		cam.rotation=Vector3(report[2].x,report[2].y,0)
		for offset in [0.0,.16]:
			cam.position=report[1]+cam.basis.x*offset
			for pixel: Vector2 in report[3]:
				var half_height := tan(deg_to_rad(cam.fov)*.5)
				var direction := cam.basis * Vector3((pixel.x*2-1)*half_height*16/9,(1-pixel.y*2)*half_height,-1)
				var query:=PhysicsRayQueryParameters3D.create(cam.position,cam.position+direction*160,1,excluded)
				var hit := world.get_world_3d().direct_space_state.intersect_ray(query)
				assert(not hit.is_empty() and hit.collider.is_in_group("woodland_ground"),"Report %d at %s must see modeled ground: %s" % [report[0],pixel,hit])
			if DisplayServer.get_name()!="headless":
				for i in 4: await process_frame
				RenderingServer.force_draw(false)
				assert(root.get_texture().get_image().save_jpg(directory.path_join("report-%03d-%.2f.jpg"%[report[0],offset]),.94)==OK)
	cam.free()
	print("OUTDOOR REPORTS PASS: 032 and 035 at original and shifted eyes hit modeled ground")

func court_report_views(neighbor: Node3D) -> void:
	root.size = Vector2i(1280,720)
	var cam := Camera3D.new()
	cam.fov = 75
	world.add_child(cam)
	cam.make_current()
	var views := []
	for report in [[37,Vector3(24.59230,1.60119,128.24629),-.060438,.471908],
			[38,Vector3(27.46977,1.60084,130.79410),-.491216,2.696110],
			[39,Vector3(27.66595,1.60333,128.69114),-.500211,.451713]]:
		var basis := Basis.from_euler(Vector3(report[2],report[3],0))
		for shift in [0.0,.16]:
			var at: Vector3 = report[1]+basis.x*shift
			views.append(["report-%03d-%.2f"%[report[0],shift],at,at-basis.z])
	var anchor: float = neighbor.get_meta("plan").service_anchor
	for detail in [["lower",Vector3(anchor+12,.55,39)],["coping",Vector3(anchor+12,2.83,39)],
			["plant",Vector3(anchor+16,5.71,24)],["roof-step",Vector3(anchor+17,3.45,33)]]:
		for side in [-1,1]:
			for shift in [0.0,.16]:
				var target: Vector3 = detail[1]
				var lift := .32 if target.y<1 else -.35
				if detail[0]=="roof-step": lift = .72
				var eye := target+Vector3(.84+shift,lift,side*1.35)
				views.append(["service-%s-%d-%.2f"%[detail[0],side,shift],neighbor.to_global(eye),neighbor.to_global(target)])
	for v in views:
		cam.global_position = v[1]
		cam.look_at(v[2])
		for frame in 4: await process_frame
		RenderingServer.force_draw(false)
		assert(root.get_texture().get_image().save_jpg(directory.path_join(v[0]+".jpg"),.94)==OK)
	cam.free()

func outdoor_views(garden: Node3D, index: int) -> void:
	root.size = Vector2i(1280,800)
	actor.get_node("UI").hide()
	var camera := Camera3D.new()
	camera.fov = 66
	world.add_child(camera)
	camera.make_current()
	var views := [
		["entrance",Vector3(-3.15,1.6,-.42),Vector3(12,1.35,1)],
		["pool-side",Vector3(18.1,1.65,-1.55),Vector3(10.0,1.18,6.1)],
		["canopy",Vector3(26.1,1.62,26.1),Vector3(18.8,2.6,20.3)],
		["reflecting-court",Vector3(6.75,1.55,-1.1),Vector3(15,1.5,6.25)],
		["inlet",Vector3(10.9,1.45,2.27),Vector3(8.85,.61,4.68)],
		["waterline",Vector3(17.94,1.38,5.16),Vector3(11,.5,4.37)],
		["spill-side",Vector3(9.39,1.29,7.11),Vector3(8.96,.58,4.78)],
		["trail-edge",Vector3(27.89,.77,4.95),Vector3(26.3,.27,8.5)],
		["forest-walk",Vector3(26,1.62,3.5),Vector3(30.9,2.3,12)],
		["woodland-court",Vector3(34.5,1.64,16.1),Vector3(39.5,2.15,22.5)],
		["birch-grove",Vector3(34,1.64,25),Vector3(39,4.3,25.8)],
		["return",Vector3(12.7,1.64,9.15),Vector3(2.5,2,0)],
	]
	for kind in ["log","stump"]:
		var batch: MultiMeshInstance3D = garden.get_node(kind)
		var piece := batch.multimesh.get_instance_transform(0)
		var center := piece.origin+Vector3.UP*.19
		views.append([kind,center+piece.basis.z.normalized()*1.3+Vector3.UP*1.27,center])
		views.append([kind+"-opposite",center-piece.basis.z.normalized()*1.63+Vector3.UP*.94,center])
	for side in [-1.0,1.0]:
		for shift in [0.0,.15]:
			for joint in [Vector3(0,.18,1.48),Vector3(0,3.32,1.42),Vector3(0,3.91,.16),Vector3(0,8.94,1.7),Vector3(0,1.10,-1.84)]:
				var at: Vector3 = joint + Vector3(side*1.45,-.52 if joint.y>2 else .66,-.85+shift)
				views.append(["join-%02d"%views.size(),at,joint])
	views.append(["clearing-seats",Vector3(37.8,1.64,12.8),Vector3(37.6,1.12,20.6)])
	views.append(["sculpture-and-seats",Vector3(35.6,1.55,25.8),Vector3(37.6,1.0,20.5)])
	for sign_z in [-1,1]:
		for side in [-1,1]:
			for shift in [0.0,.16]:
				var target := Vector3(6.045,.99,sign_z*1.85)
				var eye := target+Vector3(1.25*side,.48,(.82+shift)*sign_z)
				views.append(["fence-%d-%d-%.2f"%[sign_z,side,shift],eye,target])
	for shot in [["off-trail",Vector2(48,17),Vector2(59,13)],["fern-hollow",Vector2(59,9),Vector2(70,14)],
			["birch-pocket",Vector2(71,24),Vector2(60,18)],["deep-canopy",Vector2(60,10),Vector2(65,22)]]:
		var terrain = preload("res://scripts/museum/outdoor_terrain.gd")
		var p: Vector2 = shot[1]
		var q: Vector2 = shot[2]
		var h: float = terrain.height_at(p,terrain.path_distance(p))+1.58
		views.append([shot[0],Vector3(p.x,h,p.y),Vector3(q.x,h+(.95 if shot[0]=="deep-canopy" else -.17),q.y)])
	for view in views:
		camera.global_position = garden.to_global(view[1])
		camera.look_at(garden.to_global(view[2]))
		for i in 3: await process_frame
		RenderingServer.force_draw(false)
		assert(root.get_texture().get_image().save_jpg(directory.path_join("%d-%s.jpg"%[index,view[0]]),.94) == OK)
	if index == 0:
		camera.global_position = garden.to_global(Vector3(37,1.6,19))
		camera.look_at(garden.to_global(Vector3(45.4,5.8,20.7)))
		for i in 2:
			await create_timer(.8).timeout
			RenderingServer.force_draw(false)
			assert(root.get_texture().get_image().save_png(directory.path_join("canopy-motion-%d.png"%i))==OK)
	camera.free()

func run() -> void:
	watchdog()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	photo_checks()
	var launch:=GameSettings.launch_snapshot()
	var media_review := OS.get_environment("MUSEUM_MUSIC_REVIEW") == "1"
	var first_library := ""
	if media_review:
		first_library = await photo_folder_checks()
		assert(DirAccess.make_dir_absolute(first_library.path_join("music")) == OK)
		assert(FileAccess.open(first_library.path_join("music/notes.txt"), FileAccess.WRITE).store_string("Visitor's track list"))
	world=load("res://scenes/museum/museum.tscn").instantiate()
	var outdoor := OS.get_environment("MUSEUM_OUTDOOR_REVIEW") == "1"
	var exposure := OS.get_environment("MUSEUM_EXPOSURE_REVIEW") == "1"
	var court_reports := OS.get_environment("MUSEUM_COURT_REVIEW") == "1"
	var plaster_report := OS.get_environment("MUSEUM_REPORT_REVIEW") == "41"
	if outdoor: world.get_node("ChunkManager").photo_directory_override = ProjectSettings.globalize_path(directory.path_join("fixtures"))
	if exposure or plaster_report:
		var album := ProjectSettings.globalize_path(directory.path_join("album"))
		assert(Folders.prepare(album) == OK)
		world.get_node("ChunkManager").photo_directory_override = album
	if media_review: world.get_node("ChunkManager").photo_directory_override = first_library
	if court_reports:
		world.get_node("ChunkManager").photo_directory_override = preload("res://scripts/tools/court_landing_review.gd").prepare_album(directory)
	root.add_child(world)
	manager=world.get_node("ChunkManager"); actor=world.get_node("Player")
	actor.set_physics_process(false)
	await manager.finish_preparation()
	if OS.get_environment("MUSEUM_STREAM_REVIEW") == "1":
		await preload("res://scripts/tools/gallery_streaming_review.gd").run(self)
		world.free()
		await create_timer(.4).timeout
		quit()
		return
	if not GameSettings.replay_report.is_empty():
		var capture: Node = world.get_node("DeveloperCapture")
		assert(paused and capture.replay_paused)
		capture._resume_replay()
		capture.status_label.hide()
	if plaster_report:
		await preload("res://scripts/tools/exposure_review.gd").plaster_report(self)
		world.free()
		await create_timer(.4).timeout
		quit()
		return
	if court_reports:
		await preload("res://scripts/tools/court_landing_review.gd").run(self)
		world.free()
		await create_timer(.4).timeout
		quit()
		return
	if exposure:
		await preload("res://scripts/tools/exposure_review.gd").run(self)
		world.free()
		await create_timer(.4).timeout
		quit()
		return
	if outdoor:
		await outdoor_review()
		world.get_node("Music").stop()
		await create_timer(.4).timeout
		world.free()
		await create_timer(.45).timeout
		quit()
		return
	if media_review:
		assert(manager.library.directory == first_library and not manager.library.entries.is_empty())
		var bundled: Array[AudioStreamMP3] = world.SOUNDTRACK
		await check_music(bundled)
		if DisplayServer.get_name() != "headless":
			await wait_for_art()
			await RenderingServer.frame_post_draw
			assert(root.get_texture().get_image().save_png(directory.path_join("sample-gallery.png")) == OK)
		world.free()
		await check_custom_music(first_library.get_base_dir(), bundled)
		check_packed_samples(first_library.get_base_dir())
		await create_timer(.25).timeout
		quit()
		return
	var music_player: AudioStreamPlayer = world.get_node("Music")
	assert(music_player.playing and music_player.stream == world.SOUNDTRACK[0])
	manager.set_process(false)
	await physics_frame; await physics_frame
	assert(manager.library.entries.size()>=4,"Starter collection present")
	await wait_for_art()
	if OS.get_environment("MUSEUM_SCULPTURE_REVIEW") == "1":
		assert(DisplayServer.get_name() != "headless")
		for index in 3:
			manager._last_player_chunk=Vector2i(0,index)
			manager._update_chunks(true)
			await wait_for_art()
			await sculpture_views(manager._active_chunks[Vector2i(0,index)],index)
		world.free()
		quit()
		return
	if OS.get_environment("MUSEUM_REPORT_REVIEW") == "28":
		assert(DisplayServer.get_name() != "headless")
		await reported_wing_join_views()
		world.free()
		quit()
		return
	if OS.get_environment("MUSEUM_REPORT_REVIEW") == "25":
		assert(manager.world_seed == -975479852 and DisplayServer.get_name() != "headless")
		await report_25_26_views(manager._active_chunks[Vector2i.ZERO])
		world.free()
		quit()
		return
	var daylight := OS.get_environment("MUSEUM_DAYLIGHT_REVIEW")
	if OS.get_environment("MUSEUM_ANNEX_REVIEW") == "1":
		assert(DisplayServer.get_name() != "headless")
		for index in 3:
			manager._last_player_chunk=Vector2i(0,index)
			manager._update_chunks(true)
			await wait_for_art()
			await annex_views(manager._active_chunks[Vector2i(0,index)])
		world.free()
		quit()
		return
	if not daylight.is_empty():
		assert(DisplayServer.get_name() != "headless", "Daylight review requires the source GPU renderer")
		for index in 2:
			await daylight_views(manager._active_chunks[Vector2i(0,index)], index, daylight == "details" and index == 0)
		world.free()
		quit()
		return
	if OS.get_environment("MUSEUM_REPORT_REVIEW") in ["1","17"]:
		manager.world_seed=-29149105 if OS.get_environment("MUSEUM_REPORT_REVIEW")=="17" else -1355748742
		var retired: Array[Vector2i]=[]
		retired.assign(manager._active_chunks.keys())
		manager._unload_chunks(retired)
	var combinations := {}
	var exhibited := {}
	var cases := 37 if OS.get_environment("MUSEUM_ALL_ANNEXES") == "1" else 13
	for index in cases:
		manager._last_player_chunk=Vector2i(0,index); manager._update_chunks(true)
		await physics_frame; await physics_frame
		var wing: Node3D=manager._active_chunks[Vector2i(0,index)]
		var lineup := {}
		var models := hall_models(wing)
		for model in models:
			var id: String = model.get_meta("museum_asset_id")
			lineup[id] = true
			exhibited[id] = true
		assert(models.size()==8,"Eight occupied sculpture stations")
		if wing.get_meta("plan").annex>=0:
			assert(lineup.size()==8,"Each plinth in a hall carries a distinct work")
			if index==2:
				assert(exhibited.has_all(Builder.ORIGINAL_SCULPTURES),"All returning works appear in each three-hall rotation")
				assert(exhibited.has_all(["expressive_stone","guadeloupe_wood","sad_woman","jungling","tiki_stone","salmacis","canova_naiad","concrete_buddha","wooden_elephant"]),"All nine retained additions appear in three successive halls")
		if cases == 37:
			var plan = wing.get_meta("plan")
			var combination := Vector3i(plan.variant,plan.annex,index%2)
			assert((index == 36) == combinations.has(combination),"All 36 combinations appear before the first repeat")
			combinations[combination] = true
		streamed_join_checks(wing,manager._active_chunks[Vector2i(0,index+1)])
		geometry_checks(wing)
		await service_checks(wing)
		await wait_for_art()
		if DisplayServer.get_name()!="headless": await captures(wing,index)
	if cases == 37: print("MUSEUM COLLECTION CYCLE PASS: ",combinations.size()," distinct plan, exhibition and orientation combinations")
	manager._last_player_chunk=Vector2i.ZERO; manager._update_chunks(true)
	await physics_frame; await physics_frame
	var door:=get_first_node_in_group("interactive_doors")
	assert(door!=null and not door.obstructed())
	door.interact()
	for frame in 65: await physics_frame
	assert(door.target_open and not door.moving)
	actor.global_position=door.to_global(Vector3(-.4,.04,.5))
	await physics_frame
	assert(door.obstructed(),"Door sweep cannot close through player")
	actor.position=Vector3(0,.04,5)
	await physics_frame
	var saved: Array=manager.library.entries.duplicate(true)
	var sample: Dictionary=saved[0]
	manager.library.entries.clear()
	for index in 10000: manager.library.entries.append(sample.duplicate())
	manager.origin_wing=400
	manager._last_player_chunk=Vector2i(0,400)
	manager._update_chunks(true)
	await process_frame
	var public_capacity: int=manager._active_chunks.values()[0].get_meta("photo_slots").size()
	assert(manager._active_chunks.size()==3 and manager.library.wanted.size()==public_capacity*3,"Bounded residency for 10k metadata entries")
	await physics_frame; await physics_frame
	await wing_join_checks()
	# A tiny catalog still fills every wing and shares each decoded texture.
	manager.library.entries=[sample]; manager.library.textures.clear()
	manager.origin_wing=100000
	manager._last_player_chunk=Vector2i(0,100000); manager._update_chunks(true)
	await process_frame
	assert(manager._active_chunks.size()==3 and manager.library.wanted.size()==1)
	var stored_count := Builder.STORAGE_PHOTOS.size() if GameSettings.value("layout.museum_annexes") else 0
	assert(manager.frames[0].size()==(public_capacity+stored_count)*3,"One photo repeats across every resident frame")
	await wait_for_art()
	for frame in manager.frames[0]: assert(frame.material_override.albedo_texture==manager.library.textures[0])
	assert(manager.world_to_chunk_coords(Vector3(0,0,43)).y==100001,"No collection-sized world limit")
	for wing in manager._active_chunks.values(): assert(absf(wing.position.z)<=Builder.STRIDE*2,"Far logical wings retain small physical coordinates")
	manager.library.entries=[]
	manager._last_player_chunk=Vector2i(0,100010); manager._update_chunks(true)
	assert(manager._active_chunks.size()==3 and manager.library.wanted.is_empty(),"Empty catalog retains endless architecture")
	manager.library.entries=saved; manager.library.textures.clear()
	manager.origin_wing=0
	manager._last_player_chunk=Vector2i.ZERO; manager._update_chunks(true)
	await physics_frame; await physics_frame
	door=get_first_node_in_group("interactive_doors")
	assert(door.target_open,"Storage door survives wing unload/revisit")
	await wait_for_art()
	assert(GameSettings.launch_snapshot()==launch,"Immutable launch settings")
	print("MUSEUM ENDLESS PASS: 10k entries, single-photo repetition/shared texture, empty catalog, wing 100000 and bounded physical origin")
	await vr_checks()
	print("MUSEUM DRAFT PASS: %d photos, saved storage door, 10k-entry bounded residency, unchanged launch settings; peak wing realization %.2f ms (not a VR performance acceptance)"%[saved.size(),manager.peak_load_ms])
	print("MUSEUM REALIZATION MS: ",manager.realization_times)
	world.free()
	await process_frame
	var audio_drain_until:=Time.get_ticks_msec()+600
	while Time.get_ticks_msec()<audio_drain_until: await process_frame
	quit()
