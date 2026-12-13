extends RefCounted
## An enclosed upper-floor cinema reached through the lounge's light trap.
const Plan = preload("res://scripts/museum/exposure_plan.gd")
const Y := Plan.LOUNGE_Y
const CEILING := Y + 6.90
var wing: RefCounted
var decor: RefCounted
var plum: ShaderMaterial
var midnight: ShaderMaterial
var carpet := ShaderMaterial.new()

func install(owner: RefCounted, furnishings: RefCounted) -> void:
	wing = owner
	decor = furnishings
	plum = wing.plaster("50343d")
	midnight = wing.plaster("292833")
	carpet.shader = preload("res://assets/shaders/cinema_carpet.gdshader")
	vestibule()
	shell()
	stage()
	auditorium()
	ceiling_lantern()

func vestibule() -> void:
	var top := Y+3.18
	wing.slab(10.50,16.50,-48,-42,Y-.26,Y,carpet,true)
	wing.slab(10.30,10.50,-47.76,-42.20,Y,top,plum)
	wing.slab(16.50,16.70,-47.76,-42.20,Y,top,plum)
	wing.slab(10.30,12,-42.20,-42,Y,top,plum)
	wing.slab(15,16.70,-42.20,-42,Y,top,plum)
	wing.slab(12,15,-42.20,-42,Y+2.56,top,plum)
	wing.slab(10.30,16.70,-47.76,-42,top,top+.22,decor.dark_wood)
	# The entrance faces a lit motion study. Visitors turn around its left edge.
	wing.slab(13.64,16.50,-45.18,-44.98,Y,top,midnight)
	wing.slab(13.59,13.64,-45.18,-44.98,Y+.11,top-.10,wing.brushed)
	decor.print_on_wall(Vector3(15.08,Y+1.56,-44.98),1.67,decor.BIRD)
	decor.sconce(Vector3(10.5,Y+1.88,-45.93),PI*.5)
	wing.light(Vector3(14.85,Y+2.51,-43.70),"ffd9a5",1.12,4.0)

func shell() -> void:
	wing.slab(9,27,-66,-48,Y-.30,Y,carpet,true)
	wing.slab(8.76,9,-66.24,-48,Y,CEILING,midnight)
	wing.slab(27,27.24,-66.24,-48,Y,CEILING,midnight)
	wing.slab(9,27,-66.24,-66,Y,CEILING,plum)
	wing.slab(8.76,11,-48,-47.76,Y,CEILING,plum)
	wing.slab(13.65,27.24,-48,-47.76,Y,CEILING,plum)
	wing.slab(11,13.65,-48,-47.76,Y+2.72,CEILING,plum)
	wing.slab(8.76,27.24,-66.24,-47.76,CEILING,CEILING+.30,midnight)
	# The elevated hall bears on columns outside the triangular opening below.
	for z in [-49.1,-57.0,-64.7]:
		for x in [10.07,25.96]:
			wing.cylinder(Vector3(x,-.60,z),Vector3(x,Y-.44,z),.23,wing.limestone,true)
			wing.cylinder(Vector3(x,Y-.44,z),Vector3(x,Y-.30,z),.34,wing.brushed)

