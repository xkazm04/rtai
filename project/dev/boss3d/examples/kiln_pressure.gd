extends RefCounted
## Curves for the presses. Active fist centres are sampled from the collision
## pattern. The rig interpolates between poses only outside the dangerous span.
var brace: float = 0.
var squeeze: float = 0.
var load_arc: float = 0.
var compression: float = 0.
var fire: float = 0.
var stagger: float = 0.
var lift: float = 0.
var pitch: float = 0.
var hot: float = 0.
var walk: Vector2
var _feet_cycle: float = 0.
var _tools: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _release: float = 0.


func update(d: DuelState3D, yaw: float) -> void:
	var allowed: bool = d.tick >= d.INTRO and not d.ended() and not d.broken
	var u: float = clampf(1. - float(d.left) / d.duration, 0., 1.)
	var age: int = -d.left
	if allowed and d.move.id == &"clamp":
		_close(d, yaw, u, age)
	else:
		squeeze = move_toward(squeeze, 0., .094)
		compression = move_toward(compression, 0., .13)
		load_arc = 0.
	if allowed and d.move.id == &"vent":
		_bellows(u, age)
	else:
		brace = move_toward(brace, 0., .094)
		fire = move_toward(fire, 0., .13)
	if not allowed or d.move.id not in [&"clamp", &"vent"]:
		stagger = move_toward(stagger, 0., .12)
		_release = 0.
	var travel: Vector2 = d.stride.rotated(yaw)
	if d.move.id == &"rush" and age <= d.RUSH_TICKS:
		travel = Vector2.ZERO
	walk = walk.lerp(travel.limit_length(3.) / 3., .24)
	_feet_cycle = fposmod(_feet_cycle + travel.length() * SimClock.TICK_DT * 3.5, TAU)
	hot = maxf(squeeze, brace)
	lift = -.18 * squeeze + .27 * load_arc - .61 * brace + .19 * _release - .35 * stagger
	pitch = -.15 * load_arc + .22 * compression + .28 * brace - .21 * _release + .26 * stagger


func _close(d: DuelState3D, yaw: float, u: float, age: int) -> void:
	var spread: float = smoothstep(.02, .84, u)
	load_arc = 4. * spread * (1. - spread)
	squeeze = spread * (1. - smoothstep(20., 46., age))
	for i: int in 2:
		var p: Vector2 = d.pattern.clamp_at(i, clampi(age, 0, DuelPattern3D.CLOSE))
		var center: Vector2 = d.boss if age <= DuelPattern3D.CLOSE else d.pattern.origin
		var local: Vector2 = (p - center).rotated(yaw)
		var s: float = 2. * i - 1.
		var off := Vector3(s * .95, .88, -1.02) * 4. * (1. - spread)
		_tools[i] = Vector3(local.x, 1.22, local.y) + off
	compression = smoothstep(2., 16., age) * (1. - smoothstep(17., 29., age))
	_release = smoothstep(16., 21., age) * (1. - smoothstep(21., 31., age))
	stagger = smoothstep(24., 38., age) * (1. - smoothstep(41., 60., age))


func _bellows(u: float, age: int) -> void:
	brace = smoothstep(.08, .72, u) * (1. - smoothstep(48., 78., age))
	fire = smoothstep(-3., 2., age) * (1. - smoothstep(38., 43., age))
	_release = smoothstep(-2., 4., age) * (1. - smoothstep(4., 15., age))
	stagger = smoothstep(39., 53., age) * (1. - smoothstep(61., 81., age))


func tool(i: int, rest: Vector3) -> Vector3:
	var s: float = 2. * i - 1.
	var plant := Vector3(s * 2.88, .89, 1.86 + s * .21)
	var at: Vector3 = rest.lerp(plant, brace).lerp(_tools[i], squeeze)
	at.y -= .21 * compression
	return at


func shoulder(i: int, joint: Vector3) -> Vector3:
	var s: float = 2. * i - 1.
	var press := Vector3(s * 2.74, 2.64, .75 + s * .15)
	var target := Vector3(s * (3.74 - .99 * compression), 3.46 - .31 * compression, 1.53)
	target += Vector3(s * .72, .41, -.8) * load_arc
	return joint.lerp(press, brace).lerp(target, squeeze)


func foot_offset(i: int) -> Vector3:
	var s: float = 2. * i - 1.
	var step: float = _feet_cycle + i * PI
	var foot := Vector3(s * .44 * hot, 0., s * .39 * brace)
	if walk.length_squared() > .001:
		foot.y = .31 * maxf(0., sin(step)) * walk.length()
	return foot - DuelKit3D.at(walk) * (.44 * cos(step))


static func link(part: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var axis: Vector3 = b - a
	var side: Vector3 = axis.cross(Vector3.BACK).normalized()
	part.transform = Transform3D(Basis(side, axis, side.cross(axis).normalized()), a)
