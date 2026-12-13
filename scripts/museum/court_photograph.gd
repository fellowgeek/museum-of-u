extends Node3D
## A fixed archival mount for one photograph from the visitor's active album.
const APERTURE := Vector2(6.0,4.0)
var paper := StandardMaterial3D.new()
var face := MeshInstance3D.new()

func _init() -> void:
	name = "CourtPhotograph"
	paper.roughness = .88
	paper.metallic_specular = .18
	paper.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	face.name = "Print"
	face.mesh = QuadMesh.new()
	face.material_override = paper
	face.hide()
	add_child(face)

func select_from(library: Node) -> void:
	var choice := -1
	for i in library.entries.size():
		var entry: Dictionary = library.entries[i]
		if entry.get("unavailable",false): continue
		if choice < 0: choice = i
		if not entry.get("starter_copy",false):
			choice = i
			break
	paper.albedo_texture = library.textures.get(choice)
	face.visible = paper.albedo_texture != null
	if choice < 0:
		if has_meta("photo_index"): remove_meta("photo_index")
		return
	set_meta("photo_index",choice)
	var entry: Dictionary = library.entries[choice]
	var dimensions := Vector2(entry.width,entry.height)
	face.mesh.size = dimensions * minf(APERTURE.x/dimensions.x,APERTURE.y/dimensions.y)
