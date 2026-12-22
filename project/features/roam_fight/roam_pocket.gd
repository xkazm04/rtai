class_name RoamPocket
extends ArenaHook
## Night n40 roam: the fight pocket. At wanted 1+, a police officer on foot (a city sim cop) with
## Rivet on foot in sight within OPEN_M (a patrol cop's pistol reach) opens it: every officer on
## foot within TAKE_M (at most CAP standing) leaves the sim and stands in the arena at the same spot
## as a squad member of his look (RoamCops: the patrol cop with his pistol and pistol-whip, the riot
## cop's shield and baton, the SWAT rifle), and officers who walk in later join. The squad fights on
## a route map round the pocket. It closes when nobody of it stands (won: the dead stay where they
## fell), when Rivet sits in a car or is LEAVE_M from all of them for LEAVE_TICKS (escaped), or when
## he goes down (lost); the standing officers then go back to the sim where they stand, engaged.

const OPEN_M: float = 14.0
const TAKE_M: float = 18.0
const CAP: int = 6
const LEAVE_M: float = 40.0
const LEAVE_TICKS: int = 180
const MAP_HALF_M: float = 34.0
const RECENTRE_M: float = 16.0
const RECRUIT_EVERY: int = 15
## The dead lie where they fell until he is this far off (past the city bubble's inner ring, off
## any screen), checked every PRUNE_EVERY ticks: the arena's list does not grow all session.
const PRUNE_M: float = 90.0
const PRUNE_EVERY: int = 60

## The city whose sim cops the pocket takes and gives back.
var city: CitySystem = null
## The city's heat (null: the pocket never opens). A kill in the pocket is violence it sees.
var heat: CityHeat = null
var open: bool = false
## Counters for the probe and the hash: pockets opened, officers taken in / given back, and how
## the pockets ended.
var opened: int = 0
var taken: int = 0
var returned: int = 0
var won: int = 0
var lost: int = 0
var escaped: int = 0
## Fighter id -> the sim art variant he came with (given back with it).
var art_of: Dictionary[int, int] = {}
## Wall time the last route map took to build (us; probe only, never hashed).
var map_us: int = 0
## Route maps built so far (probe only, never hashed).
var maps: int = 0
var _members: Array[Fighter] = []
var _far_ticks: int = 0
var _centre: Vector2 = Vector2.INF
var _kills_before: int = 0


func setup(stage: ArenaStage, _ctx: WorldContext) -> void:
	city = stage.follow


func step(stage: ArenaStage, tick: int) -> void:
	if city == null:
		return
	var arena: CombatArena = stage.arena
	var seated: bool = arena.rivet.get_meta(ArenaCarSeat.SEATED, false)
	if tick % PRUNE_EVERY == 0:
		prune(arena)
	if open:
		_witness(arena)
		if seated:
			_close(stage, &"escaped")
		elif _standing() == 0:
			_close(stage, &"won")
		elif _lost_him(arena.rivet.pos):
			_close(stage, &"escaped")
		elif tick % RECRUIT_EVERY == 0:
			_recruit(stage, TAKE_M)
		if open and arena.rivet.pos.distance_to(_centre) > RECENTRE_M:
			_map_round(stage, arena.rivet.pos)
		return
	if seated or not arena.rivet.alive() or heat == null or heat.meter.level < 1:
		return
	if city.sim.cop_sees(arena.rivet.pos.x, arena.rivet.pos.y, OPEN_M):
		_open(stage)


## Drops the dead lying past PRUNE_M from Rivet out of the arena (never a pocket member).
## In place: views hold the arena's own list (ArenaWaveCards).
func prune(arena: CombatArena) -> void:
	for i: int in range(arena.hostiles.size() - 1, -1, -1):
		var h: Fighter = arena.hostiles[i]
		if not h.alive() and not _members.has(h):
			if h.pos.distance_to(arena.rivet.pos) > PRUNE_M:
				arena.hostiles.remove_at(i)


