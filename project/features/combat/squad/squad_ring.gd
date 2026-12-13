class_name SquadRing
extends RefCounted
## n39 squad, round 4: the ring counts the men in cover. Before, SquadSlots spread the members
## that strafe evenly over EVERY open bearing round Rivet, the arc the barricade men already hold
## included, and a member hidden behind a box took a slot it never walked to. Round a Rivet who
## stands behind his guard most of the front sits at the barricades (sticky cover), so the three
## or four that strafe were planned into the same half of the ring: flanked, not circled. Now a
## cover holder's bearing counts as held: the bearings near it are not offered to the strafers,
## who spread over the rest of the ring, and the holder takes no slot of its own. Only round a
## Rivet who has stood as long as SquadSpin waits: round one who moves the ring is as before (an
## eight-seed run with the rule always on measured both sides 0.232 -> 0.198).

## A member in cover this close to Rivet holds its bearing.
const HELD_M: float = 16.0
## Open bearings this close to a held bearing (each side) are not offered to the strafers.
const HELD_RAD: float = 0.5
## Ticks Rivet stands (SquadSpin's pace and wait) before the cover holders hold their arc.
const STAND_TICKS: int = SquadSpin.STILL_PLANS * SquadSlots.PLAN_TICKS

## The ids of the cover holders and their bearings from Rivet (this plan).
var ids: Dictionary[int, bool] = {}
var bearings: PackedFloat32Array = PackedFloat32Array()
var _still: int = 0


## Once a tick: every member in cover within HELD_M of a Rivet who stands, from the minds.
func note(squad: ArenaSquad, pit: EnemyPit) -> void:
	ids.clear()
	bearings = PackedFloat32Array()
	_still = _still + 1 if pit.rivet_vel.length() < SquadSpin.STILL_MPS else 0
	if _still <= STAND_TICKS:
		return
	for mind: SquadMind in squad.minds.values():
		var e: EnemyAgent = mind.agent
		if mind.motion != EnemyAgent.State.COVER or e.pos.distance_to(pit.rivet_pos) > HELD_M:
			continue
		ids[e.id] = true
		@warning_ignore("return_value_discarded")
		bearings.append(fposmod((e.pos - pit.rivet_pos).angle(), TAU))


## `open` without the bearings near a held one; `open` itself when that leaves fewer bearings
## than `members` (the strafers the plan spreads).
func thin(open: PackedFloat32Array, members: Array[EnemyAgent]) -> PackedFloat32Array:
	if bearings.is_empty():
		return open
	var out: PackedFloat32Array = PackedFloat32Array()
	for a: float in open:
		var free: bool = true
		for h: float in bearings:
			free = free and absf(angle_difference(a, h)) > HELD_RAD
		if free:
			@warning_ignore("return_value_discarded")
			out.append(a)
	return out if out.size() >= members.size() else open
