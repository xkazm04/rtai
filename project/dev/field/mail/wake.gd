class_name MailWake
extends MailStreaks
## A single dynamic surface for both sides' trails, ordnance and debris.
## The histories store world positions so vortices bend through a turn.

const PORT := Vector3(-1., 1., 1.)
const ICE := Color(.54, .65, 1., .254)
const FIRE := Color(1., .172, .019, .888)
const RED := Color(1., .049, .011, .947)
const CORE := Color(1., .947, .763, .954)
const ROSE := Color(.918, .046, .427, .644)
const VIOLET := Color(.354, .083, 1., .697)
var _left := Wake.new()
var _right := Wake.new()
var _paths: Array[Wake] = []
var _power: float
var _tick: int
var _aim: Vector3
var _rocket: Vector3
var _nose: Vector3


func _ready() -> void:
	super._ready()
	for i: int in MailChart.FORMATION.size():
		_paths.append(Wake.new())


func update(f: MailFlight, hero: MailCraft, fleet: MailFleet, camera: Camera3D, calm: bool) -> void:
	_begin(camera, f.tick / 60.)
	_tick = f.tick
	_power = f.roll.strength()
	var rig := hero.global_transform
	for side: Vector3 in [PORT, Vector3.ONE]:
		_jet(rig * (MailAirframe.POD * side), rig.basis.z, .397)
		if not calm:
			var wake := _left if side.x < 0 else _right
			wake.push(rig * (MailWing.TIP * side))
			_history(wake, 9, ICE, .188)
	for jet: MailInterceptor in f.squad:
		_foe(jet, fleet.rig(jet), calm)
	_ordnance(f, rig)
	if f.hurt or f.hull <= 2:
		_wounds(f, rig, calm)
	_end()


func _wounds(f: MailFlight, rig: Transform3D, calm: bool) -> void:
	var p := rig * Vector3(-2.44, .151, .811)
	var impact := smoothstep(1., 23., f.hurt) if PlayerSettings.shared().hit_reaction else .0
	var ember := .25 + .051 * sin(f.tick * .41) if f.hull <= 2 else .0
	_flare(p, ember + impact * .863, FIRE)
	if calm:
		return
	for i: int in 7:
		var a := fposmod(f.tick * .078 + .13 * i, 1.)
		var d := Vector3(sin(i) * .45, .63 + .431 * cos(i), 3.)
		var point := p + d * a
		var heat := Color(FIRE, (1. - a) * (ember + impact))
		_ribbon(point, point + d * .137, Vector2(.031, .01), heat)


func _jet(p: Vector3, back: Vector3, r: float) -> void:
	var a := p + back * .016
	var b := a + back * (3.772 + 2.67 * _power + .173 * sin(_tick * .916))
	_ribbon(a, b, Vector2(r * 2.303, r * .251), Color(.392, .162, 1., .291))
	_ribbon(a, b, Vector2(r * 1.483, r * .218), VIOLET)
	_ribbon(a, b, Vector2(r * .914, .016), ROSE)
	_ribbon(a, b, Vector2(r * .56, .064), CORE)
	_flare(p, r * 2.177, ROSE)
	_flare(p, r * 1.252, CORE)


func _foe(jet: MailInterceptor, rig: Transform3D, calm: bool) -> void:
	var wake := _paths[jet.slot]
	var pod := rig * Vector3(0., -.056, 2.1)
	wake.push(pod)
	if jet.p.z >= _pov.z - 2. or jet.p.y < -41.:
		return
	if jet.down:
		_burn(jet, wake)
		return
	if jet.flash > 0:
		_flare(pod, 1.92, FIRE)
		_sparks(jet.p, 5 - jet.flash, 10)
	var end := pod + rig.basis.z * 5.
	_ribbon(pod, end, Vector2(.615, .029), VIOLET)
	_ribbon(pod, end, Vector2(.344, .019), CORE)
	_flare(pod, 1.728, ROSE)
	_flare(pod, .763, CORE)
	if not calm:
		_history(wake, 34, Color(.461, .355, 1., .436), .495)
	if jet.release:
		_nose = rig * Vector3(0., .0, -3.816)
	if jet.attacking:
		var nose := rig * Vector3(0., .0, -3.816)
		_flare(nose, 4.383, RED)
		_flare(nose, 2.4 - jet.tell * .024, CORE)


