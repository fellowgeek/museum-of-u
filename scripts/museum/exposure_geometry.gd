extends RefCounted
## The ramps have a continuous deck and two integral parapets. Their end faces
## are clipped against the horizontal landings in the gallery's face inventory.
const Plan = preload("res://scripts/museum/exposure_plan.gd")
const GUARD_WIDTH := .15
const COPING_BASE := 1.0
const GUARD_TOP := 1.06

static func ramp(geometry: RefCounted, parent: Node3D, left: float, level: float, deck: Material,
		cheek: Material, cap: Material, start := Plan.RAMP_START, end := Plan.RAMP_END, from_y := 0.0) -> void:
	var right := left + 3.0
	var base_start := minf(from_y,level) - .24
	var base_end := level - .24
	var sill := GUARD_WIDTH
	var lip := COPING_BASE
	var profile := [Vector2(left, 0), Vector2(left, lip), Vector2(left, GUARD_TOP),
		Vector2(left+sill, GUARD_TOP), Vector2(left+sill, lip), Vector2(left+sill, 0),
		Vector2(right-sill, 0), Vector2(right-sill, lip), Vector2(right-sill, GUARD_TOP),
		Vector2(right, GUARD_TOP), Vector2(right, lip), Vector2(right, 0)]
	var front: Array[Vector3] = []
	var back: Array[Vector3] = []
	for point: Vector2 in profile:
		front.append(Vector3(point.x, point.y + from_y, start))
		back.append(Vector3(point.x, point.y + level, end))
	front[0].y = base_start
	front[-1].y = base_start
	back[0].y = base_end
	back[-1].y = base_end
	for i in profile.size():
		var j := (i+1) % profile.size()
		var normal := (back[i]-front[i]).cross(front[j]-front[i]).normalized()
		geometry.panel([front[i],back[i],back[j],front[j]], -normal,
			deck if i == 5 else (cap if minf(profile[i].y,profile[j].y) >= lip else cheek))
	# End caps meet the horizontal landings. The shared clipping pass removes
	# the contact patch and keeps the returns above and below it.
	for z in [start, end]:
		var y := from_y if z == start else level
		var direction := 1.0 if z == start else -1.0
		for x: float in [left, right-sill]:
			for band in [[0.0,lip,cheek],[lip,GUARD_TOP,cap]]:
				geometry.panel([Vector3(x,y+band[0],z),Vector3(x+sill,y+band[0],z),
					Vector3(x+sill,y+band[1],z),Vector3(x,y+band[1],z)],Vector3.BACK*direction,band[2])
		var bottom := base_start if z == start else base_end
		geometry.panel([Vector3(left,bottom,z),Vector3(right,bottom,z),Vector3(right,y,z),
			Vector3(left,y,z)],Vector3.BACK*direction,cheek)
	# Collision follows the inclined surface at both ends and along its guards.
	var body := StaticBody3D.new()
	body.name = "DescendingRamp" if level < from_y else "AscendingRamp"
	body.add_to_group("museum_floor")
	var guards := StaticBody3D.new()
	body.add_child(guards)
	for segment in [[left,right,0.0],[left,left+sill,GUARD_TOP],[right-sill,right,GUARD_TOP]]:
		var points := PackedVector3Array()
		var is_deck: bool = segment[2] == 0.0
		for x: float in [segment[0],segment[1]]:
			points.append_array(PackedVector3Array([Vector3(x,base_start if is_deck else from_y,start),
				Vector3(x,from_y+segment[2],start),Vector3(x,base_end if is_deck else level,end),
				Vector3(x,level+segment[2],end)]))
		var hull := ConvexPolygonShape3D.new()
		hull.points = points
		var shape := CollisionShape3D.new()
		shape.shape = hull
		if is_deck: body.add_child(shape)
		else: guards.add_child(shape)
	parent.add_child(body)

static func vault(geometry: RefCounted, timber: Material, trim: Material) -> void:
	var north := Plan.LOUNGE.position.y
	var south := Plan.LOUNGE.end.y
	var spring := Plan.LOUNGE_Y + 3.0
	var faces := PackedVector3Array()
	for bay in 3:
		var left := Plan.LOUNGE.position.x + bay * 4.5
		for half in [Vector2(0,.475),Vector2(.525,1)]:
			for i in 16:
				var u: float = lerpf(half.x,half.y,i/16.0)
				var v: float = lerpf(half.x,half.y,(i+1)/16.0)
				var a := Vector3(left+4.5*u, spring+.99*sin(PI*u), north)
				var b := Vector3(left+4.5*v, spring+.99*sin(PI*v), north)
				var span := Vector3.BACK * (south-north)
				var depth := Vector3.UP * .16
				var normal := span.cross(b-a).normalized()
				geometry.panel([a,b,b+span,a+span],-normal,timber)
				geometry.panel([a+depth,b+depth,b+depth+span,a+depth+span],normal,trim)
				geometry.panel([a,a+depth,b+depth,b],Vector3.FORWARD,trim)
				geometry.panel([a+span,b+span,b+span+depth,a+span+depth],Vector3.BACK,trim)
				faces.append_array(PackedVector3Array([a,b,b+span,a,b+span,a+span]))
				if i == 0 and (bay == 0 or half.x > .5):
					geometry.panel([a,a+span,a+span+depth,a+depth],Vector3.LEFT,trim)
				if i == 15 and (bay == 2 or half.y < .5):
					geometry.panel([b,b+depth,b+span+depth,b+span],Vector3.RIGHT,trim)
	geometry.lantern_collision.append(faces)
