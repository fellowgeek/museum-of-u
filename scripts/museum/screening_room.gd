extends RefCounted
## Restrict the exterior fill to light that can reach an enclosed projection room.
const Plan = preload("res://scripts/museum/exposure_plan.gd")
const DRAW_LAYER := 1 << 1
const SKY_VISIBILITY := .16
var finishes: Dictionary[Material,Material] = {}
var occlusion: ImageTexture

func _init() -> void:
	var mask := Image.create_empty(1,1,false,Image.FORMAT_L8)
	mask.fill(Color(SKY_VISIBILITY,SKY_VISIBILITY,SKY_VISIBILITY))
	occlusion = ImageTexture.create_from_image(mask)

static func contains(at: Vector3) -> bool:
	var horizontal := Vector2(at.x,at.z)
	# Include the shell thickness so an interior wall and its fixtures agree.
	if Plan.ARCHIVE.grow(.25).has_point(horizontal):
		return at.y >= Plan.COURT_Y-.25 and at.y <= Plan.COURT_Y+3.21
	if Plan.CINEMA.grow(.25).has_point(horizontal):
		return at.y >= Plan.CINEMA_Y-.25 and at.y <= -.64
	return Plan.UPPER_CINEMA.grow(.25).has_point(horizontal) and at.y >= Plan.LOUNGE_Y-.31 and at.y <= Plan.LOUNGE_Y+7.21

func finish(original: Material) -> Material:
	if finishes.has(original): return finishes[original]
	var local: Material = original.duplicate()
	if local is BaseMaterial3D:
		# Occlude the broad sky fill while allowing the lamps to model upholstery,
		# metallic housings and wood. Preserve any occlusion authored into the asset.
		if local.ao_enabled: local.disable_ambient_light = true
		else:
			local.ao_enabled = true
			local.ao_texture = occlusion
			local.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	elif local is ShaderMaterial:
		for uniform in local.shader.get_shader_uniform_list():
			if uniform.name == "sky_visibility":
				local.set_shader_parameter("sky_visibility",SKY_VISIBILITY)
				break
	local.set_meta("screening_room",true)
	finishes[original] = local
	return local

func fit_model(model: Node3D) -> void:
	var parts := model.find_children("*","MeshInstance3D",true,false)
	if model is MeshInstance3D: parts.append(model)
	for part: MeshInstance3D in parts:
		if part.mesh == null: continue
		part.layers = DRAW_LAYER
		if part.material_override != null:
			part.material_override = finish(part.material_override)
			continue
		for surface in part.mesh.get_surface_count():
			var material := part.get_active_material(surface)
			if material != null: part.set_surface_override_material(surface,finish(material))

static func bounce(parent: Node3D, at: Vector3, tint: Color, energy: float, reach: float) -> void:
	var fill := OmniLight3D.new()
	fill.position = at
	fill.light_color = tint
	fill.light_energy = energy
	fill.light_specular = .12
	fill.light_cull_mask = DRAW_LAYER
	fill.omni_range = reach
	fill.omni_attenuation = .45
	parent.add_child(fill)