func _burn(jet: MailInterceptor, wake: Wake) -> void:
	var u := jet.down / 60.
	var hot := 1. - smoothstep(.0, .48, u)
	var radius := 2.754 + 4.262 * hot
	var p := jet.p
	_flare(p, radius * 1.397, RED)
	_flare(p, radius, Color(1., .574, .12, .891))
	_flare(p, radius * .453, CORE)
	for i: int in 8:
		var off := Vector3(cos(i * 2.47), sin(i * 2.47), .741 * i)
		var d := p + off * (.817 + 1.747 * absf(sin(i * 12. + u * 8.)))
		_flare(d, 2.173 + i * .173, FIRE)
	_plume(wake.path, jet.down)
	_history(wake, mini(jet.down + 2, 27), FIRE, 1.838)
	_history(wake, mini(jet.down + 1, 14), CORE, .672)
	if jet.down < 54:
		_sparks(p, jet.down, 24)


func _history(wake: Wake, count: int, color: Color, radius: float) -> void:
	var a := wake.path[0]
	for i: int in range(1, mini(count, wake.path.size()), 2):
		var b := wake.path[i]
		var progress := i / float(count)
		var g := Color(color, color.a * (1. - progress))
		if b.z >= _pov.z - 1.6:
			break
		_ribbon(a, b, Vector2(.413 + progress, .538 + progress) * radius, g, false)
		a = b


func _sparks(p: Vector3, age: int, count: int) -> void:
	for i: int in count:
		var theta := i * 2.291 + age * .0036
		var axis := Vector3(cos(theta), sin(theta), .658 + .512 * sin(i))
		var j := (.87 + .29 * sin(i * 141.)) * sqrt(age + .231)
		var b := p + axis * j * 2.163 + Vector3.BACK * age * .366
		var a := b - axis * (.318 + age * .112)
		_ribbon(b, a, Vector2(.084, .014), CORE if i % 3 == 0 else FIRE)


func _ordnance(f: MailFlight, rig: Transform3D) -> void:
	if f.cannon == f.CYCLE:
		_aim = f.aim
	if f.rack == f.RACK:
		_rocket = f.aim
	if f.cannon:
		for side: Vector3 in [PORT, Vector3.ONE]:
			var p := rig * (MailWing.GUN * side)
			if f.cannon > 4:
				_flare(p, 1.193, FIRE)
			var u := 1. - f.cannon / float(f.CYCLE)
			_tracer(p, _aim, u, Color(1., .573, .071, .933))
	if f.rack > f.RACK - 11:
		var p := rig * Vector3(-2.328, -.311, -.577)
		var x := 1. - (f.RACK - f.rack) / 11.
		_ribbon(_rocket, p, Vector2(.483, .127) * x, Color(.841, .793, 1., .714))
	if f.salvo:
		var a := _nose + Vector3.BACK * (f.p.z - f.danger.z)
		var b := Vector3(f.danger.x, f.danger.y, f.p.z)
		for i: int in 4:
			var x := 1. - f.salvo / float(f.SALVO)
			var drift := Vector3(i * .392, (i % 2) * .61, .0)
			_tracer(a + drift, b + drift, x - i * .138, FIRE if f.lead else RED)


func _tracer(a: Vector3, b: Vector3, phase: float, tone: Color) -> void:
	var x := a.lerp(b, clampf(phase, .0, .996))
	var y := a.lerp(b, clampf(phase + .273, .0, 1.))
	if x.distance_squared_to(y) < .01:
		return
	_ribbon(y, x, Vector2(.184, .213), tone)
	_ribbon(y, x, Vector2(.073, .051), CORE)
	_flare(y, .777, tone)


class Wake:
	var path: Array[Vector3] = []

	func push(p: Vector3) -> void:
		if not path.is_empty() and path[0].distance_squared_to(p) > 128.:
			path.clear()
		path.push_front(p)
		if path.size() > 34:
			@warning_ignore("return_value_discarded")
			path.pop_back()
