class_name RangedTell
extends RefCounted
## A render sample of the time until a human gun can release its next burst.
## No second firing clock: losing the slot, line of sight or fight gait drops the pose.
const SCRIPT_DUE: StringName = &"human_aim_due"
const STREET: Array[StringName] = [&"patrol_cop", &"swat", &"contractor"]


static func enabled() -> bool:
	return LaunchArgs.value("--ranged-tell") != "off"


## Formation weapons are stepped by the prologue conductor, outside the street trigger.
static func set_due(h: Fighter, tick: int, due: int, span: int) -> void:
	if due > tick and due - tick <= span:
		h.set_meta(SCRIPT_DUE, due)
	elif h.has_meta(SCRIPT_DUE):
		h.remove_meta(SCRIPT_DUE)


static func left(h: Fighter, arena: CombatArena) -> int:
	if not enabled() or not h.alive() or not arena.rivet.alive():
		return 0
	if h.has_meta(SCRIPT_DUE):
		var due: int = h.get_meta(SCRIPT_DUE)
		return maxi(0, due - arena.tick)
	var explicit_shotgun: bool = h.archetype == &"sergeant_mulroney"
	if (
		h.brain_owned
		or arena.squad_ai == null
		or (not explicit_shotgun and h.archetype not in STREET)
	):
		return 0
	var squad: ArenaSquad = arena.squad_ai
	var mind: SquadMind = squad.minds.get(h.id)
	if mind == null or arena.tick < mind.stun_until or squad.gaits.close.striking(h.id):
		return 0
	var e: EnemyAgent = mind.agent
	if (
		e.shot_tick == arena.tick
		or not e.has_shot_at(arena.rivet.pos)
		or FoeGaitDrive.gun_down(arena, h)
	):
		return 0
	# The gait can already be in FIGHT while its raise-and-settle timer runs.
	var waiting: int = 0
	if squad.gaits.uses(e):
		waiting = maxi(0, e.gait.settle_until_tick - arena.tick - 1)
	if explicit_shotgun:  # Reloads without a slot and claims one on its release tick.
		if h.cooldown == 0 and not e.token:
			return 0
		var until_shot: int = maxi(h.cooldown, waiting + 1)
		return until_shot if until_shot <= e.arch.telegraph_ticks else 0
	if not e.token:
		return 0
	if mind.sig != null and not mind.sig.may_fire(mind, arena.tick):
		return 0
	return _burst_left(h, arena, mind, waiting)


static func _burst_left(h: Fighter, arena: CombatArena, mind: SquadMind, waiting: int) -> int:
	# Both production triggers retain burst_gap from the last shot across a reload.
	var e: EnemyAgent = mind.agent
	# A paused full magazine is still waiting for its opening round when the gait settles.
	var rounds: int = maxi(h.burst_left, mind.paused_rounds)
	var ticks: int = h.burst_gap + 1 + waiting
	if rounds == 0:
		var reload: int = h.cooldown
		if waiting > 0 and FoePress.reload_always(arena.squad_ai.pit.roster):
			reload = maxi(0, reload - waiting)
		ticks += reload + 1  # arming the burst takes its own tick
	elif rounds != _burst_size(h, arena, e):
		return 0  # an inter-round gap within the same volley
	if ticks > e.arch.telegraph_ticks:
		return 0
	# The trigger confirms sight again after steering. Street collision can subsequently
	# clamp the drawn fighter back to the kerb, where it appears to have a clear line.
	if arena.guard_map != null and not arena.guard_map.clear_line(e.pos, arena.rivet.pos):
		return 0
	return ticks


static func _burst_size(h: Fighter, arena: CombatArena, e: EnemyAgent) -> int:
	if FoeOwnGun.carries(h, e, arena.squad_ai.pit.roster):
		return e.arch.weapon.burst
	return arena.tuning.weapon(h.weapon).burst
