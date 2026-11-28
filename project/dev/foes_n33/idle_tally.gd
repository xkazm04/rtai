extends "res://dev/foes_n31/waiting_tally.gd"
## One mutually exclusive blocker per unengaged, clear, in-range ranged foe-tick.
## Keep the pre-step position and trigger counters: steering and trigger both run before observe().


class Previous:
	extends RefCounted
	var pos: Vector2
	var cooldown: int
	var tell: int
	var eligible: bool
	var rocket_site_due: bool

	func capture(h: Fighter, mind: SquadMind) -> void:
		pos = h.pos
		cooldown = h.cooldown
		tell = h.tell_left
		eligible = false
		rocket_site_due = false
		if mind == null:
			return
		var e: EnemyAgent = mind.agent
		eligible = e.engaged() and (e.sees or e.arch.uses_cover)
		if mind.rocket != null:
			# Only test the site part of needs_relocation here. The distance to this
			# tick's target is checked separately once the squad has sampled Rivet.
			rocket_site_due = mind.rocket.needs_relocation(
				e, e.pos + Vector2.RIGHT * (FoeRocket.MIN_RANGE_M + 1.0), true
			)


var _before: Dictionary[int, Previous] = {}
var _idle: Dictionary[int, Dictionary] = {}


func before_tick(stage: ArenaStage) -> void:
	var squad: ArenaSquad = stage.arena.squad_ai
	if squad == null:
		return
	for h: Fighter in stage.arena.hostiles:
		if not h.alive() or not squad.owns(h):
			continue
		if not _before.has(h.id):
			_before[h.id] = Previous.new()
		_before[h.id].capture(h, squad.minds[h.id] if squad.minds.has(h.id) else null)


func _sample(foe: Foe, h: Fighter, arena: CombatArena, mind: SquadMind) -> bool:
	var row: Wave.Kind = _waves[foe.wave].kind(foe.arch)
	var idle_before: int = row.clear_in_loose_ticks
	var pushing: bool = super._sample(foe, h, arena, mind)
	if not foe.melee and row.clear_in_loose_ticks > idle_before:
		_note_idle(foe, h, arena, mind)
	return pushing


func _note_idle(foe: Foe, h: Fighter, arena: CombatArena, mind: SquadMind) -> void:
	if not _idle.has(foe.wave):
		_idle[foe.wave] = {}
	var kinds: Dictionary = _idle[foe.wave]
	if not kinds.has(foe.arch):
		kinds[foe.arch] = {}
	var counts: Dictionary = kinds[foe.arch]
	var why: String = _blocker(foe, h, arena, mind)
	counts[why] = counts.get(why, 0) + 1


func _blocker(foe: Foe, h: Fighter, arena: CombatArena, mind: SquadMind) -> String:
	var prev: Previous = _before.get(h.id)
	if mind == null or prev == null:
		return "unstepped"
	var fx: FighterFx = arena.areas.effect(h) if arena.areas != null else null
	if arena.tick < mind.stun_until or h.brain_owned or (fx != null and fx.holds()):
		return "disabled"
	var e: EnemyAgent = mind.agent
	var squad: ArenaSquad = arena.squad_ai
	var target: Vector2 = squad.pit.rivet_pos
	if not e.sees or (arena.guard_map != null and not arena.guard_map.clear_line(h.pos, target)):
		return "sight_changed"
	var move: String = _movement(mind, squad, prev)
	if not move.is_empty():
		return move
	if e.pos.distance_to(target) > e.arch.attack_m:
		return "range_changed"
	return _trigger(foe, h, arena, mind, prev)


func _movement(mind: SquadMind, squad: ArenaSquad, prev: Previous) -> String:
	var e: EnemyAgent = mind.agent
	var target: Vector2 = squad.pit.rivet_pos
	if mind.rocket != null:
		if prev.pos.distance_to(target) < FoeRocket.MIN_RANGE_M:
			return "rocket_min_range"
		return "rocket_site" if prev.rocket_site_due and prev.tell == 0 else ""
	if mind.sig is FoeSigPair and not mind.sig.may_fire(mind, squad.pit.tick):
		return "pair_mover"
	if mind.sig is FoeSigShift and not mind.sig.may_fire(mind, squad.pit.tick):
		return "shift_run"
	if squad.gaits.uses(e) and e.gait.mode == FoeGait.Mode.TRAVEL:
		return _travel(mind, prev.pos, target)
	return (
		"cover_peek"
		if mind.sig is FoeSigPeek and not mind.sig.may_fire(mind, squad.pit.tick)
		else ""
	)


func _travel(mind: SquadMind, start: Vector2, target: Vector2) -> String:
	if mind.motion == EnemyAgent.State.PANIC:
		return "morale_retreat"
	if start.distance_to(target) < mind.agent.arch.danger_m:
		return "danger_retreat"
	if start.distance_to(target) > mind.agent.arch.attack_m:
		return "range_changed"
	if not mind.strafing and mind.destination().is_finite():
		if start.distance_to(mind.destination()) > FoeGait.ARRIVED_M:
			if mind.motion == EnemyAgent.State.COVER or mind.mobile_goal.is_finite():
				return "cover_walk"
			return "flank_route"
	return "gait_hold"


func _trigger(foe: Foe, h: Fighter, arena: CombatArena, mind: SquadMind, prev: Previous) -> String:
	var e: EnemyAgent = mind.agent
	var recovery: String = "opening_cooldown" if foe.last_shot < 0 else "late_cooldown"
	if not e.token:
		return _token(mind, h, arena, prev, recovery)
	if (
		mind.rocket != null
		and arena.squad_ai.rockets.count() >= arena.squad_ai.pit.roster.max_shooters
	):
		return "rockets_in_flight"
	if prev.cooldown > 0 and (mind.rocket == null or h.cooldown > 0):
		return recovery
	if prev.tell > 0 or e.state == EnemyAgent.State.ALERT:
		return "reaction_aim"
	return "other"


func _token(
	mind: SquadMind, h: Fighter, arena: CombatArena, prev: Previous, recovery: String
) -> String:
	if not mind.agent.arch.explicit_spawn and arena.tick < mind._return_until:
		return "cover_return"
	if mind.agent.arch.explicit_spawn and prev.cooldown > 1:
		return recovery
	if not mind.available(h, arena):
		return "ineligible"
	return "token_cap" if prev.eligible else "ineligible"


func to_dict() -> Dictionary:
	var out: Dictionary = super.to_dict()
	out["idle_cause"] = _idle
	return out
