extends RefCounted
## One detached wing. Only the CPU bake runs on the worker. Scene instances,
## physics shapes and mesh uploads are installed on the main thread.
const Builder = preload("res://scripts/museum/gallery_builder.gd")
const Garden = preload("res://scripts/museum/outdoor_garden.gd")
const MAIN_BUDGET_USEC := 2500
var coord: Vector2i
var builder := Builder.new()
var tasks: Array[Callable] = []
var worker: Thread
var requests: Dictionary = {}
var baked := false
var started := Time.get_ticks_usec()

func _init(at: Vector2i, seed_value: int, sunlight: Vector3, models: Dictionary, immediate: bool) -> void:
	coord = at
	builder.prop_scenes = models
	tasks = builder.preparation(at.y,seed_value,sunlight)
	if immediate: return
	var ids: Array = []
	if builder.plan.annex >= 0:
		ids.append_array(Builder.SCULPTURE_COLLECTIONS[posmod(at.y+posmod(seed_value-1930,3),3)])
	if builder.planting != null:
		ids.append(Garden.GARDEN_WORKS[posmod(builder.woodland_seed,Garden.GARDEN_WORKS.size())])
	for id: String in ids:
		if models.has(id) or requests.has(id): continue
		var path := Builder.prop_path(id)
		if ResourceLoader.load_threaded_request(path,"PackedScene")==OK: requests[id] = path

func assets_ready(immediate: bool) -> bool:
	for id in requests.keys():
		var path: String = requests[id]
		if not immediate and ResourceLoader.load_threaded_get_status(path)==ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			continue
		var scene := ResourceLoader.load_threaded_get(path) as PackedScene
		if scene != null: builder.prop_scenes[id] = scene
		requests.erase(id)
	return requests.is_empty()

func advance(immediate: bool) -> bool:
	if not assets_ready(immediate): return false
	var deadline := Time.get_ticks_usec()+MAIN_BUDGET_USEC
	while immediate or Time.get_ticks_usec()<deadline:
		if not tasks.is_empty():
			var task: Callable = tasks.pop_front()
			task.call()
			continue
		if baked: return true
		if not immediate and worker == null:
			worker = Thread.new()
			if worker.start(builder.bake,Thread.PRIORITY_LOW)==OK: return false
			worker = null
		if worker != null:
			if not immediate and worker.is_alive(): return false
			worker.wait_to_finish()
			worker = null
		else:
			builder.bake()
		baked = true
		tasks = builder.installation()
	return false

func discard(immediate: bool) -> bool:
	if not assets_ready(immediate): return false
	if worker != null:
		if not immediate and worker.is_alive(): return false
		worker.wait_to_finish()
		worker = null
	tasks.clear()
	builder.wing.free()
	return true
