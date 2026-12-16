extends Node3D
## A small, reusable pool of rivets, lens plates, tires and the tug's distraught face.
const COUNT := 13
var _parts: Array[MeshInstance3D] = []
var _born: int = -100
var _origin: Transform3D
var _toward: float
var _speed: float
var _power: float
var _tug: bool


func build(ink: Material) -> void:
	var cast := preload("res://dev/field/exit/cargo_cast.gd").new()
	var tire: Mesh = ExitCast04.new().wheel()
	var visor: Mesh = cast.distress()
	var drum: Mesh = _make_shard()
	for i: int in COUNT:
		var mesh: Mesh = drum
		if i < 2:
			mesh = tire if i else visor
		var part := ExitCast04.mount(self, mesh, ink)
		part.visible = false
		_parts.append(part)


func _make_shard() -> Mesh:
	var a := ExitCast04.new()
	a.box(Vector3.ZERO, Vector3(.269, .157, .307), ExitCast04.ORANGE, .028)
	a.box(Vector3(.043, 0, 0), Vector3(.069, .165, .313), ExitCast04.SHELL, .013)
	a.drum(Vector3(-.052, .075, 0), .051, .055, ExitCast04.INK)
	return a.finish()


func sync(race: ExitChase04, pose: Transform3D, calm: bool) -> void:
	if race.impact == 34 and race.contact != &"rail":
		_born = race.tick
		_toward = race.contact_side
		_tug = race.contact == &"tug"
		_power = race.severity
		_speed = race.speed * (.508 if calm else 1.)
		_origin = pose
		_origin.origin = pose * Vector3(_toward * .941, 1.04, -1.276)
	var age: int = race.tick - _born
	if age > 59:
		return
	for i: int in COUNT:
		var p := _parts[i]
		var active: bool = (_tug or i > 1) and (not calm or i < 4)
		p.visible = active and age < 59
		if p.visible:
			_fling(p, i, age * SimClock.TICK_DT, calm)


func _fling(p: MeshInstance3D, i: int, t: float, calm: bool) -> void:
	var dir: float = _toward if i % 3 != 1 else -_toward
	var x: float = dir * (5.2 + sin(i * 14.) * 3.) * t
	var lift: float = 11.6 - 4.1 * absf(sin(i * 3.86))
	var y: float = lift * t * (.743 + .257 * _power) - 13. * t * t
	var z: float = -(.3 + .47 * absf(cos(i * 7.1))) * _speed * t
	var move := Vector3(x, maxf(-.83, y), z)
	var life: float = 1. - smoothstep(.741, .973, t)
	p.transform = _origin
	p.position = _origin * move
	var spin: float = t * (.32 if calm else 1.)
	p.rotate_object_local(Vector3.UP, spin * (2.1 if i == 0 else 6.4))
	p.rotate_object_local(Vector3.BACK, dir * spin * (1.9 if i == 0 else 9.2))
	p.rotate_object_local(Vector3.RIGHT, spin * (.13 if i == 0 else 11.6))
	p.scale = Vector3.ONE * maxf(.012, life * (1. if i < 2 else .62 + .42 * sin(i * 8.6)))
