class_name SquadTactics
extends RefCounted
## n39 squad (`--squad-tactics=on`, also on under `--n39=on`; off = no object, the squad as
## before): the wave fights Rivet as a group. Each behaviour is its own small file:
##   SquadSlots  a bearing around Rivet per member, so the wave surrounds instead of queueing;
##   SquadLanes  nobody fires through a mate: the trigger waits and the shooter sidesteps;
##   SquadParry  a parry is answered: the members in the guard's arc stop feeding it and step out;
##   SquadEntry  a part of a street wave comes up behind him (the wave arrives from two sides);
##   SquadKinds  one squad-level decision for each kind that keeps its own ground;
##   SquadRally  half the wave down: one cop calls it (SquadCall), the gunmen fall back to one
##               spot together and come again;
##   SquadSight  the squad shares a last-seen spot and searches it when nobody has a line;
##   SquadCar    the squad scatters from the line of a car Rivet drives;
##   SquadAllies the n39 kinds are used: no round at a Rivet on a winch's cable, the ring closes
##               while a lobber's canister makes him move.
## ArenaSquad plans once per tick; SquadMind asks `strafe` where it used to orbit.

const FLAG: String = "--squad-tactics"

var reconsider: bool = LaunchArgs.on(SquadDecision.FLAG)
var slots: SquadSlots = SquadSlots.new()
var parry: SquadParry = SquadParry.new()
var allies: SquadAllies = SquadAllies.new()
var entry: SquadEntry = SquadEntry.new()
var kinds: SquadKinds = SquadKinds.new()
var rally: SquadRally = SquadRally.new()
var sight: SquadSight = SquadSight.new()
var car: SquadCar = SquadCar.new()
var n40: SquadN40 = SquadN40.shipped()  # n40 --squad-n40 (null = off)
var memory: SquadMemory = SquadMemory.shipped()  # n43 --hunters-n43 (null = off)
var playbook: SquadPlaybook = SquadPlaybook.shipped(memory)  # n43 --hunters-plans (null = off)
var aside: SquadAside = SquadAside.new()  # n43: a last winch fights by the rules before n43


## Null when the flag is off: every hook is `if tactics != null`.
static func shipped() -> SquadTactics:
	return SquadTactics.new() if enabled() else null


## The lane flag wins over the umbrella: `--n39=on --squad-tactics=off` is the old squad.
static func enabled() -> bool:
	var own: String = LaunchArgs.value(FLAG)
	return own == "on" or (own != "off" and (LaunchArgs.on("--n39") or SquadN40.enabled()))


func plan(pit: EnemyPit, map: GuardRouteMap, arena: CombatArena) -> void:
	parry.note(arena)
	allies.note(arena)
	entry.note(pit)
	kinds.note(pit)
	sight.note(pit, memory)
	if playbook != null:
		playbook.note(arena, pit, memory)
	if memory != null:
		memory.shout.note(pit, memory)
	var squad: ArenaSquad = arena.squad_ai
	if reconsider:
		SquadDecision.observe(arena)
		if GauntletCombat.regular_wave(arena):
			if rally.regroup == null:
				rally.regroup = SquadRegroup.new()
			rally.regroup.observe(squad, map)
			rally.regroup.check_push(rally.push, pit.tick)
		elif rally.regroup != null:
			rally.regroup.leave(rally)
			rally.regroup = null
	rally.note(pit, map, squad.fallen(), rally.routed(squad))
	if rally.regroup != null:
		rally.regroup.report(squad, rally)
	kinds.covering = rally.active()
	car.note(arena)
	if n40 != null:
		n40.note(arena, pit, _n39_busy, map)
	slots.held.note(squad, pit)  # round 4: the men in cover hold their arc of the ring
	slots.plan(pit, map)


## The strafing velocity of a member that sees Rivet: to its slot, off a mate's line of fire.
func strafe(e: EnemyAgent, pit: EnemyPit, ring: float) -> Vector2:
	if parry.wary(e, pit):
		return parry.leave(e, pit, ring, slots.bearing(e.id))
	var hold: float = playbook.ring(e, ring, pit) if playbook != null else ring
	var v: Vector2 = slots.strafe(e, pit, allies.ring(hold))
	if not e.melee() and e.token:
		v += SquadLanes.sidestep(e, pit)
	return v + SquadLanes.give_way(e, pit)


