extends MeshInstance3D
## A visitor's resident gallery photographs share the projector's lamp.
const Plan = preload("res://scripts/museum/exposure_plan.gd")
const PAPER := preload("res://assets/textures/museum/imagination/night_herbarium.jpg")
const DWELL := 8.0
const DISSOLVE := .50
const ADVANCE_CLICK := preload("res://assets/audio/events/flashlight_on.wav")
var current_index := -1
var room_name := "Silver Archive"
var screen_size := Vector2(4.3,2.58)
var panel := 0
var library: Node
var visitor: Node3D
var wing: Node3D
var elapsed := 0.0
var slide := 0
var available_count := 0
var fade := 1.0
@onready var lamp := OmniLight3D.new()
var previous_tint := Color("d6e4f2")
var next_tint := Color("d6e4f2")
var image_material := ShaderMaterial.new()
var beam_material: ShaderMaterial
var lens_glass := StandardMaterial3D.new()
var lens_position := Vector3.ZERO
var mechanism: AudioStreamPlayer3D

func _ready() -> void:
	var surface := QuadMesh.new()
	surface.size = screen_size
	image_material.shader = preload("res://assets/shaders/archive_projection.gdshader")
	image_material.set_shader_parameter("photograph",PAPER)
	image_material.set_shader_parameter("previous",PAPER)
	image_material.set_shader_parameter("screen_ratio",screen_size.x/screen_size.y)
	surface.material = image_material
	mesh = surface
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lamp.position = Vector3(0,-screen_size.y*.22,.78)
	lamp.light_color = next_tint
	beam_material.set_shader_parameter("lamp_tint",next_tint)
	beam_material.set_shader_parameter("slide",PAPER)
	beam_material.set_shader_parameter("previous_slide",PAPER)
	lens_glass.emission_enabled = true
	lens_glass.albedo_color = Color("e8e1c9")
	lens_glass.emission = next_tint
	lens_glass.emission_energy_multiplier = 2.6
	lamp.light_energy = 2.15
	lamp.omni_range = screen_size.x*.90
	add_child(lamp)
	if panel == 0:
		mechanism = AudioStreamPlayer3D.new()
		mechanism.name = "SlideAdvance"
		mechanism.position = lens_position - position
		mechanism.stream = ADVANCE_CLICK
		mechanism.bus = GameSettings.AUDIO_BUSES.impacts
		mechanism.unit_size = 7.5
		mechanism.max_distance = 25.0
		mechanism.volume_db = -4.0
		add_child(mechanism)
	set_process(false)

func bind(source: Node, player: Node3D, owner_wing: Node3D) -> void:
	library = source
	visitor = player
	wing = owner_wing
	set_process(true)

func _process(delta: float) -> void:
	if Plan.room_at(wing.to_local(visitor.global_position)) != room_name: return
	if fade < 1.0:
		fade = minf(1.0,fade+delta/DISSOLVE)
		image_material.set_shader_parameter("dissolve",smoothstep(0,1,fade))
		beam_material.set_shader_parameter("dissolve",smoothstep(0,1,fade))
		lamp.light_color = previous_tint.lerp(next_tint,fade)
		beam_material.set_shader_parameter("lamp_tint",lamp.light_color)
		lens_glass.emission = lamp.light_color
	elapsed += delta
	var count: int = library.textures.size()
	if count == 0: return
	if elapsed < DWELL and available_count == count: return
	var advanced := elapsed >= DWELL
	if advanced:
		slide += floori(elapsed/DWELL)
		elapsed = fmod(elapsed,DWELL)
	available_count = count
	# Only textures already held by the public galleries participate. Space the
	# triptych across the collection, including when more images finish decoding.
	var indices: Array = library.textures.keys()
	indices.sort()
	var index: int = indices[(slide+panel*maxi(1,count/3))%count]
	if current_index == index: return
	if advanced and current_index >= 0 and mechanism != null and GameSettings.value("audio.impacts.enabled"):
		mechanism.play()
	current_index = index
	var texture: Texture2D = library.textures[index]
	beam_material.set_shader_parameter("previous_slide",image_material.get_shader_parameter("photograph"))
	beam_material.set_shader_parameter("slide",texture)
	beam_material.set_shader_parameter("dissolve",0.0)
	image_material.set_shader_parameter("previous",image_material.get_shader_parameter("photograph"))
	image_material.set_shader_parameter("photograph",texture)
	image_material.set_shader_parameter("dissolve",0.0)
	previous_tint = lamp.light_color
	next_tint = texture.get_meta("projection_tint",Color.WHITE)
	fade = 0.0
