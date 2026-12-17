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
var _left := Wake.new()
var _right := Wake.new()
var _paths: Array[Wake] = []
var _vane: Array[Wake] = []
var _aim: Vector3
var _rocket: Vector3
var _nose: Vector3


func _ready() -> void:
	super._ready()
	for i: int in MailChart.FORMATION.size():
		_paths.append(Wake.new())
		_vane.append(Wake.new())
		_vane.append(Wake.new())


func update(f: MailFlight, hero: MailCraft, fleet: MailFleet, camera: Camera3D, calm: bool) -> void:
	_begin(camera, f.tick / 60., f.target)
	var rig := hero.global_transform
	for side: Vector3 in [PORT, Vector3.ONE]:
		_flare(rig * (MailAirframe.POD * side), .746, Color(.983, .078, .164, .477))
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
		var s := -1. if jet.hp % 2 else 1.
		var at := rig * Vector3((1.21 + .328 * (jet.hp % 5)) * s, .1, .414)
		_flare(at, 1.849, FIRE)
		_sparks(at, 5 - jet.flash, 11)
		if jet.ace:
			_flare(at, .872, CORE)
			_sparks(at - Vector3.UP * .681, 5 - jet.flash, 9)
	if jet.ace:
		for side: int in [-1, 1]:
			var p := rig * Vector3(side * .993, -.042, 2.2)
			_flare(p, 1.057, Color(1., .416, .053, .379))
			_flare(p, .373, CORE)
	_flare(pod, 1.39, ROSE)
	_flare(pod, .711, CORE)
	if not calm:
		_history(wake, 34, Color(.461, .355, 1., .384), .463)
		_vortices(jet, rig)
	if jet.release:
		_nose = rig * Vector3(0., .0, -3.816)
	if jet.attacking:
		var nose := rig * Vector3(0., .0, -3.816)
		_flare(nose, 4.383, RED)
		_flare(nose, 2.4 - jet.tell * .024, CORE)


func _vortices(jet: MailInterceptor, rig: Transform3D) -> void:
	var turn := smoothstep(13., 47., jet.velocity.length())
	var thickness := .077 + turn * .047 if jet.ace else .077 * turn
	var strength := turn * .147 + (.076 if jet.ace else .0)
	for i: int in 2:
		var stream := _vane[jet.slot * 2 + i]
		var side := PORT if i == 0 else Vector3.ONE
		stream.push(rig * (MailWing.TIP * side))
		if strength > .05:
			_history(stream, 12, Color(.461, .557, .916, strength), thickness)


func _burn(jet: MailInterceptor, wake: Wake) -> void:
	var u := jet.down / 60.
	var hot := 1. - smoothstep(.0, .48, u)
	var p := jet.p
	var close := smoothstep(6., 15., _pov.z - p.z)
	var radius := (1.551 + 3.803 * hot) * close
	_flare(p, radius * 1.462, Color(RED, .671))
	_flare(p, radius, Color(1., .574, .12, .891))
	_flare(p, radius * .453, CORE)
	for i: int in 4:
		var off := Vector3(cos(i * 2.47), sin(i * 2.47), .741 * i)
		var d := p + off * (.817 + 1.747 * absf(sin(i * 12. + u * 8.)))
		_flare(d, (1.717 + i * .114) * close, Color(FIRE, .651))
	_plume(wake.path, jet.down)
	_history(wake, mini(jet.down + 2, 27), FIRE, 1.231)
	_history(wake, mini(jet.down + 1, 14), CORE, .672)
	if jet.down < 54:
		_sparks(p, jet.down, 38)
		_fireball(p, jet.down, jet.slot)
		if jet.ace:
			_scatter(jet)


func _scatter(jet: MailInterceptor) -> void:
	var age := float(jet.down)
	var plume := sqrt(age + .217)
	for i: int in 11:
		var theta := 4.12 * i
		var d := Vector3(cos(theta), sin(theta), .336 + .333 * sin(1.43 * i))
		var v := d * (2.31 + cos(i) * 1.12)
		var point := jet.p + v * plume + Vector3.BACK * .278 * age
		var scale := (1. - smoothstep(26., 51., age)) * smoothstep(11., 27., _pov.z - point.z)
		if scale < .021:
			continue
		var ember := Color(FIRE, .913 * scale)
		_ribbon(point, point - v * (.86 + .028 * age), Vector2(.147, .037), ember)
		_flare(point, .837, ember)
		var soot := Color(.716, .557, .361, .72 * scale)
		_puff(point - v * .31, 1.314, soot)


func _sparks(p: Vector3, age: int, count: int) -> void:
	for i: int in count:
		var theta := i * 2.291 + age * .0036
		var axis := Vector3(cos(theta), sin(theta), .658 + .512 * sin(i))
		var j := (.87 + .29 * sin(i * 141.)) * sqrt(age + .231)
		var b := p + axis * j * 2.163 + Vector3.BACK * age * .366
		var a := b - axis * (.318 + age * .112)
		var d := _pov.z - b.z
		var strength := (1. - smoothstep(13., 49., age)) * smoothstep(4., 23., d)
		if strength > .02:
			var spark := CORE if i % 3 == 0 else FIRE
			_ribbon(b, a, Vector2(.062, .012), Color(spark, spark.a * strength))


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
