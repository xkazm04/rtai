class_name SquadTactics
extends RefCounted
## n39 squad (`--squad-tactics=on`, also on under `--n39=on`; off = no object, the squad as
## before): the wave fights Rivet as a group. Each behaviour is its own small file:
##   SquadSlots  a bearing around Rivet per member, so the wave surrounds instead of queueing;
##   SquadLanes  nobody fires through a mate: the trigger waits and the shooter sidesteps;
##   SquadParry  a parry is answered: the members in the guard's arc stop feeding it and step out.
## ArenaSquad plans once per tick; SquadMind asks `strafe` where it used to orbit.

const FLAG: String = "--squad-tactics"

var slots: SquadSlots = SquadSlots.new()
var parry: SquadParry = SquadParry.new()


## Null when the flag is off: every hook is `if tactics != null`.
static func shipped() -> SquadTactics:
	return SquadTactics.new() if enabled() else null


## The lane flag wins over the umbrella: `--n39=on --squad-tactics=off` is the old squad.
static func enabled() -> bool:
	var own: String = LaunchArgs.value(FLAG)
	return own == "on" or (own != "off" and LaunchArgs.on("--n39"))


func plan(pit: EnemyPit, map: GuardRouteMap, arena: CombatArena) -> void:
	parry.note(arena)
	slots.plan(pit, map)


## The strafing velocity of a member that sees Rivet: to its slot, off a mate's line of fire.
func strafe(e: EnemyAgent, pit: EnemyPit, ring: float) -> Vector2:
	if parry.wary(e, pit):
		return parry.leave(e, pit, ring, slots.bearing(e.id))
	var v: Vector2 = slots.strafe(e, pit, ring)
	if not e.melee() and e.token:
		v += SquadLanes.sidestep(e, pit)
	return v


## True for a gunman whose slot lies far round Rivet: SquadMind sends it running to `waypoint`.
func runs(e: EnemyAgent) -> bool:
	return slots.runs(e.id)


func waypoint(e: EnemyAgent, pit: EnemyPit) -> Vector2:
	return slots.waypoint(e, pit)


## False into a guard that just parried, and for a member that can step aside (`strafes`)
## while a mate stands between it and Rivet: the round waits.
func may_fire(e: EnemyAgent, pit: EnemyPit, strafes: bool = true) -> bool:
	if parry.wary(e, pit):
		return false
	return not strafes or SquadLanes.blocker(e, pit) == null
