class_name SoulDread
extends RefCounted
## n39 ghosts: enemies answer a soul. A living human breaks and runs (the squad's own panic:
## the flee run, no shooting) for a moment when a soul lands on top of him (an area soul's
## charge: Tonnage, Ohm) and when a soul strikes a body beside him. Machines and bosses do not
## fear, and the bodies Kerf's chain is about to cut are his already. ghost_n39.json dread;
## nothing happens with the flag off. The panic itself lives in the squad mind (its state).

const S := EnemyAgent.State

var enabled: bool = SoulsN39.on()
var tuning: SoulsN39 = SoulsN39.shipped()
## Humans sent running (a run's count).
var routs: int = 0
## A landed area soul the humans have not reacted to yet: the tick they do (-1 = none), its
## spot and circle (m) and how long they then run.
var _at: int = -1
var _spot: Vector2 = Vector2.ZERO
var _radius: float = 0.0
var _ticks: int = 0
## Every living hostile's hp before a strike (watch): the ones that lost some were struck.
var _hp: Dictionary[int, float] = {}


## An area soul stands charging at its spot: the humans inside its circle will run from it
## (after react_ticks: they have to see it first, so only the rim gets clear of the dump).
func behold(ghost: GhostDeploy, row: GhostAttacks.DeployRow) -> void:
	if not enabled or row.radius_m <= 0.0 or row.charge_ticks <= 0:
		return
	_at = ghost.dump.stage_now.tick + tuning.dread_react_ticks
	_spot = ghost.spot
	_radius = row.radius_m
	_ticks = maxi(0, row.charge_ticks - tuning.dread_react_ticks) + tuning.dread_behold_ticks


## Each tick: once the humans under a landed soul have had react_ticks to see it, they run.
func step(ghost: GhostDeploy) -> void:
	if _at < 0 or ghost.dump.stage_now.tick < _at:
		return
	_at = -1
	var arena: CombatArena = ghost.dump.stage_now.arena
	for foe: Fighter in TonnageDump.victims(arena.hostiles, _spot, _radius):
		_rout(arena, foe, _spot, _ticks)


## Before a soul strikes: remember every living hostile's hp.
func watch(arena: CombatArena) -> void:
	_hp.clear()
	if not enabled:
		return
	for foe: Fighter in arena.hostiles:
		if foe.alive():
			_hp[foe.id] = foe.hp


## After the strike: the humans beside a body that lost hp since watch() run from `soul_at`,
## except the `spared` (the bodies Kerf's chain already holds).
func react(ghost: GhostDeploy, soul_at: Vector2, spared: Array[Fighter]) -> void:
	if not enabled or _hp.is_empty():
		return
	var arena: CombatArena = ghost.dump.stage_now.arena
	var at: PackedVector2Array = PackedVector2Array()
	for foe: Fighter in wounded(arena):
		@warning_ignore("return_value_discarded")
		at.append(foe.pos)
	_hp.clear()
	if at.is_empty():
		return
	for foe: Fighter in arena.hostiles:
		if not spared.has(foe) and _beside(foe.pos, at):
			_rout(arena, foe, soul_at, tuning.dread_flee_ticks)


## The bodies that lost hp since watch(), in the arena's order (dead ones too).
func wounded(arena: CombatArena) -> Array[Fighter]:
	var out: Array[Fighter] = []
	for foe: Fighter in arena.hostiles:
		if _hp.has(foe.id) and foe.hp < _hp[foe.id]:
			out.append(foe)
	return out


## True for a body that can fear: a living human the squad owns (no machine, no boss).
static func fears(arena: CombatArena, foe: Fighter) -> bool:
	if not foe.alive() or foe.machine or foe.kind != Fighter.Kind.GUARD:
		return false
	if foe == arena.boss or foe.body_class == &"boss":
		return false
	return arena.squad_ai != null and arena.squad_ai.owns(foe)


func write_state(out: StreamPeerBuffer) -> void:
	if _at < 0:
		return
	out.put_utf8_string("soul_dread")
	out.put_32(_at)


func _rout(arena: CombatArena, foe: Fighter, from: Vector2, ticks: int) -> void:
	if ticks <= 0 or not fears(arena, foe):
		return
	var mind: SquadMind = arena.squad_ai.mind_for(foe)
	if arena.tick < mind.stun_until:
		return
	var left: int = mind.agent.timer if mind.motion == S.PANIC else 0
	if mind.motion != S.PANIC:
		routs += 1
	var away: Vector2 = from.direction_to(foe.pos) if foe.pos != from else foe.facing
	mind.motion = S.PANIC
	mind.agent.token = false
	mind.agent.enter(S.PANIC, maxi(left, ticks))
	if arena.guard_map != null:
		@warning_ignore("return_value_discarded")
		mind.walk_to(foe.pos + away * tuning.dread_flee_m, arena.guard_map)


## Within reach of a struck body but not that body itself.
func _beside(at: Vector2, struck: PackedVector2Array) -> bool:
	var near: bool = false
	for spot: Vector2 in struck:
		var d: float = at.distance_to(spot)
		if d < 0.01:
			return false
		near = near or d <= tuning.dread_reach_m
	return near