## Rivet went down (RoamStage's respawn): the standing officers go back to the street, the heat
## clears (the police have him).
func rivet_down(stage: ArenaStage) -> void:
	if open:
		_close(stage, &"lost")
	if heat != null:
		heat.meter.set_level(0)


## Rivet's repair waits while a pocket is open or a street cop sees him (the heat's sight): the
## police's hits stay with him until he wins the fight AND breaks their line, or runs.
## n44: a street cop who only looks at a man nobody wants does not hold it (traffic hurts him now,
## and a constable at the corner kept him from ever repairing).
func holds_repair() -> bool:
	if heat == null or (CarKnock.on() and heat.meter.level < 1):
		return open
	return open or heat.seen


func members() -> Array[Fighter]:
	return _members


func write_state(out: StreamPeerBuffer) -> void:
	out.put_8(1 if open else 0)
	for n: int in [opened, taken, returned, won, lost, escaped, _far_ticks, _members.size()]:
		out.put_32(n)


func telemetry() -> Dictionary:
	var keys: Array[String] = ["opened", "taken", "returned", "won", "lost", "escaped"]
	var out: Dictionary = {}
	for k: String in keys:
		out[k] = get(k)
	return out


func _open(stage: ArenaStage) -> void:
	open = true
	opened += 1
	_far_ticks = 0
	_members.clear()
	_kills_before = stage.arena.kills
	_map_round(stage, stage.arena.rivet.pos)
	_recruit(stage, TAKE_M)
	Log.info(
		"roam", "pocket %d opens: %d officers (tick %d)" % [opened, _members.size(), stage.tick]
	)


func _recruit(stage: ArenaStage, reach: float) -> void:
	var arena: CombatArena = stage.arena
	for c: Vector4 in RoamCops.within(city.sim, arena.rivet.pos, reach):
		if _standing() >= CAP:
			return
		var at: Vector2 = Vector2(c.z, c.w)
		city.sim.kill(int(c.x))
		var h: Fighter = arena.squad_ai.spawn_member(arena, at, RoamCops.archetype(int(c.y)))
		h.pos = at
		h.facing = (arena.rivet.pos - at).normalized()
		art_of[h.id] = int(c.y)
		_members.append(h)
		taken += 1


func _close(stage: ArenaStage, how: StringName) -> void:
	open = false
	var back: int = 0
	for h: Fighter in _members:
		if h.alive():
			var art: int = art_of.get(h.id, SimConst.ART_COP)
			back += 1 if RoamCops.give_back(city.sim, h, art) else 0
			stage.arena.hostiles.erase(h)
	returned += back
	_members.clear()
	stage.arena.squad_ai.clear_wave()
	match how:
		&"won":
			won += 1
		&"lost":
			lost += 1
		_:
			escaped += 1
	Log.info(
		"roam", "pocket %d %s: %d back on the street (tick %d)" % [opened, how, back, stage.tick]
	)


## A kill inside the pocket is violence the police see (the city's heat ladder answers it).
func _witness(arena: CombatArena) -> void:
	if arena.kills > _kills_before and heat != null:
		for k: int in arena.kills - _kills_before:
			heat.witness_violence()
	_kills_before = arena.kills


func _standing() -> int:
	var n: int = 0
	for h: Fighter in _members:
		n += 1 if h.alive() else 0
	return n


func _lost_him(at: Vector2) -> bool:
	var near: bool = false
	for h: Fighter in _members:
		near = near or (h.alive() and h.pos.distance_to(at) <= LEAVE_M)
	_far_ticks = 0 if near else _far_ticks + 1
	return _far_ticks >= LEAVE_TICKS


func _map_round(stage: ArenaStage, at: Vector2) -> void:
	_centre = at
	map_us = RoamCops.route_map(stage, at, MAP_HALF_M)
	maps += 1
