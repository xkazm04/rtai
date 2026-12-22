class_name ConductorCalendar
extends RefCounted
## When each attack under way is due to reach Rivet, by the attacker's id. The conductor books an
## attack as it starts; `sync` then follows the body (a leap at a Rivet who walks in lands
## sooner) and strikes out a wind-up that was broken off.

const BODY_M: float = 0.3


class Due:
	extends RefCounted
	var lands: int
	var promised: int
	## Until this tick the body is winding up: if it stops before, the attack is off.
	var told_until: int
	## A salvo's place is longer than a blow's: ticks added to the beat after it, and the ticks from
	## its first shell to its last (both 0 for one blow).
	var tail: int = 0
	var span: int = 0
	## Rivet stood in its reach when its body was last seen.
	var near: bool = false


## The last tick an attack arrived (-100000: none yet).
var last: int = -100000
## The last tick anything of it still landed: later than `last` after a salvo.
var over: int = -100000
## Of the attacks that arrived: how many, and the ticks they came off their first promise.
var arrived: int = 0
var slip: int = 0
## True for one tick: a blow just went through him in the first frames of a roll (Perfect.DODGE).
var slipped: bool = false
var _rolled: int = -1  # ticks since a roll made him untouchable, -1 while he can be hit
var _due: Dictionary[int, Due] = {}


func book(id: int, lands: int, told_until: int, tail: int = 0, span: int = 0) -> void:
	var d: Due = Due.new()
	d.lands = lands
	d.promised = lands
	d.told_until = told_until
	d.tail = tail
	d.span = span
	_due[id] = d


func drop(id: int) -> void:
	@warning_ignore("return_value_discarded")
	_due.erase(id)


func wipe() -> void:
	_due.clear()


func has(id: int) -> bool:
	return _due.has(id)


## The tick `id`'s attack is due, or -1.
func due(id: int) -> int:
	return _due[id].lands if _due.has(id) else -1


func ids() -> Array[int]:
	var out: Array[int] = []
	out.assign(_due.keys())
	return out


func size() -> int:
	return _due.size()


## True when an attack landing from `lands` to `lands` + `tail` keeps `beat` ticks from every other.
func clear(id: int, lands: int, beat: int, tail: int = 0) -> bool:
	if absi(lands - last) < beat:
		return false
	for other: int in _due:
		var d: Due = _due[other]
		if other != id and lands - d.lands - d.tail < beat and d.lands - lands - tail < beat:
			return false
	return true


## The end of the phrase under way: its latest blow, or the last one that came. A salvo that comes
## a whole `rest` after that is none of its own, it opens the next one.
func closes(rest: int) -> int:
	var out: int = maxi(last, over)
	var salvos: Array[Due] = []
	for id: int in _due:
		if _due[id].span > 0:
			salvos.append(_due[id])
		else:
			out = maxi(out, _due[id].lands)
	salvos.sort_custom(func(a: Due, b: Due) -> bool: return a.lands < b.lands)
	for d: Due in salvos:
		if d.lands - out < rest:
			out = maxi(out, d.lands + d.span)
	return out


## Before the squad steps on `arena.tick`: what each attacker's body says about its arrival.
func sync(arena: CombatArena) -> void:
	var live: Dictionary[int, bool] = {}
	slipped = false
	for h: Fighter in arena.hostiles:
		if not h.alive():
			continue
		live[h.id] = true
		var lands: int = reads(arena, h)
		if lands >= 0:
			if _due.has(h.id):
				_due[h.id].lands = lands
			else:  # an attack nobody asked for: a provoked leap, a jaw after a roll
				book(h.id, lands, lands)
			_due[h.id].near = _reaches(arena, h)
		elif _due.has(h.id) and arena.tick < _due[h.id].told_until and h.tell_left <= 0:
			drop(h.id)
	for id: int in ids():
		var d: Due = _due[id]
		if d.lands + d.tail < arena.tick:
			last = maxi(last, d.lands + d.tail)
			over = maxi(over, d.lands + d.span)
			arrived += 1
			slip += absi(d.lands - d.promised)
			slipped = slipped or (d.near and Perfect.timed(Perfect.DODGE, _rolled))
			drop(id)
		elif not live.has(id) and arena.tick < d.told_until:
			drop(id)
	_rolled = -1 if arena.rivet.exposed else _rolled + 1


## Rivet is close enough for the blow `h` is making (a shell or a canister is no blow).
static func _reaches(arena: CombatArena, h: Fighter) -> bool:
	var e: EnemyAgent = arena.squad_ai.minds[h.id].agent
	var reach: float = e.arch.weapon.reach_m + arena.rivet.radius_m + BODY_M
	return e.melee() and h.pos.distance_to(arena.rivet.pos) <= reach


## The tick the attack `h` is making reaches Rivet, or -1 when its body shows none. Called before
## the step that counts this tick off, so a blow with one tick left lands now.
static func reads(arena: CombatArena, h: Fighter) -> int:
	var brain: NewFoeBrain = NewFoes.brain_for(arena, h)
	if brain != null:
		if brain.lands_at >= arena.tick:  # a canister in the air outlives the arm that threw it
			return brain.lands_at
		if brain is WinchBrain and brain.phase == WinchBrain.P_REEL:
			return arena.tick + _haul(brain.row, h.pos.distance_to(arena.rivet.pos))
		return arena.tick + h.swing_left - 1 if brain.attacking() and h.swing_left > 0 else -1
	var tell: StanceTell = StanceTell.of(arena, h)
	return arena.tick + tell.left - 1 if tell != null else ConductorShells.reads(arena, h)


## The ticks until the punch that ends a haul: he cannot dodge on the cable, so its beat is kept.
static func _haul(row: NewFoeTable.Row, dist: float) -> int:
	var pull: float = maxf(dist - row.num("reel_stop_m"), 0.0) / row.num("reel_mps")
	return ceili(pull * SimClock.TICK_RATE) + row.ticks("haul_tell_s")
