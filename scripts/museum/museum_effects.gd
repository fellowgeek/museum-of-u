extends Node
## Retains the application/VR presentation interface with neutral photographic color.
const Screening = preload("res://scripts/museum/screening_room.gd")
var screen_layer: CanvasLayer
var gallery_environment: Environment
var manager: MuseumManager
var supports_court_reflections := RenderingServer.get_current_rendering_method() == "forward_plus"
var woodland_weight := -1.0
var active_mist: FogVolume
var sun: DirectionalLight3D
var gallery_sunlight: float
var outdoor_weight := -1.
const GALLERY_AIR := Color(.76,.79,.82)
const WOODLAND_AIR := Color("c4d4c5")

func configure(environment: Environment, _settings: Dictionary={}) -> void:
	gallery_environment = environment
	manager = get_parent().get_node("ChunkManager")
	environment.ssr_max_steps = 48
	environment.ssr_depth_tolerance = .16
	environment.fog_enabled=bool(GameSettings.value("environment.fog.enabled"))
	environment.fog_density=.0008
	environment.fog_light_color=GALLERY_AIR
	environment.fog_light_energy=.35
	environment.fog_sky_affect=0.0
	environment.volumetric_fog_enabled=false
	environment.volumetric_fog_density=0.0
	environment.volumetric_fog_length=74.0
	environment.volumetric_fog_anisotropy=.54
	environment.volumetric_fog_ambient_inject=.48
	environment.volumetric_fog_sky_affect=0
	woodland_weight = -1.0
	environment.ssao_enabled=bool(GameSettings.value("environment.ssao.enabled"))
	sun = get_parent().get_node("Sun")
	var shadows := bool(GameSettings.value("lighting.shadows_enabled"))
	sun.shadow_enabled = shadows
	if shadows: sun.light_cull_mask |= Screening.DRAW_LAYER
	else: sun.light_cull_mask &= ~Screening.DRAW_LAYER
	# Without shadow maps the sun reaches through solid walls. Keep a soft key
	# for sculpture modeling and project the overhead openings onto the floors.
	gallery_sunlight = 1.28 if shadows else .34
	sun.light_energy = gallery_sunlight
	outdoor_weight = -1.
	for wing in get_parent().get_node("ChunkManager")._active_chunks.values():
		for floor_material: ShaderMaterial in wing.get_meta("daylight_floors"):
			floor_material.set_shader_parameter("shadowless", not shadows)

func _process(_delta: float) -> void:
	if gallery_environment == null: return
	var viewport := get_viewport()
	var camera := viewport.get_camera_3d()
	var garden: Node3D = manager.outdoor_garden_at(camera.global_position) if camera != null else null
	var reflect_court := false
	var desktop_effects: bool = supports_court_reflections and not viewport.use_xr and GameSettings.value("render.quality") != "low"
	if desktop_effects and garden != null:
		var pool: Node3D = garden.get_node("ReflectingPool")
		var range_m := 20.0 if gallery_environment.ssr_enabled else 18.0
		reflect_court = pool.global_position.distance_squared_to(camera.global_position) < range_m*range_m
	if gallery_environment.ssr_enabled != reflect_court:
		gallery_environment.ssr_enabled = reflect_court
	var daylight := 0.
	var weight := 0.
	if garden != null:
		var local := garden.to_local(camera.global_position)
		var outdoors := smoothstep(-1.,.25,local.y) * (1.-smoothstep(6.,12.,local.y))
		daylight = smoothstep(0.,17.,local.x) * outdoors
		if gallery_environment.fog_enabled: weight = smoothstep(9.,29.,local.x) * outdoors
	# Preserve the gallery key and the shadowless fallback. The bright patches
	# under the canopy are independent of the visitor's fog preference.
	if daylight != outdoor_weight:
		outdoor_weight = daylight
		sun.light_energy = gallery_sunlight * (1.+.42*daylight) if sun.shadow_enabled else gallery_sunlight
	var mist: FogVolume = garden.get_node_or_null("WoodlandMist") if garden != null and desktop_effects else null
	if mist != active_mist:
		if is_instance_valid(active_mist): active_mist.visible = false
		active_mist = mist
		woodland_weight = -1.0
	var volume := mist != null and weight > .015
	if volume: mist.material.set_shader_parameter("eye",camera.global_position)
	if absf(weight-woodland_weight)<.002 and (weight!=0 or woodland_weight==0) and gallery_environment.volumetric_fog_enabled==volume: return
	woodland_weight = weight
	if mist != null:
		mist.visible = volume
		mist.material.set_shader_parameter("strength",weight)
	gallery_environment.volumetric_fog_enabled = volume
	gallery_environment.fog_density = lerpf(.0008,.0021 if desktop_effects else .0045,weight)
	gallery_environment.fog_light_color = GALLERY_AIR.lerp(WOODLAND_AIR,weight)
	gallery_environment.fog_light_energy = lerpf(.35,.78,weight)
	gallery_environment.fog_sun_scatter = .21*weight
