class_name SquadCover
extends RefCounted
## n39 squad, round 3: a turtle circled, not only flanked. Round 2's ring turns round a Rivet
## who stands (SquadSpin), but most of the front sat behind the barricades on the side it came
## from (sticky cover, n32): a member hidden in cover takes no slot, so a turtle was flanked by
## the three or four that strafe and faced down by the rest. Now, once he has stood STILL_TICKS:
##   - a hold whose spot shares its arc round him (CROWD_RAD) with CROWD_N mates or more is let
##     go (reason TURTLE: SquadMind re-plans), and
##   - a new cover spot is taken only in an arc that is not crowded; with none near, the member
##     strafes to its slot like the rest and the turning ring carries it round him.
## Round a Rivet who moves, cover is chosen and kept exactly as before.

const TURTLE: StringName = &"turtle"
const STILL_MPS: float = 0.6
const STILL_TICKS: int = 48
const CROWD_RAD: float = 0.45
const CROWD_N: int = 2
## Mates farther from Rivet than this do not crowd an arc (they are not in the fight yet).
const NEAR_M: float = 20.0

## Holds let go for a turtle so far (the gauge).
var released: int = 0
var _still: int = 0


## Once per tick.
func note(pit: EnemyPit) -> void:
	_still = _still + 1 if pit.rivet_vel.length() < STILL_MPS else 0


func standing() -> bool:
	return _still >= STILL_TICKS


## SquadCoverHold.reason, and TURTLE for a hold in a crowded arc round a Rivet who stands.
static func reason(
	hold: SquadCoverHold, e: EnemyAgent, pit: EnemyPit, panicked: bool
) -> StringName:
	var why: StringName = SquadCoverHold.reason(hold, e, pit.rivet_pos, panicked)
	if why != SquadCoverHold.KEEP or pit.tactics == null or not pit.tactics.cover.standing():
		return why
	if crowded(e, hold.spot, pit):
		pit.tactics.cover.released += 1
		return TURTLE
	return why


## EnemySenses.best_cover over `boxes`; round a Rivet who stands, only the boxes whose spot lies
## in an arc that is not crowded (INF when there is none).
static func best(e: EnemyAgent, pit: EnemyPit, boxes: Array[Rect2]) -> Vector2:
	if pit.tactics == null or not pit.tactics.cover.standing():
		return EnemySenses.best_cover(e, pit.rivet_pos, boxes, pit.claims(e))
	var open: Array[Rect2] = []
	for r: Rect2 in boxes:
		var spot: Vector2 = EnemySenses.cover_spot(r, pit.rivet_pos, e.radius())
		if spot.is_finite() and not crowded(e, spot, pit):
			open.append(r)
	return EnemySenses.best_cover(e, pit.rivet_pos, open, pit.claims(e))


## True when CROWD_N or more living mates of `e` stand within CROWD_RAD of `at`'s bearing.
static func crowded(e: EnemyAgent, at: Vector2, pit: EnemyPit) -> bool:
	var bearing: float = (at - pit.rivet_pos).angle()
	var n: int = 0
	for o: EnemyAgent in pit.agents:
		if o == e or not o.alive() or o.pos.distance_to(pit.rivet_pos) > NEAR_M:
			continue
		var off: float = absf(angle_difference((o.pos - pit.rivet_pos).angle(), bearing))
		n += int(off <= CROWD_RAD)
	return n >= CROWD_N
