class_name SilentShot06
extends RefCounted
## No hidden aim roll. Cargo stops the shot. Rear and point-blank hits
## bypass armour. Enemies can answer once each patrol phase.
const REACH := 8.6
const GRIP := 1.82
const LAUNCH := 19
const HIT := 24
const END := 55

var age: int = -1
var aim: int = -1
var incoming: bool = false
var blade: bool = false
var power: int = 0
var origin := Vector2.ZERO
var dest := Vector2.ZERO
var killed: bool = false
var finisher: bool = false


func active() -> bool:
	return age >= 0 and age < END


func viable(s: SilentRun06, index: int) -> bool:
	if index < 0 or index >= s.watch.guards.size():
		return false
	var g: SilentWarden06 = s.watch.guards[index]
	if g.scrapped:
		return false
	var distance: float = s.runner.at.distance_to(g.at)
	if distance > REACH or (s.orders.rounds == 0 and distance > GRIP):
		return false
	return s.roof.clear(s.runner.at, g.at, .05)


func nearest(s: SilentRun06) -> int:
	var found: int = -1
	var best: float = INF
	for i: int in s.watch.guards.size():
		var g: SilentWarden06 = s.watch.guards[i]
		var distance: float = s.runner.at.distance_to(g.at)
		if distance < best and viable(s, i):
			found = i
			best = distance
	return found


func damage(from: Vector2, g: SilentWarden06) -> int:
	var flank: bool = Vector2.from_angle(g.bearing).dot(g.at.direction_to(from)) < .28
	return 2 if flank or from.distance_to(g.at) <= GRIP else 1


func launch(s: SilentRun06, index: int, reply: bool = false) -> void:
	var g: SilentWarden06 = s.watch.guards[index]
	aim = index
	incoming = reply
	age = 0
	killed = false
	finisher = not reply and g.armour == 1
	origin = g.at if incoming else s.runner.at
	dest = s.runner.at if incoming else g.at
	blade = not incoming and origin.distance_to(dest) <= GRIP
	var sheltered: bool = s.runner.tucked and s.roof.screened(s.runner.at, g.at)
	power = (1 if sheltered else 2) if incoming else damage(origin, g)
	if incoming:
		g.bearing = g.at.direction_to(dest).angle()
		s.orders.received += 1
		if sheltered:
			s.orders.saves += 1
	else:
		s.runner.face = origin.direction_to(dest).angle()
		if blade:
			s.orders.strikes += 1
		else:
			s.orders.rounds -= 1
			s.orders.shots += 1
	s.runner.cancel()
	s.runner.speed = 0.
	s.runner.loud = false
	s.sound = &"attack_telegraphed" if incoming else &"servo"


func advance(s: SilentRun06) -> void:
	age += 1
	if age == LAUNCH:
		s.sound = &"foe_claw" if blade else (&"shot_cop_pistol" if incoming else &"shot")
	if age == HIT:
		if incoming:
			s.orders.hp = maxi(0, s.orders.hp - power)
			s.sound = &"player_hit"
		else:
			_resolve(s)
	if age == END and s.orders.hp == 0:
		s.outcome = &"loss"


func _resolve(s: SilentRun06) -> void:
	var g: SilentWarden06 = s.watch.guards[aim]
	g.armour = maxi(0, g.armour - power)
	g.struck = s.tick
	g.force = origin.direction_to(dest)
	killed = g.armour == 0
	s.sound = &"rivet_kill" if killed else &"hit_metal"
	if killed:
		s.orders.victims += 1
		g.force = _clear_fall(s.roof, g.force)
		g.scrapped = true
		g.sees = false
		g.certainty = 0.
		g.pace = 0.
	else:
		g.bearing = dest.direction_to(origin).angle()
		g.certainty = .72
	if not blade:
		s.watch.divert(s.roof, origin, 6.7)


func _clear_fall(roof: SilentDeck06, push: Vector2) -> Vector2:
	var chosen: Vector2 = push
	var best: float = .0
	for i: int in 10:
		var angle: float = ceilf(i * .5) * .629 * (-1. if i % 2 else 1.)
		var dir: Vector2 = push.rotated(angle)
		var metres: float = roof.distance(dest, dir, 2.691, .317)
		if metres > best and roof.WALK.has_point(dest + dir * minf(metres, 2.245)):
			best = metres
			chosen = dir
		if best >= 2.67:
			break
	return chosen
