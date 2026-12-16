class_name CloudStunt03
extends RefCounted
## A short contact pose hold plays inside the existing recovery. The input,
## initiative and sound clocks never stop. Impact age is exactly zero on cue.
const HOLD: Array[int] = [2, 4, 0, 6, 4, 3, 3]

var at: Vector3
var yaw: float
var pitch: float
var roll: float
var brace: float
var load_up: float
var release: float
var recoil: float
var ward: float
var link: float
var scrap: float
var hurt: float
var mourn: float
var turn: float
var clock: float
var _point: Vector3
var _birth: Vector3
var _time: float
var _contact: float
var _air: float


static func beat(d: CloudBattle03) -> float:
	var t: float = d.age - d.contact
	if d.stage != d.Stage.CAST or t <= 0.:
		return t
	var stay: int = HOLD[d.kind] + int(d.perfect and d.kind != d.Action.COVER)
	var span: int = d.duration - d.contact
	return maxf(0., t - stay) * span / (span - stay)


static func frame(d: CloudBattle03) -> float:
	return d.tick + (beat(d) + d.contact - d.age)


func play(d: CloudBattle03, id: int, aim: Vector3) -> void:
	clock = frame(d) * SimClock.TICK_DT + id * 2.39
	_time = beat(d)
	var act: bool = d.stage == d.Stage.CAST
	var mine: bool = act and d.actor == id
	if not mine or _time <= 0.:
		_point = aim
	var f: float = smoothstep(0, 8, d.age) if mine else 0.
	var span: float = d.duration - d.contact
	var rush: float = 22 if d.kind == d.Action.STRIKE else 29
	var delay: float = 8 if d.kind == d.Action.SCRAP else 3
	load_up = f * (1. - smoothstep(-rush, -9., _time))
	release = f * smoothstep(-rush, -1., _time) * (1. - smoothstep(delay, span - 5., _time))
	recoil = f * sin(PI * clampf(_time / 28., 0., 1.))
	ward = release if d.kind == d.Action.COVER else 0.
	link = release if d.kind == d.Action.LINK else 0.
	scrap = release if d.kind == d.Action.SCRAP else 0.
	var threat: bool = act and d.actor == d.FOE and (d.kind == d.Action.TIDE or d.victim == id)
	brace = (
		smoothstep(-27, -5, _time) * (1. - smoothstep(3, 19, _time))
		if threat and d.hp[id] > 0
		else 0.
	)
	hurt = sin(PI * clampf(_time / 24., 0., 1.)) if act and d.change[id] < 0 else 0.
	var end: bool = d.stage == d.Stage.END
	mourn = smoothstep(9, 58, d.age) if end and not d.healed else 0.
	turn = smoothstep(16, 87, d.age) if end else 0.
	_birth = CloudFighter03.HOME[id]
	_contact = 0. if d.kind == d.Action.COVER else f * smoothstep(-30, 0, _time)
	_air = release - ward
	_flight(id)


func _flight(id: int) -> void:
	var travel: Vector3 = _point - _birth
	var facing: float = atan2(travel.x, travel.z)
	var h: float = clampf(.62 * load_up + .97 * release + .19 * brace + turn * .59, 0., 1.)
	yaw = lerp_angle(CloudFighter03.YAW[id], facing, h)
	pitch = .086 * brace - .194 * hurt
	roll = 0.
	at = _birth + travel.normalized() * (.137 * load_up - .34 * hurt)
	match id:
		0:
			_dash(travel)
		1:
			_glide(travel)
		2:
			_wheel(travel)
	at.y += .052 * hurt
	if id < 2:
		var clearance: float = clampf((at.y - .018) / .813, 0., 1.)
		pitch *= clearance
		roll *= clearance
	yaw += .224 * mourn - .08 * brace


func _dash(travel: Vector3) -> void:
	var back: float = smoothstep(2., 39., _time) * _contact
	var sweep: float = sin(back * PI)
	var side: Vector3 = Vector3.UP.cross(travel).normalized()
	var distance: float = travel.length()
	var reach: float = clampf(1. - 1.86 / maxf(1., distance), .49, .808)
	var stretch: float = sin(_air * PI)
	at += travel * (reach * _air) - travel.normalized() * (.382 * load_up + recoil * .57)
	at += side * (stretch * .63 + .727 * _air - 1.672 * sweep)
	at.y += stretch * .847 - .452 * _air + .355 * sweep + .683 * scrap
	yaw += .531 * recoil - .446 * scrap
	pitch += .236 * _air - .353 * recoil
	roll += .217 * stretch - .394 * recoil - .5 * scrap


func umbrella(node: MeshInstance3D, body: Basis, cheer: float) -> void:
	var angle := Vector3(
		-.319 - 1.597 * release - .68 * (link + scrap) - .16 * cheer,
		.53 * release,
		.289 + .109 * (link + scrap)
	)
	var base := Basis.from_euler(angle)
	var side: Vector3 = body.inverse() * Vector3(-.72, .674, .184)
	var to := Basis(Quaternion(Vector3.DOWN, side.normalized()))
	node.basis = base.slerp(to, smoothstep(.454, .946, link))


func _glide(travel: Vector3) -> void:
	at += Vector3.UP * (.16 + .075 * sin(clock * 2.1) + .67 * link + 1.12 * scrap - .18 * load_up)
	at += travel.normalized() * (.714 * _air + .522 * scrap - .294 * recoil)
	pitch += -.213 * link - .171 * scrap + .117 * recoil
	roll += .189 * load_up - .336 * scrap - .214 * link
	yaw -= 1.692 * link + .574 * scrap + .62 * ward


func _wheel(travel: Vector3) -> void:
	var spin: float = smoothstep(-26., -1., _time) if link + scrap > 0. else 0.
	at += (
		travel * (.671 * _air + .111 * scrap)
		- travel.normalized() * (.324 * load_up + .425 * recoil)
	)
	at.y += sin(_air * PI) * (.94 if _time < 0. else .369) - .317 * _air
	at.y += .714 * scrap
	roll += .237 * scrap - .153 * recoil
	pitch += TAU * spin - 1.144 * (link + scrap) + .251 * _air
	yaw += .616 * scrap - .231 * recoil


func join_leg(part: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var axis: Vector3 = b - a
	var z: Vector3 = Vector3.RIGHT.cross(axis).normalized()
	part.transform = Transform3D(Basis(axis.cross(z).normalized(), axis, z), a)


func spread(
	wings: Array[MeshInstance3D], skirt: MeshInstance3D, strength: float, cheer: float, reach: float
) -> void:
	for i: int in 2:
		var s: float = i * 2. - 1.
		wings[i].position = Vector3(s * .163, .216, -.265)
		wings[i].rotation.y = s * .374 + (PI if i == 0 else 0.)
		wings[i].rotation.z = (-.075 + .127 * sin(clock * 2.09) + strength * .846 + .453 * cheer)
		wings[i].scale.x = .843 + .157 * strength
	skirt.rotation.x = .168 + .112 * sin(clock * 2.) + .385 * reach