func stage() -> void:
	wing.slab(9.28,26.72,-66,-63.88,Y,Y+.18,decor.dark_wood)
	wing.slab(9.23,26.77,-66,-63.82,Y+.18,Y+.205,wing.brushed)
	wing.slab(9.23,26.77,-66,-63.82,Y+.205,Y+.27,midnight,true)
	var size := Vector2(12.0,5.05)
	var center := Vector3(18,Y+3.10,-65.84)
	wing.slab(11.91,24.09,-66,-65.865,center.y-size.y*.5-.08,center.y+size.y*.5+.08,wing.brushed)
	for x in [10.62,25.38]:
		decor.curtain(Vector3(x,Y+3.14,-65.61),Vector2(2.50,5.62),0,Color("852f42"))
	# A stepped Art Deco cornice frames the screen above the masking curtains.
	for i in 3:
		var low := Y+6.0+i*.136
		wing.slab(9.21+i*.49,26.79-i*.49,-66,-65.51-i*.08,low,low+.085,decor.dark_wood)
		wing.slab(9.21+i*.49,26.79-i*.49,-65.51-i*.08,-65.48-i*.08,low+.045,low+.075,wing.brushed)
	var booth := Vector3(18,Y,-49.16)
	wing.slab(17.34,18.66,-49.7,-48.60,Y,Y+.14,wing.brushed)
	wing.slab(17.42,18.58,-49.62,-48.67,Y+.14,Y+1.73,decor.dark_wood)
	wing.model(wing.PROJECTOR,booth+Vector3.UP*1.73,PI)
	wing.project("Lantern Cinema",center,size,0,booth+Vector3(.05,1.85,-.19))
	# A walnut reredos catches the lens light when looking back from the stage.
	wing.slab(15.53,20.47,-48.11,-48,Y+.12,Y+4.85,decor.dark_wood)
	for x in [15.74,16.02,19.98,20.26]:
		wing.slab(x-.024,x+.024,-48.145,-48.11,Y+.24,Y+4.68,wing.brushed)
	for x in [15.86,20.14]:
		decor.sconce(Vector3(x,Y+2.75,-48.15),PI,.68)
	var fan_base := Vector3(18,Y+2.36,-48.15)
	for i in range(-5,6):
		var direction := Vector3.UP.rotated(Vector3.BACK,i*.116)
		wing.cylinder(fan_base+direction*.28,fan_base+direction*(2.08-.04*abs(i)),.017,wing.brushed)

func auditorium() -> void:
	for z in [-58.65,-54.75]:
		for x in [12.75,18.,23.25]:
			wing.model(decor.SOFA,Vector3(x,Y,z),PI)
	for side in [-1,1]:
		var wall_x := 9.0 if side < 0 else 27.0
		var yaw := PI*.5 if side < 0 else -PI*.5
		for z in [-61.30,-56.55,-51.80]:
			decor.curtain(Vector3(wall_x-.09*side,Y+2.92,z),Vector2(2.62,4.8),yaw,Color("59333e"))
			decor.sconce(Vector3(wall_x,Y+2.08,z+1.75),yaw,.68)
		# Continuous brass and walnut picture rails run above the fabric bays.
		var x0 := 9.0 if side < 0 else 26.82
		wing.slab(x0,x0+.18,-64.95,-49.10,Y+5.65,Y+5.82,decor.dark_wood)
		wing.slab(x0,x0+.18,-64.95,-49.10,Y+5.82,Y+5.86,wing.brushed)
	for z in [-60.00,-56.05,-52.10]:
		for x in [10.30,15.35,20.65,25.70]:
			wing.slab(x-.135,x+.135,z-.054,z+.054,Y,Y+.016,wing.brushed)
			wing.slab(x-.102,x+.102,z-.029,z+.029,Y+.016,Y+.021,decor.opal)
	# The low, warm coves light the walls while the center of the room stays dark.
	for x in [11.1,24.9]:
		wing.light(Vector3(x,Y+3.35,-56.5),"e8a377",.32,4.8)
	wing.light(Vector3(18,Y+3.65,-50.0),"e7b48c",.26,3.6)
	wing.Screening.bounce(wing.root,Vector3(18.,Y+3.65,-58.8),Color("dcc3ac"),.16,13.)

func ceiling_lantern() -> void:
	var glass: StandardMaterial3D = wing.finish("d1b38c",.10,.49)
	glass.emission_enabled = true
	glass.emission = Color("e9b77f")
	glass.emission_energy_multiplier = .26
	for z in [-54.0,-60.2]:
		var center := Vector3(18,CEILING-.78,z)
		for i in 4:
			var spoke := Vector3.RIGHT.rotated(Vector3.UP,i*PI*.5+PI*.25)
			wing.cylinder(center+spoke*.78,center+spoke*1.13+Vector3.UP*.78,.014,wing.brushed)
		wing.cylinder(center-Vector3.UP*.07,center,.93,decor.dark_wood)
		wing.cylinder(center-Vector3.UP*.09,center-Vector3.UP*.07,.91,wing.brushed)
		wing.cylinder(center-Vector3.UP*.23,center-Vector3.UP*.09,.70,glass)
		wing.cylinder(center-Vector3.UP*.259,center-Vector3.UP*.23,.72,wing.brushed)
		wing.cylinder(center-Vector3.UP*.34,center-Vector3.UP*.259,.39,glass)
		wing.cylinder(center-Vector3.UP*.365,center-Vector3.UP*.34,.17,wing.brushed)
		wing.light(center+Vector3.UP*.25,"e2b187",.28,3.0)
