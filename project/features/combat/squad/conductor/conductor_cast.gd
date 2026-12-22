class_name ConductorCast
extends RefCounted
## Who has a part in the phrase under way, in order: the opener, then whoever follows. A member
## `waits` from the moment it is cast until its attack begins.


class Seat:
	extends RefCounted
	var id: int
	var since: int
	var began: int = -1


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


func begun(id: int, tick: int) -> void:
	_seats[index(id)].began = tick


## Every part played: each attack began and is no longer on its way.
func spent(calendar: ConductorCalendar) -> bool:
	for s: Seat in _seats:
		if s.began < 0 or calendar.has(s.id):
			return false
	return not _seats.is_empty()


## True once the first attack of the phrase has landed: nobody joins it any more.
func closed(calendar: ConductorCalendar) -> bool:
	for s: Seat in _seats:
		if s.began >= 0 and not calendar.has(s.id):
			return true
	return false


## Whoever has not begun within `patience` gives its place away.
func drop_late(tick: int, patience: int, calendar: ConductorCalendar) -> void:
	var kept: Array[Seat] = []
	for s: Seat in _seats:
		if s.began >= 0 or tick - maxi(s.since, calendar.last) < patience:
			kept.append(s)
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
		seat.since = pit.tick
		_seats.append(seat)


static func _able(e: EnemyAgent, pit: EnemyPit, rules: ConductorRules) -> bool:
	if not e.engaged() or not SquadConductor.commits(e):
		return false
	if not e.sees and e.arch.weapon.id != &"lob":
		return false
	return e.pos.distance_to(pit.rivet_pos) <= e.arch.attack_m + rules.ready_m


## Parts outweigh sides, sides outweigh waiting; ready ids come in order, so a tie goes low.
func _score(e: EnemyAgent, pit: EnemyPit, c: SquadConductor) -> float:
	var plan: ConductorRules.Plan = c.row()
	var opens: bool = _seats.is_empty()
	var wanted: SquadConductor.Part = (
		SquadConductor.Part.LEAD if opens else SquadConductor.Part.FOLLOW
	)
	var score: float = 4000.0 if c.hint(e.id) == wanted else 0.0
	if opens:
		score += 2000.0 if _is(e, plan.lead) else 0.0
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
