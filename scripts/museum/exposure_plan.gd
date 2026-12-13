extends RefCounted
## Wing-zero coordinates, measured from the Arrival Gallery's entrance wall.
const COURT_Y := -4.5
const LOUNGE_Y := 6.0
const RAMP_START := -6.0
const RAMP_END := -30.0
const LOUNGE := Rect2(3, -42, 13.5, 12)
const UPPER_CINEMA := Rect2(9,-66,18,18)
const UPPER_LOBBY := Rect2(10.5,-48,6,6)
const COURT := Rect2(-9, -42, 18, 12)
const ARCHIVE := Rect2(-18, -42, 9, 12)
const CONCRETE_COURT := Rect2(-18,-75,27,33)
const CINEMA := Rect2(-18,-93,27,18)
const CINEMA_Y := -7.5

static func excavations(gate: Vector3) -> Array[Rect2]:
	# The cut passes through the retaining walls. The darkroom keeps its earth roof.
	var holes: Array[Rect2] = []
	for bounds: Rect2 in [Rect2(-6.21,-29.9,12.42,24.0),Rect2(-9.1,-42.12,18.2,12.22),
			Rect2(-18.10,-69.1,27.2,20.0)]:
		holes.append(Rect2(Vector2(gate.x,gate.z)-bounds.end,bounds.size))
	return holes

static func room_at(at: Vector3) -> String:
	var point := Vector2(at.x, at.z)
	if at.y >= LOUNGE_Y-.25:
		if UPPER_CINEMA.has_point(point): return "Lantern Cinema"
		if UPPER_LOBBY.has_point(point): return "Lantern Vestibule"
	if CINEMA.has_point(point) and at.y < -.5: return "Camera Obscura"
	if CONCRETE_COURT.has_point(point) and at.y < 1.0: return "Negative Court"
	if at.y >= LOUNGE_Y - .25 and LOUNGE.has_point(point): return "Afterimage Sky Lounge"
	if ARCHIVE.has_point(point) and at.y < -.9: return "Silver Archive"
	if COURT.has_point(point): return "Aperture Court"
	if absf(at.x) <= 6 and at.z < 0 and at.z >= RAMP_END:
		if at.z < RAMP_START and at.y < -2 and at.x > -3 and at.x < 3: return "Aperture Court"
		return "Lightwell"
	return ""
