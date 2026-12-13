extends RefCounted
## Small, shared woodland meshes. Dimensions are in metres at the median plant size.

static func begin(material: Material) -> SurfaceTool:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(material)
	return surface

static func blade_material(wind: float, fade_start: float) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://assets/shaders/woodland_blades.gdshader")
	material.set_shader_parameter("wind",wind)
	material.set_shader_parameter("fade_start",fade_start)
	return material

static func point(surface: SurfaceTool, at: Vector3, normal: Vector3, color: Color, exposure: float) -> void:
	surface.set_color(Color(color,exposure))
	surface.set_normal(normal)
	surface.add_vertex(at)

static func fescue() -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1717
	var surface := begin(blade_material(.11,21.))
	for i in 32:
		var angle := i*2.39996
		var out := Vector3(cos(angle),0,sin(angle))
		var side := out.cross(Vector3.UP)
		var base := out*rng.randf_range(.015,.16)
		var normal := (out*.55 + Vector3.UP).normalized()
		var h := rng.randf_range(.09,.29)
		var width := side.rotated(Vector3.UP,rng.randf_range(-.82,.82))*rng.randf_range(.003,.008)
		var bend := out*rng.randf_range(.085,.24)
		var root := Color(.067,.093,.027)
		var leaf := Color(.11,.19,.041).lerp(Color(.38,.36,.095),rng.randf())
		var knee := base + Vector3.UP*h*.72 + bend*.30
		var end := base + Vector3.UP*h + bend
		var k := i*5
		point(surface,base-width,normal,root,0.)
		point(surface,base+width,normal,root,0.)
		point(surface,knee-width*.62,normal,leaf*.74,.62)
		point(surface,knee+width*.62,normal,leaf*.74,.62)
		point(surface,end,normal,leaf,1.)
		for index in [0,1,2,1,3,2,2,3,4]: surface.add_index(k+index)
	return surface.commit()

static func sapling() -> ArrayMesh:
	# Slender new shoots carry pairs of the same baked maple sprays as the canopy.
	var rng := RandomNumberGenerator.new()
	rng.seed = 514
	var wood := begin(blade_material(.025,47.))
	var foliage := ShaderMaterial.new()
	foliage.shader = preload("res://assets/shaders/woodland_needles_leaves.gdshader")
	foliage.set_shader_parameter("spray",preload("res://assets/models/museum/woodland/ahorn_tree_spray.png"))
	foliage.set_shader_parameter("understory",true)
	foliage.set_shader_parameter("amplitude",.025)
	foliage.set_shader_parameter("pigment",Vector3(.89,1.09,.77))
	var leaves := begin(foliage)
	var card := 0
	for i in 13:
		var angle := i*2.39996
		var out := Vector3(cos(angle),0,sin(angle))
		var side := out.cross(Vector3.UP)
		var foot := out*rng.randf_range(.0,.12)
		var reach := rng.randf_range(.10,.62)
		var shoot := out*reach + Vector3.UP*(rng.randf_range(.74,1.28)-.64*reach)
		var bark := Color(.093,.066,.029)
		for j in 4:
			var t := j / 3.
			var mid := foot + shoot*t
			var width := side*lerpf(.014,.003,t)
			point(wood,mid-width,out,bark,t)
			point(wood,mid+width,out,bark,t)
			if j == 0: continue
			var k := i*8 + j*2
			for index in [-2,-1,0,-1,1,0]: wood.add_index(k+index)
			for sign_z: float in [-1.,1.]:
				var extension := (out*.65 + side*sign_z + Vector3.UP*rng.randf_range(-.4,.95)).normalized()
				var across := extension.cross(Vector3.UP).normalized().rotated(extension,rng.randf_range(-.92,.92))
				var normal := across.cross(extension).normalized()
				var length := rng.randf_range(.23,.48)
				for uv: Vector2 in [Vector2.ZERO,Vector2.DOWN,Vector2.RIGHT,Vector2.ONE]:
					leaves.set_uv(uv)
					leaves.set_normal(normal)
					leaves.add_vertex(mid + length*(uv.x*extension+(uv.y-.5)*across*.85))
				for index in [0,1,2,1,3,2]: leaves.add_index(card*4+index)
				card += 1
	var mesh := wood.commit()
	leaves.commit(mesh)
	return mesh

static func fallen_leaf() -> ArrayMesh:
	# A curled edge and central fold keep the sunlit and shaded halves distinct.
	var leaf := begin(blade_material(0.,10.))
	for i in 5:
		var t := i*.25
		var w := sin(PI*t)*.034
		var rib := Vector3((t-.5)*.139,.001+.014*pow(2.*t-1.,2.),0.)
		for j: int in [-1,0,1]:
			var color := Color(.34,.137,.029) if j else Color(.54,.26,.072)
			point(leaf,rib+Vector3(.005*j,.28*w*absf(j),w*j),(Vector3.UP-Vector3.BACK*.34*j).normalized(),color,.89)
		if i == 0: continue
		for index in [-3,-2,0,0,-2,1,-2,-1,1,1,-1,2]: leaf.add_index(i*3+index)
	return leaf.commit()
