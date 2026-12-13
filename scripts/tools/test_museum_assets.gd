extends SceneTree
## Imported geometry, grounded transforms, collision, PBR maps and source GPU catalog.
const Library = preload("res://scripts/museum/asset_library.gd")
func _init() -> void: call_deferred("run")

func run() -> void:
	var review = load("res://scenes/museum/asset_review.tscn").instantiate()
	root.add_child(review)
	var rows := []
	var only := OS.get_environment("MUSEUM_ASSET_IDS").split(",",false)
	var output := OS.get_environment("MUSEUM_ASSET_CAPTURE_DIR")
	if output.is_empty(): output="res://captures/museum-assets"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output.path_join("views")))
	for index in Library.ASSETS.size():
		var asset: Dictionary = Library.ASSETS[index]
		if not only.is_empty() and asset.id not in only: continue
		assert(ResourceLoader.exists("res://"+asset.runtime_path),asset.id)
		review.select_asset(index)
		await process_frame
		var row := {"id":asset.id,"kind":asset.kind}
		if asset.kind == "model":
			var bounds: AABB = review.visual_bounds(review.subject)
			print("ASSET_BOUNDS ",asset.id," ",bounds)
			assert(absf(bounds.position.y)<0.005,"Grounded: "+asset.id)
			assert(absf(bounds.get_center().x)<0.005 and absf(bounds.get_center().z)<0.005,"Centered: "+asset.id)
			if asset.has("expected_height_m"):
				assert(absf(bounds.size.y-asset.expected_height_m)<.005,"Baked static size survives source morph removal: "+asset.id)
			var triangles := 0
			var retained_color_map := false
			for mesh: MeshInstance3D in review.subject.find_children("*","MeshInstance3D",true,false):
				assert(mesh.scale.is_equal_approx(Vector3.ONE),"Applied mesh scale")
				for surface in mesh.mesh.get_surface_count():
					var arrays := mesh.mesh.surface_get_arrays(surface)
					triangles += arrays[Mesh.ARRAY_INDEX].size()/3 if arrays[Mesh.ARRAY_INDEX]!=null and arrays[Mesh.ARRAY_INDEX].size()>0 else arrays[Mesh.ARRAY_VERTEX].size()/3
					assert(mesh.get_active_material(surface) != null,"PBR material: "+asset.id)
					var material: Material=mesh.get_active_material(surface)
					if material is StandardMaterial3D and material.albedo_texture!=null: retained_color_map=true
					if asset.id=="monstera_plant" and material.resource_name.begins_with("Daun"):
						assert(material.albedo_texture!=null,"Nested foliage color map survives portable PBR conversion")
			if asset.id in ["venus_statue","female_bust","seated_sculpture","calathea_plant","monstera_plant"]:
				assert(retained_color_map,"Source BaseColor/diffuse maps must survive material adaptation: "+asset.id)
			assert(triangles>0 and triangles<=60000,"Static prop triangle envelope: "+asset.id)
			var shapes = review.subject.find_children("*","CollisionShape3D",true,false)
			assert(not shapes.is_empty(),"Static collision: "+asset.id)
			for shape: CollisionShape3D in shapes:
				assert(shape.shape != null and shape.get_parent() is StaticBody3D)
				assert(shape.global_basis.get_scale().is_equal_approx(Vector3.ONE),"Applied collider scale")
			row.triangles = triangles
			row.dimensions_m = [bounds.size.x,bounds.size.y,bounds.size.z]
		elif asset.kind == "material":
			var material = load("res://"+asset.runtime_path)
			assert(material is StandardMaterial3D and material.normal_enabled and material.uv1_world_triplanar)
			for texture in [material.albedo_texture,material.normal_texture,material.roughness_texture]:
				assert(texture != null and texture.get_width()==2048 and texture.get_height() in [1024,2048],"2K PBR maps: "+asset.id)
		else:
			var texture = load("res://"+asset.runtime_path)
			assert(texture.get_width()==2048 and texture.get_height()==1024,"2K HDR panorama")
		if DisplayServer.get_name() != "headless":
			review.label.hide()
			for angle in (3 if asset.kind=="model" else 1):
				review.yaw = [0.35,2.1,3.5][angle]
				review.update_camera()
				for frame in 12: await process_frame
				await RenderingServer.frame_post_draw
				assert(root.get_texture().get_image().save_png(output.path_join("views/%s-%d.png" % [asset.id,angle]))==OK)
		rows.append(row)
	var file := FileAccess.open(output.path_join("import-results.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(rows,"  "))
	file.close()
	review.free()
	await process_frame
	print("MUSEUM ASSETS PASS: %d selected resources checked; grounded static models, collision/triangle envelopes, PBR or HDR as applicable; source captures when graphical"%rows.size())
	quit()
