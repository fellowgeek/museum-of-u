extends RefCounted
## Seated eye positions in the imported furniture's local coordinates, facing +Z.
const EYE_POSITIONS := {
	"carved_bench": Vector3(0, 1.42, 0.06),
	"marina_bench": Vector3(0, 1.34, 0.0),
	"hardwood_park_bench": Vector3(0, 1.27, 0.05),
	"mid_century_lounge_chair": Vector3(0, 1.23, 0.07),
	"modern_arm_chair_01": Vector3(0, 1.27, 0.06),
	"sofa_03": Vector3(0, 1.29, 0.09),
}

static func target(camera: Camera3D, player: CollisionObject3D) -> Node3D:
	var from := camera.global_position
	var to := from - camera.global_basis.z * 2.2
	var query := PhysicsRayQueryParameters3D.create(from, to, player.collision_mask, [player.get_rid()])
	var hit := camera.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty(): return null
	var node := hit.collider as Node3D
	while node != null:
		if EYE_POSITIONS.has(_model_id(node)): return node
		node = node.get_parent_node_3d()
	return null

static func eye_position(seat: Node3D) -> Vector3:
	return seat.to_global(EYE_POSITIONS[_model_id(seat)])

static func _model_id(node: Node3D) -> String:
	return node.scene_file_path.get_file().get_basename()
