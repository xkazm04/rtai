class_name FinaleMotion
extends RefCounted
## Body track in screen art pixels at the native scale. Keep the existing arena clock.
## A negative fold still uses the actor's exact last print, then 0..1 walks its fall sheet.

const SPAN: int = 60

var shift: Vector2
var landed: int
var lift: float
var turn: float
var fold: float = -1.0
var heading: float
var dip: float
var _sign: float
var _speed: Vector2
var _dir: Vector2
var _metal: bool
var _step: bool
var _t: float


static func sample(cue: FinaleCue, age: int) -> FinaleMotion:
	var m: FinaleMotion = FinaleMotion.new()
	m._t = clampf(age, 0, SPAN)
	m._metal = cue.machine
	m._step = cue.carried
	m._sign = cue.side
	m._dir = cue.forward
	m._speed = cue.velocity.limit_length(4.0)
	m.heading = cue.facing.angle()
	if cue.fixed:
		m._mount(cue.family)
		return m
	match cue.family:
		&"impact":
			m._break_stride(cue.weapon)
		&"heavy":
			m._unload(cue.weapon)
		&"claw":
			m._pivot()
		&"blade":
			m._release(cue.weapon)
		&"electric":
			m._lock(cue.weapon)
		&"fire":
			m._seize()
		&"energy":
			m._power_down(cue.weapon)
	m.turn *= m._sign
	return m


func _break_stride(weapon: StringName) -> void:
	var snap: float = _arc(0, 3, 11)
	var burst: bool = weapon in [&"machine_pistol", &"assault_rifle", &"assault-rifle", &"gatling"]
	var delay: int = 0
	if burst:
		delay = 9 if weapon == &"gatling" else 5
		snap = _arc(0, 3, 7) + _arc(5, 8, 14) * 0.83
		if delay > 5:
			snap += _arc(11, 14, 19) * 0.58
	elif weapon == &"gloria":
		snap = _arc(0, 4, 16)
		delay = 4
	if _step:
		shift = _speed * 4.0 * _ramp(0, 15)
		var skip: float = _arc(6 + delay, 9 + delay, 16 + delay)
		turn = snap * 0.19 + skip * 0.31
		lift = skip * (4.0 if _metal else 2.0)
		shift.y -= lift
		dip = snap * 0.13 + skip * 0.19
		_fall(13 + delay, 25 + delay)
	else:
		turn = snap * (0.13 if _metal else 0.29)
		dip = snap * (0.27 if _metal else 0.08)
		shift = _dir * 4.0 * _ramp(0, 6)
		_fall(6 + delay, (17 if _metal else 21) + delay)


func _unload(weapon: StringName) -> void:
	var land: float = 21.0 if _step else 14.0
	var power: float = 1.0
	if weapon == &"hand_cannon":
		power = 0.68
		land -= 2.0
	elif weapon == &"mini_nuke":
		power = 1.16
		land += 3.0
	landed = roundi(land)
	var arc: float = _arc(0, land * 0.44, land) * power
	var rock: float = _arc(land, land + 3, land + 9)
	shift = _dir * (23.0 if _step else 12.0) * _ramp(0, land + 4)
	shift += _speed * 1.6 * _ramp(0, land)
	lift = arc * (20.0 if _step else 6.0) + rock * (4.0 if _metal else 1.0)
	shift.y -= lift
	turn = arc * (0.51 if _metal else 0.67) - rock * 0.12
	dip = _arc(land - 2, land, land + 4) * 0.22
	_fall(land * 0.48, land + 2)


func _pivot() -> void:
	var pull: float = _arc(0, 4, 10)
	var spin: float = _arc(4, 12, 25)
	turn = -pull * 0.23 + spin * (0.74 if _step else 0.43)
	heading += _sign * (_ramp(4, 15) * (2.3 if _step else 1.3))
	shift = _dir * (-3.0 * pull + (18.0 if _step else 6.0) * _ramp(5, 28))
	shift += _speed * 2.0 * _ramp(3, 18)
	dip = 0.16 * _arc(11, 17, 26) if _metal else 0.0
	_fall(10, 22 if _step else 26)


func _release(weapon: StringName) -> void:
	var saw: bool = weapon == &"chainsaw"
	var cut: float = 18.0 if weapon == &"plasma_sword" else 10.0
	if saw:
		cut = 22.0
		turn = sin(_t * 1.3) * _arc(0, 4, cut) * 0.10
	shift = _speed * 2.0 * _ramp(0, 8)
	turn += _arc(cut - 3, cut + 4, cut + 12) * (-0.34 if _step else 0.31)
	dip = _arc(cut - 3, cut, cut + 8) * (0.30 if _metal else 0.16)
	_fall(cut + 2, cut + (10.0 if _step else 16.0))


func _lock(weapon: StringName) -> void:
	var lock: float = 13.0 if _step else 19.0
	if weapon == &"electro_baton":
		lock += 5.0
	elif weapon == &"claw_shock":
		lock -= 3.0
	dip = -0.10 * _arc(0, 2, lock) + 0.25 * _arc(lock, lock + 4, lock + 9)
	turn = -0.13 * _arc(0, 2, 8)
	if weapon == &"claw_shock":
		turn += 0.27 * _arc(5, lock, lock + 6)
	shift = _speed * (2.7 if _metal else 1.6) * _ramp(lock - 5, lock + 4)
	_fall(lock + 4, lock + (14.0 if _metal else 11.0))


func _seize() -> void:
	var limp: float = 0.6 if _metal else 1.0
	shift = _speed * 3.2 * _ramp(0, 23)
	turn = limp * (_arc(0, 6, 14) * 0.26 - _arc(9, 18, 28) * 0.24)
	dip = 0.18 * _ramp(6, 19) * (1.0 - _ramp(27, 39))
	_fall(24 if _step else 17, 45 if _step else 39)


func _power_down(weapon: StringName) -> void:
	var hang: float = 26.0 if _step else 18.0
	var cycles: float = 0.58
	if weapon == &"ray_gun":
		hang += 6.0
		cycles = 0.0
	elif weapon == &"plasma_rifle":
		hang -= 4.0
		cycles = 0.22
	shift = _speed * 1.7 * _ramp(0, hang)
	lift = (14.0 if _step else 8.0) * _ramp(0, 8) * (1.0 - _ramp(hang, hang + 8))
	shift.y -= lift
	turn = sin(_t * cycles) * _arc(0, 7, hang) * (0.17 if _metal else 0.08)
	_fall(hang, hang + 13)


func _mount(family: StringName) -> void:
	var span: Vector2 = {
		&"impact": Vector2(4, 14),
		&"heavy": Vector2(2, 10),
		&"claw": Vector2(7, 22),
		&"blade": Vector2(13, 23),
		&"electric": Vector2(17, 29),
		&"fire": Vector2(20, 46),
		&"energy": Vector2(25, 36)
	}[family]
	if family == &"claw":
		heading += _sign * 1.4 * _ramp(1, 12)
	if family == &"heavy" and _t >= 11 and _t < 16:
		fold = 0.48
		return
	_fall(span.x, span.y)


func _fall(begin: float, end: float) -> void:
	if _t >= begin:
		fold = clampf((_t - begin) / (end - begin), 0.0, 1.0)


func _arc(a: float, b: float, c: float) -> float:
	return _ramp(a, b) * (1.0 - _ramp(b, c))


func _ramp(a: float, b: float) -> float:
	return smoothstep(a, b, _t)
