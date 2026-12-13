extends SceneTree

func _init() -> void:
	call_deferred("run")

func box(size: Vector3, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var bounds := BoxShape3D.new()
	bounds.size = size
	shape.shape = bounds
	body.add_child(shape)
	body.position = pos
	root.add_child(body)

func run() -> void:
	box(Vector3(20, 0.2, 20), Vector3(0, -0.1, 0))
	box(Vector3(3, 0.2, 3), Vector3(0, 1.45, 0))
	var player = load("res://scenes/player/player.tscn").instantiate()
	player.position = Vector3(0, 0.02, 0)
	player.get_node("CollisionShape3D").shape = player.get_node("CollisionShape3D").shape.duplicate()
	player.get_node("CollisionShape3D").shape.height = 1.1
	player.get_node("CollisionShape3D").position.y = 0.55
	root.add_child(player)
	Input.action_press("crouch")
	for i in range(30): await physics_frame
	assert(not player.can_stand(), "Standing must detect the low ceiling")
	Input.action_release("crouch")
	for i in range(30): await physics_frame
	assert(player._is_crouching, "Release under a ceiling must retain crouch")
	assert(player.collision_shape.shape.height < 1.12)
	assert(player.neck.position.y < 1.0)
	player.position.x = 4.0
	for i in range(40): await physics_frame
	assert(player.can_stand(), "The floor must not prevent standing")
	assert(not player._is_crouching)
	assert(player.collision_shape.shape.height > 1.79)
	print("PASS: crouch release remains collision-safe beneath a 1.35 m ceiling and stands after exiting")
	player.free()
	quit()
