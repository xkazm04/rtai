class_name DockFire08
extends RefCounted
## A rifle round follows one victim. Artillery lands on a committed patch of
## ground. Moving during flight matters. Blasts never pass through the roster
## twice and a dead gunner's final round can still land.
const R = DockPiece08.Role


class Volley:
	var role: DockPiece08.Role
	var enemy: bool
	var damage: int
	var dest: Vector2
	var source: Vector2
	var start: int
	var flight: int
	var victim: int
	var blast: float
	var impact: bool


var traces: Array[Volley] = []


func _pick(s: DockFront08, p: DockPiece08) -> int:
	if s.living(p.focus) and p.reaches(s.units[p.focus]):
		return p.focus
	var best: float = INF
	var id: int = -1
	for q: DockPiece08 in s.units:
		if q.hp <= 0 or p.hostile() == q.hostile() or not p.reaches(q):
			continue
		var w: float = p.at.distance_to(q.at)
		if q.role in [R.FORGE, R.RADIO]:
			w += 110.
		if q.role == R.WALL and p.role == R.TRUCK:
			w += 88.
		if q.role in [R.TANK, R.TRUCK] and p.role == R.BREACH:
			w -= 89.
		if w < best:
			best = w
			id = q.id
	return id


func attack(s: DockFront08, p: DockPiece08) -> void:
	p.aim = _pick(s, p)
	if p.aim < 0:
		p.rest = 7
		return
	var target: DockPiece08 = s.units[p.aim]
	if p.hostile() and p.role != R.TRUCK:
		target = s.grid.intercept(p.at, target, s.units)
	p.fire_tick = s.tick
	p.facing = 1 if p.at.x < target.at.x else -1
	p.rest = DockPiece08.RELOAD[p.role]
	var shot := Volley.new()
	shot.role = p.role
	shot.source = p.center() + Vector2(p.facing * p.radius(), -p.height() * .14)
	shot.start = s.tick
	shot.victim = target.id
	shot.dest = target.at
	shot.enemy = p.hostile()
	shot.flight = 9
	shot.damage = DockPiece08.POWER[p.role]
	if p.artillery():
		shot.flight = 57 if p.role == R.TRUCK else 30
		shot.blast = 85. if p.role == R.TRUCK else 56.
	traces.append(shot)


func step(s: DockFront08) -> void:
	for i: int in range(traces.size() - 1, -1, -1):
		var shot: Volley = traces[i]
		var elapsed: int = s.tick - shot.start
		if elapsed == shot.flight:
			_resolve(s, shot)
		if elapsed > shot.flight + 38:
			traces.remove_at(i)


func _resolve(s: DockFront08, shot: Volley) -> void:
	var q: DockPiece08 = s.units[shot.victim]
	if shot.blast <= 0.:
		if q.hp > 0:
			shot.impact = true
			shot.dest = q.at
			_hurt(s, q, shot.damage)
		return
	shot.impact = true
	for p: DockPiece08 in s.units:
		if p.hp <= 0 or p.hostile() == shot.enemy:
			continue
		var dist: float = maxf(0., shot.dest.distance_to(p.at) - p.radius())
		if dist < shot.blast:
			var scale: float = 1. - .68 * dist / shot.blast
			_hurt(s, p, roundi(float(shot.damage) * scale))


func _hurt(s: DockFront08, q: DockPiece08, power: int) -> void:
	if q.role == R.RADIO:
		power = s.battery.shell(s, power)
	if q.role == R.WALL:
		s.prevented += mini(q.hp, power)
	q.hp -= power
	q.hurt_tick = s.tick
	if q.hp > 0:
		return
	q.dead_tick = s.tick
	q.selected = false
	if q.hostile():
		s.kills += 1
		s.money += 11 if q.artillery() else 5
	elif q.mobile():
		s.losses += 1
	if not q.mobile():
		s.grid.rebuild(s.units)
