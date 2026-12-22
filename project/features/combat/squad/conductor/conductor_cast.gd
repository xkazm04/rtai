class_name ConductorCast
extends RefCounted
## Who has a part in the phrase under way, in order: the opener, then whoever follows. A member
## `waits` from the moment it is cast until its attack begins.


class Seat:
	extends RefCounted
	var id: int
	var who: EnemyAgent
	var since: int
	var began: int = -1
	## The last tick it asked to strike, and for how long it has stood in reach without asking.
	var asked: int = -1
	var idle: int = 0


var _seats: Array[Seat] = []


func size() -> int:
	return _seats.size()


func clear() -> void:
	_seats.clear()


func index(id: int) -> int:
	for i: int in _seats.size():
		if _seats[i].id == id:
			return i
	return -1


## Cast, and its attack has not begun.
func waits(id: int) -> bool:
	var i: int = index(id)
	return i >= 0 and _seats[i].began < 0


func asks(id: int, tick: int) -> void:
	_seats[index(id)].asked = tick


## Its attack is under way; who comes after it has its own time from now.
func begun(id: int, tick: int) -> void:
	_seats[index(id)].began = tick
	for s: Seat in _seats:
		s.since = tick if s.began < 0 else s.since


## Its attack was broken off before it left the body: it waits again.
func again(id: int, tick: int) -> void:
	var i: int = index(id)
	if i >= 0:
		_seats[i].began = -1
		_seats[i].since = tick


## True for the one that should be stepping up now: everyone cast before it has begun.
func on_cue(id: int) -> bool:
	for s: Seat in _seats:
		if s.began < 0:
			return s.id == id
	return false


## Nobody has to be cast any more: all `parts` have begun (the last may still be on its way), or
## one landed and nobody took up the next for as long as a rest.
func spent(c: SquadConductor, tick: int) -> bool:
	var played: int = 0
	var coming: bool = false
	for s: Seat in _seats:
		coming = coming or c.calendar.has(s.id)
		played += int(s.began >= 0)
	if played >= c.parts:
		return played > 0
	return played > 0 and not coming and tick - c.calendar.last >= c.rules.rest


## Who gives its place away, to the back of the queue: the dead, whoever has not begun within
## `patience`, and (once `open`) whoever stands in reach and does not strike.
func drop_late(tick: int, open: bool, c: SquadConductor, target: Vector2) -> void:
	var kept: Array[Seat] = []
	for s: Seat in _seats:
		var here: bool = s.who.pos.distance_to(target) <= s.who.arch.attack_m
		s.idle = s.idle + 1 if open and here and s.asked < tick - 1 else 0
		var late: bool = tick - maxi(s.since, c.calendar.last) >= c.rules.patience
		if s.began >= 0 or (s.who.engaged() and not late and s.idle < c.rules.balk):
			kept.append(s)
		else:
			s.who.waited = 0
	_seats = kept


## Casts up to `room` of the `ready`: hinted members first, then the plan's preference, then as
## before (who waited longest, the nearest, the lowest id).
func take(room: int, ready: Array[EnemyAgent], pit: EnemyPit, c: SquadConductor) -> void:
	for _n: int in room:
		var best: EnemyAgent = null
		var best_score: float = -INF
		for e: EnemyAgent in ready:
			if index(e.id) >= 0 or not _able(e, pit, c.rules):
				continue
			var score: float = _score(e, pit, c)
			if score > best_score:
				best_score = score
				best = e
		if best == null:
			return
		var seat: Seat = Seat.new()
		seat.id = best.id
		seat.who = best
		seat.since = pit.tick
		_seats.append(seat)


static func _able(e: EnemyAgent, pit: EnemyPit, rules: ConductorRules) -> bool:
	if not e.engaged() or not SquadConductor.commits(e):
		return false
	if not e.sees and e.arch.weapon.id != &"lob":
		return false
	return e.pos.distance_to(pit.rivet_pos) <= e.arch.attack_m + rules.ready_m


## Parts outweigh sides, sides outweigh waiting; whoever he walks up to opens before the others.
## Ready ids come in order, so a tie goes low.
func _score(e: EnemyAgent, pit: EnemyPit, c: SquadConductor) -> float:
	var plan: ConductorRules.Plan = c.row()
	var opens: bool = _seats.is_empty()
	var wanted: SquadConductor.Part = (
		SquadConductor.Part.LEAD if opens else SquadConductor.Part.FOLLOW
	)
	var score: float = 4000.0 if c.hint(e.id) == wanted else 0.0
	if opens:
		score += 2000.0 if _is(e, plan.lead) else 0.0
		score += 1500.0 if e.pos.distance_to(pit.rivet_pos) <= e.arch.attack_m else 0.0
	elif plan.follow != &"any":
		var apart: bool = _apart(e, pit) >= c.rules.side_rad
		score += 2000.0 if apart == (plan.follow == &"apart") else 0.0
	score += minf(e.waited, 1000.0)
	return score - e.pos.distance_to(pit.rivet_pos) * 0.01


static func _is(e: EnemyAgent, sort: StringName) -> bool:
	match sort:
		&"heavy":
			return e.arch.weapon.id in SquadConductor.HEAVY
		&"leap":
			return e.arch.weapon.id in SquadConductor.LEAPS
		&"melee":
			return e.melee() and e.arch.weapon.id not in SquadConductor.LEAPS
	return false


## How far round Rivet `e` stands from the member cast last (radians).
func _apart(e: EnemyAgent, pit: EnemyPit) -> float:
	for o: EnemyAgent in pit.agents:
		if o.id == _seats[-1].id:
			return absf((o.pos - pit.rivet_pos).angle_to(e.pos - pit.rivet_pos))
	return PI


## The gun that pins: hinted, else the nearest that has a shot (-1: none).
static func pinner(ready: Array[EnemyAgent], pit: EnemyPit, c: SquadConductor) -> int:
	var best: int = -1
	var best_d: float = INF
	for e: EnemyAgent in ready:
		if SquadConductor.commits(e) or not e.has_shot_at(pit.rivet_pos):
			continue
		var d: float = e.pos.distance_to(pit.rivet_pos)
		if c.hint(e.id) == SquadConductor.Part.PIN:
			d -= 1000.0
		if d < best_d:
			best_d = d
			best = e.id
	return best


## The gun `id` has fired since `from`, or there is none to wait for.
func pinned(pit: EnemyPit, id: int, from: int) -> bool:
	for e: EnemyAgent in pit.agents:
		if e.id == id:
			return e.shot_tick >= from
	return true