## What the layer did in this run, for the gauge and a report.
func counts() -> Dictionary:
	var out: Dictionary = {
		"entry_sent": entry.total,
		"fallbacks": rally.calls,
		"pushes": rally.push.calls,
		"calls": rally.call.calls + rally.push.call.calls,
		"let_go": rally.released,
		"searches": sight.searches,
		"wall_wait_ticks": kinds.wall_wait_total,
		"reel_hold_ticks": allies.reel_ticks,
		"lob_close_ticks": allies.lob_ticks,
		"car_scatter_ticks": car.scatter_ticks,
	}
	if n40 != null:
		out.merge(n40.counts())
	if playbook != null:
		out.merge(playbook.counts())
	return out


## A squad order that overrides a member's own brain this tick: out of the line of a car Rivet
## drives, then the fallback. INF: none.
func order(mind: SquadMind, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	if not entry.beyond.is_empty() and entry.beyond.has(mind.agent.id):
		return entry.over_seam(mind, pit, map)  # n45: he starts past the block's seam
	if playbook != null and playbook.call.holds(mind.agent.id, pit.tick):
		return playbook.call.hold(mind)
	var out: Vector2 = car.scatter(mind.agent, pit)
	out = out if out.is_finite() else rally.velocity(mind, map)
	if playbook != null and not out.is_finite() and not (n40 != null and n40.turtle.sent_to(mind)):
		out = playbook.standoff.velocity(mind, pit, map)
	if n40 != null:
		out = n40.order(mind, pit, map, out)  # n40: a parked car as cover
	if mind.decision != null and not out.is_finite():
		out = mind.decision.turn.velocity(mind, pit, map)
	elif rally.regroup != null and not out.is_finite() and mind.agent.arch.id == &"riot_cop":
		if mind.sidestep == null:
			mind.sidestep = SquadDetour.new()
		out = mind.sidestep.unstuck(mind, pit, map)
	return out


## A member on an order of its own (running in from behind, falling back, on the line that
## comes again) or holding cover near Rivet (SquadRing): it takes no slot.
func busy(id: int) -> bool:
	return _n39_busy(id) or slots.held.ids.has(id) or (n40 != null and n40.busy(id))


## On an n39 order of its own (in from behind, falling back, on the push): n40 leaves it alone.
func _n39_busy(id: int) -> bool:
	return entry.inbound.has(id) or rally.ordered(id) or rally.push.has(id)


## True when `e` may send a round down its line: no mate on it, no winch hauling Rivet in.
func clear(e: EnemyAgent, pit: EnemyPit) -> bool:
	return not allies.reeling and SquadLanes.blocker(e, pit) == null


## The same for a kind with its own trigger (plant, turret, rocket): true with the flag off.
static func lane_open(e: EnemyAgent, pit: EnemyPit) -> bool:
	return pit.tactics == null or pit.tactics.clear(e, pit)


## True when the round a sweeping turret is about to fire along its barrel would go through a
## mate: the sweep goes on, that round is skipped. False with the flag off.
static func sweeps_mate(e: EnemyAgent, arena: CombatArena) -> bool:
	var pit: EnemyPit = arena.squad_ai.pit if arena.squad_ai != null else null
	if pit == null or pit.tactics == null:
		return false
	return SquadLanes.on_ray(e, pit, e.facing, e.arch.attack_m, e.arch.weapon.speed_mps)


static func lane_in(e: EnemyAgent, arena: CombatArena) -> bool:
	return arena.squad_ai == null or lane_open(e, arena.squad_ai.pit)


## True for a gunman whose slot lies far round Rivet: SquadMind sends it running to `waypoint`.
func runs(e: EnemyAgent) -> bool:
	return entry.inbound.has(e.id) or slots.runs(e.id)


func waypoint(e: EnemyAgent, pit: EnemyPit) -> Vector2:
	return entry.waypoint(e, pit) if entry.inbound.has(e.id) else slots.waypoint(e, pit)


## False into a guard that just parried, at a Rivet a winch is hauling in, and while a mate
## stands between `e` and Rivet: the round waits. (Round 1 held only the members that strafe;
## now the others have a way off a blocked line too: SquadKinds.)
func may_fire(e: EnemyAgent, pit: EnemyPit) -> bool:
	return not parry.wary(e, pit) and clear(e, pit) and not calling(e.id, pit.tick)


## True for the cop who is calling the fallback or the push (round 4, SquadCall): he holds fire.
func calling(id: int, tick: int) -> bool:
	if playbook != null and playbook.call.holds(id, tick):
		return true
	return rally.call.holds(id, tick) or rally.push.call.holds(id, tick)
