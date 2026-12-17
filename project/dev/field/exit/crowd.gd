extends RefCounted
## Groups of adult performers at parade crossings. Read the player's approach
## once on alarm. A committed escape can put a runner into an oncoming lane.
const LOOK := 76.
const ACTIVE := 36
const RELOAD := 119
var horn: int = 0
var horns: int = 0
var first_horn: int = 0
var first_wheel_hit: int = 0
var rival_hits: int = 0
var crushed: int = 0
var runs := PackedByteArray()
var count: int = 0
var hits: int = 0
var dodges: int = 0
var alarm: int = 0
var burst: int = 0
var side: float = 0.
var s := PackedFloat32Array()
var x := PackedFloat32Array()
var route := PackedInt32Array()
var kind := PackedInt32Array()
var flee := PackedFloat32Array()
var impact := PackedInt32Array()
var launch := PackedFloat32Array()
var height := PackedFloat32Array()
var _tumble := preload("res://dev/field/exit/tumble.gd").new(ACTIVE)
var _next: int = 0
var _index: int = 0


func _init() -> void:
	@warning_ignore("return_value_discarded")
	runs.resize(ACTIVE)
	@warning_ignore("return_value_discarded")
	s.resize(ACTIVE)
	@warning_ignore("return_value_discarded")
	x.resize(ACTIVE)
	@warning_ignore("return_value_discarded")
	route.resize(ACTIVE)
	@warning_ignore("return_value_discarded")
	kind.resize(ACTIVE)
	@warning_ignore("return_value_discarded")
	flee.resize(ACTIVE)
	@warning_ignore("return_value_discarded")
	impact.resize(ACTIVE)
	@warning_ignore("return_value_discarded")
	launch.resize(ACTIVE)
	@warning_ignore("return_value_discarded")
	height.resize(ACTIVE)
	s.fill(-99.)


## A runner in the predicted lane, with time left to clear the wheel path.
## The instrument warns earlier than the pilot acts, to allow a human input.
func horn_window(car: ExitChase04, reach: float) -> bool:
	if horn > 0:
		return false
	var lane: float = car.x + .21 * car.slide
	for i: int in count:
		var ahead: float = s[i] - car.s
		if route[i] != car.route or impact[i] > 0:
			continue
		if ahead > 10. and ahead < reach and absf(x[i] - lane) < 3.2:
			return true
	return false


func step(car: ExitChase04, sound: bool = false) -> void:
	if car.tick == 0 or not car.rivals.pack.bodies[0].ready:
		car.rivals.pack.begin(car)
	horn = maxi(0, horn - 1)
	if sound and not horn:
		horn = RELOAD
		horns += 1
		if horns == 1:
			first_horn = car.tick
	alarm = maxi(0, alarm - 1)
	burst = maxi(0, burst - 1)
	while car.s + LOOK > _crossing():
		_spawn(_crossing(), _next)
		_next += 1
	for i: int in count:
		if impact[i] > 0:
			_tumble.scatter(i, car)
		elif s[i] > -90.:
			if s[i] < car.s - 7.:
				if car.route == route[i]:
					dodges += 1
				s[i] = -99.
			else:
				_run(i, car)


func _crossing() -> float:
	return 27. + _next * 52.3 + sin(_next * 4.12) * 11.6


func _spawn(at: float, group: int) -> void:
	if absf(at - ExitRoad04.FORK) < 22. or absf(at - ExitRoad04.JOIN) < 22.:
		return
	var road: int = 1 if group % 2 == 0 else -1
	var dir: float = -1. if group % 3 == 2 else 1.
	if group % 2 == 0:
		dir *= -1.
	var place: float = -dir * (3.4 + sin(group * 16.) * 2.2)
	for j: int in 4 + group % 3:
		var i: int = _index
		_index = (_index + 1) % ACTIVE
		count = mini(ACTIVE, count + 1)
		s[i] = at + j * 2.21
		x[i] = clampf(place + dir * (2.2 - j * 1.05), -6.8, 6.8)
		route[i] = road if ExitRoad04.split(at) else 0
		flee[i] = .0
		impact[i] = 0
		height[i] = .0
		_tumble.reset_slot(i)
		runs[i] = 0
		kind[i] = (group + j) % 3


func _run(i: int, car: ExitChase04) -> void:
	var delta_s: float = s[i] - car.s
	var clear: bool = horn == RELOAD and delta_s < 36.
	var near: float = minf(delta_s, s[i] - maxf(car.rivals.pink, car.rivals.cyan))
	if near > 22.4 + 8.3 * sin(i * 7.8) and not clear:
		return
	if flee[i] == 0. or clear:
		var dir: float = 1. if x[i] >= car.x + .21 * car.slide else -1.
		if clear:
			flee[i] = dir * 7.28
		else:
			if i % 4 == 1:
				dir *= -1.
			flee[i] = dir * (3.2 + sin(i * 1.44) * 1.55)
		if alarm == 0:
			alarm = 52
	var width: float = ExitHull04.lane_scale(s[i], route[i])
	var old: float = x[i]
	x[i] = clampf(old + flee[i] * car.DT / width, -7.43, 7.43)
	_check(car, i, old)


func _check(car: ExitChase04, i: int, old: float) -> void:
	var pack := car.rivals.pack
	var first := Vector2(ExitHull04.NO_CONTACT, 0.)
	var owner: int = -1
	var before := Vector2.ZERO
	var after := Vector2.ZERO
	for id: int in 3:
		var at: float = car.s if id == 0 else car.rivals.dist(id - 1)
		var deck: int = car.route if id == 0 else car.rivals.route(id - 1)
		if absf(s[i] - at) > 5.6 or deck != route[i]:
			continue
		if before == Vector2.ZERO:
			before = ExitHull04.plan(pack.road.point(s[i], deck, old))
			after = ExitHull04.plan(pack.road.point(s[i], deck, x[i]))
		var hit: Vector2 = pack.bodies[id].person(before, after)
		if hit.x <= 1. and hit.x < first.x:
			first = hit
			owner = id
	if owner == -1:
		return
	x[i] = lerpf(old, x[i], first.x)
	if owner == 0:
		_hit(car, i, first.y)
	else:
		impact[i] = 1
		rival_hits += 1
		launch[i] = 36.2
		flee[i] = 6.1 if first.y >= 0. else -6.1


func _hit(car: ExitChase04, i: int, dx: float) -> void:
	impact[i] = 1
	if absf(dx) > 1.21 and absf(dx) < 1.77:
		runs[i] = 1
		crushed += 1
		if crushed == 1:
			first_wheel_hit = car.tick
	hits += 1
	burst = 44
	side = 1. if dx > 0. else -1.
	launch[i] = car.speed * (.94 + .073 * cos(i * 12.))
	flee[i] = side * (4.8 + 1.6 * sin(i * 13.))
	car.grip.speed = maxf(ExitGrip04.MIN_SPEED, car.speed - 1.97)
	car.dash = 0
	car.charge = 0.
