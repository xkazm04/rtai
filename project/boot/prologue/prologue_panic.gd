class_name ProloguePanic
extends RefCounted
## The second file waits on the pavement. Inside the yard the patrol bunches up
## between short pistol bursts and breaks away when Rivet closes. Each officer runs the
## gauntlet's FoeGait (n31): inside danger_m or on a morale break it runs at retreat_mps
## without a round (TRAVEL), as it does to chase Rivet out of pistol range or out of sight;
## otherwise it backs off or walks to its mark facing Rivet at fight_speed_k of that pace and
## may fire (FIGHT). `--foe-moves=legacy` keeps the old gait.

var members: Dictionary[Fighter, ProloguePatrol.Officer] = {}
var _start: int
var _centre: Vector2
var _yard: Rect2
var _gap: float
var _speed: float
var _delay: int
var _front_standing: bool


func _init(data: DataTable, yard: Rect2) -> void:
	var arrival: Dictionary = data.object(data.raw, "arrival")
	_yard = yard.grow(-1.0)
	_gap = data.num(arrival, "retreat_gap_m")
	_speed = data.num(arrival, "retreat_mps")
	_delay = CombatTuning.ticks(data.num(arrival, "reinforce_s"))


func begin(tick: int) -> void:
	_start = tick


func regroup() -> void:
	_front_standing = false
	var sum: Vector2 = Vector2.ZERO
	var count: int = 0
	for h: Fighter in members:
		var officer: ProloguePatrol.Officer = members[h]
		if h.alive() and not officer.reserve:
			_front_standing = true
		if h.alive() and officer.inside:
			sum += h.pos
			count += 1
	if count > 0:
		_centre = sum / count


func step(h: Fighter, arena: CombatArena, rng: RandomNumberGenerator, can_fire: bool) -> Shot:
	var officer: ProloguePatrol.Officer = members[h]
	if not officer.inside:
		if officer.reserve and _front_standing and arena.tick - _start < _delay:
			return null
		_walk(h, officer.gate_exit, _speed)
		officer.inside = h.pos.distance_to(officer.gate_exit) < 0.2
		return null
	var mind: SquadMind = arena.squad_ai.mind_for(h)
	if not arena.squad_ai.gaits.split:
		return _legacy(h, arena, rng, can_fire)
	var player: Vector2 = arena.rivet.pos
	var dist: float = h.pos.distance_to(player)
	var range_m: float = arena.tuning.weapon(h.weapon).range_m
	var mark: Vector2 = _mark(h, officer, player, range_m)
	# TRAVEL is the chase or relocation: Rivet out of pistol range or out of sight. Walking to a
	# mark with Rivet in range and in sight is fighting (FIGHT pace, may fire); urgent is in _gait.
	var travel: bool = dist > range_m or not arena.guard_map.sight_line(h.pos, player)
	var g: FoeGait = _gait(mind, arena, dist, travel)
	var fight: bool = g.mode == FoeGait.Mode.FIGHT
	var speed: float = _speed * (mind.agent.arch.fight_speed_k if fight else 1.0)
	if dist < _gap or g.panic:
		_escape(h, arena.guard_map, player.direction_to(h.pos), speed)
	else:
		_walk(h, mark, speed)
	h.facing = h.pos.direction_to(player)
	if g.may_fire(arena.tick):
		return _fire(h, arena, rng, can_fire)
	return null


## Picks the mode before the step: urgent (danger_m, morale) skips the hold, as in FoeGaitDrive.
func _gait(mind: SquadMind, arena: CombatArena, dist: float, travel: bool) -> FoeGait:
	var g: FoeGait = mind.agent.gait
	g.panic = mind.motion == EnemyAgent.State.PANIC
	var now: bool = FoeGait.urgent(g.panic, dist, mind.agent.arch)
	var roster: EnemyRoster = arena.squad_ai.pit.roster
	var want: FoeGait.Mode = FoeGait.wanted(now, travel, false)
	g.update(arena.tick, want, now, roster.gait_min_ticks, roster.gait_settle_ticks)
	return g


func _mark(h: Fighter, officer: ProloguePatrol.Officer, player: Vector2, range_m: float) -> Vector2:
	var away: Vector2 = player.direction_to(h.pos)
	var mark: Vector2 = _centre + officer.offset
	if mark.distance_to(player) < _gap or h.pos.distance_to(player) > range_m:
		mark = player + away * _gap + officer.offset
	return mark.clamp(_yard.position, _yard.end)


func _legacy(h: Fighter, arena: CombatArena, rng: RandomNumberGenerator, can_fire: bool) -> Shot:
	var player: Vector2 = arena.rivet.pos
	var range_m: float = arena.tuning.weapon(h.weapon).range_m
	if h.pos.distance_to(player) < _gap:
		_escape(h, arena.guard_map, player.direction_to(h.pos), _speed)
	else:
		_walk(h, _mark(h, members[h], player, range_m), _speed)
	h.facing = h.pos.direction_to(player)
	return _fire(h, arena, rng, can_fire)


func _fire(h: Fighter, arena: CombatArena, rng: RandomNumberGenerator, can_fire: bool) -> Shot:
	var player: Vector2 = arena.rivet.pos
	if (
		can_fire
		and h.pos.distance_to(player) <= arena.tuning.weapon(h.weapon).range_m
		and arena.guard_map.sight_line(h.pos, player)
	):
		return GuardBrain.trigger(h, arena.tuning, rng)
	return null


func _escape(h: Fighter, map: GuardRouteMap, away: Vector2, speed: float) -> void:
	# Peel along the obstacle if a straight retreat would hit it. Stable handedness
	# keeps two frightened cops from choosing the same shoulder every time.
	var side: float = 1.0 if h.id % 2 == 0 else -1.0
	for angle: float in [0.0, PI / 4, -PI / 4, PI / 2, -PI / 2]:
		var dir: Vector2 = away.rotated(angle * side)
		var ahead: Vector2 = h.pos + dir * 1.5
		if _yard.has_point(ahead) and map.clear_line(h.pos, ahead):
			h.pos += dir * speed * SimClock.TICK_DT
			return


func _walk(h: Fighter, mark: Vector2, speed: float) -> void:
	if not h.pursuit.advance(h, mark, speed):
		h.pos = h.pos.move_toward(mark, speed * SimClock.TICK_DT)
