extends RefCounted
## Local pose channels on Kiln's suspension. Each hand moves independently
## between its wrist goal and the hinge while the feet support the boiler.
var side: float = 1.
var age: int
var lift: float
var hang: float
var haul: float
var valve: float
var wind: float
var drag: float
var prep: float
var stamp: float
var crush: float
var load_arc: float
var squeeze: float
var compression: float
var brace: float
var intake: float
var fire: float
var recoil: float
var ready: float
var punch: float
var thrust: float
var skid: float
var tuck: float
var stagger: float
var hot: float
var offset: Vector3
var tilt: Vector3
var _release: float
var _tools: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]


func _shift() -> void:
	var rack: float = 4. * lift * (1. - lift) if age < -12 else 0.
	offset.x = side * (.44 * rack - .51 * ready + .42 * load_arc + .48 * stagger)
	offset.y = .72 * lift - .48 * prep - .39 * stamp - .56 * crush
	offset.y += -.7 * ready + .42 * thrust - .26 * punch - .52 * skid
	offset.y += .54 * load_arc - .29 * squeeze - .49 * compression
	offset.y += -.74 * brace + .65 * intake + .15 * recoil - .41 * stagger
	offset.z = -.47 * lift + .4 * stamp + .29 * crush
	offset.z += -.99 * ready - .42 * punch + .63 * skid + .61 * compression
	offset.z += .32 * brace + .34 * intake - .33 * fire - .63 * recoil
	tilt.x = -.33 * lift + .32 * prep + .29 * stamp + .28 * crush
	tilt.x += .41 * ready + .26 * punch + .15 * thrust - .46 * skid
	tilt.x += -.28 * load_arc + .17 * squeeze + .28 * compression
	tilt.x += .31 * brace - .41 * intake - .36 * recoil + .33 * stagger
	tilt.y = side * (.35 * rack + .52 * ready - .31 * load_arc - .39 * stagger)
	tilt.z = side * (-.26 * rack - .29 * ready - .21 * load_arc - .39 * stagger)
	offset.x += side * (.24 * hang + .42 * haul - .29 * valve + .27 * wind - .28 * drag)
	offset.y += -.24 * wind + .34 * haul - .35 * valve + .16 * drag
	offset.z += -.34 * hang - .28 * haul + .25 * valve - .21 * wind - .28 * drag
	tilt += Vector3(-.14, -.31 * side, -.12 * side) * (haul - valve)
	tilt += Vector3(.11, -.23 * side, .27 * side) * (drag - wind)


func stance(s: float) -> Vector3:
	var h: float = squeeze + .35 * brace
	var x: float = 1.21 + .5 * h + .18 * lift - .19 * ready
	var z: float = .08 + s * .29 + (s * .19 - .29) * brace - .28 * squeeze
	z += side * s * (.32 * valve + .26 * wind)
	z += side * s * .43 * ready * (1. - tuck) - 1.03 * tuck
	return Vector3(s * x, 0., z)


func tool(i: int, rest: Vector3) -> Vector3:
	var s: float = 2. * i - 1.
	var lead: float = .5 + .5 * side * s
	var press := Vector3(s * 3.41, .89, 2.61 + s * .16)
	var fist := Vector3(s * 2.91, 4.46 + .56 * lead, 1.28 + .48 * lead)
	fist += Vector3(.47 * s, .16 - .73 * lead, -.47 + .84 * lead) * hang
	var set_back := Vector3(s * (2.99 - lead * .71), 1.15 + 1.17 * lead, -2.02 + 3.78 * lead)
	set_back += Vector3(s * .53, .69 - .52 * lead, -.49) * wind
	var ram := Vector3(s * (1.16 + .86 * skid), 1.08 + .07 * thrust, 1.47 + .63 * skid)
	var at: Vector3 = rest.lerp(Vector3(3.04 * s, .92, .57), prep) + (fist - rest) * lift
	at += (Vector3(s * 3.04, .89, 1.55) - rest) * stamp
	at += (set_back - rest) * ready + (ram - rest) * punch
	# Arc around the retracting foot and keep both rams close on the charge.
	at += Vector3(s * 1.71, 1.19 - .31 * lead, 1.09 - .74 * lead) * (4. * ready * punch)
	# Carry a stopped ram clear of the boiler while the broken pose loads.
	if age <= DuelFighter3D.RUSH_TICKS:
		at += Vector3(s * .53, .59, .87) * (4. * punch * (1. - punch) * _release)
	else:
		at += Vector3(s * .51, .44, .42) * (4. * punch * (1. - punch))
	var vent_wind: float = 4. * brace * (1. - brace)
	press += Vector3(.66 * s, 2.56 + lead, -.85) * vent_wind
	at = at.lerp(press, brace).lerp(_tools[i], squeeze)
	at += Vector3(s * .57, 1.42 + .83 * lead, -1.33) * load_arc
	if age <= DuelPattern3D.CLOSE:
		var recoil_arc: float = _release * smoothstep(2., 10., age)
		at += Vector3(s * .95, .75, .59) * (4. * squeeze * (1. - squeeze) * recoil_arc)
	else:
		# Unfold the wrists outwards before drawing them back past the knees.
		at += Vector3(s * 1.18, .79, .77) * (4. * squeeze * (1. - squeeze))
	at.y -= .31 * compression
	at += Vector3(.64 * s, .37 + 1.06 * lead, .62 - 1.83 * lead) * haul
	at += Vector3(.32 * s, .86 * (1. - lead), .41 + .47 * lead) * valve
	at += Vector3(.73 * s, 1.34 * (1. - lead) + .27, -.72 * lead) * drag
	return at


func shoulder(i: int, joint: Vector3, at: Vector3) -> Vector3:
	var s: float = 2. * i - 1.
	var rise := Vector3(s * 2.79, 2.83 + .31 * lift - .36 * crush, 1.13)
	rise.y = maxf(at.y + 1.54, rise.y)
	var bearing: Vector3 = joint.lerp(rise, lift + stamp)
	bearing = bearing.lerp(Vector3(s * 2.67, 2.85, at.z * .91), ready)
	bearing = bearing.lerp(Vector3(s * 2.06, 3.21 - .46 * skid, .24), punch)
	var press := Vector3(s * 2.92, 2.43 + .51 * intake + .21 * recoil, 1.54 + s * .15)
	var target := Vector3(s * (3.77 - 1.23 * compression), 3.42 - .42 * compression, 1.49)
	target += Vector3(s * .72, .6, -.8) * load_arc
	var hinge: Vector3 = bearing.lerp(press, brace).lerp(target, squeeze)
	hinge += Vector3(s * .41, .18, .63 - s * side * .74) * (haul + valve * .51)
	# Maintain clearance between the collars and the press's upper lugs.
	hinge.y = maxf(at.y + 1.68, hinge.y)
	return hinge


static func link(part: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var axis: Vector3 = b - a
	var side_axis: Vector3 = axis.cross(Vector3.BACK).normalized()
	part.transform = Transform3D(Basis(side_axis, axis, side_axis.cross(axis).normalized()), a)
