class_name SquadSight
extends RefCounted
## n39 squad, round 2: what the squad knows about where Rivet is. Before, a member with no line
## walked the route to his TRUE position; the squad could not lose him. Now the squad shares
## one last-seen spot (any member that sees him tells the rest: they have radios). When NOBODY
## has seen him for LOST_TICKS the blind members search: one walks to the spot, one on along
## the way he was heading, two to the sides, and every LEG_TICKS each moves on to the next of
## those spots. Anyone seeing him ends it; after GIVE_UP_TICKS they hear him and come as before
## (no fight can stall on a squad that never finds him). GuardSearch is the same for a guard.

const LOST_TICKS: int = 45
const GIVE_UP_TICKS: int = 8 * SimClock.TICK_RATE
const LEG_TICKS: int = 2 * SimClock.TICK_RATE
const FAN_M: float = 5.0
## Nearer than this he is in reach, whatever stands beside them.
const ROUND_M: float = 2.5

var last: Vector2 = Vector2.INF
var heading: Vector2 = Vector2.ZERO
var blind: int = 0
## Searches begun so far (a run's count).
var searches: int = 0
## n43 --hunters-n43: what the squad knows (null = off).
var knows: SquadMemory = null


## Once per tick, from the members' sight on the tick before.
func note(pit: EnemyPit, memory: SquadMemory = null) -> void:
	knows = memory
	if memory != null:  # n43: the memory keeps the last spot; this layer only repeats it
		last = memory.spot
		heading = memory.heading
		blind = memory.blind
		searches = memory.losses
		return
	var seen: bool = pit.agents.is_empty()
	for e: EnemyAgent in pit.agents:
		seen = seen or e.sees
	if not seen:
		blind += 1
		searches += int(blind == LOST_TICKS + 1 and last.is_finite())
		return
	if last.is_finite() and not pit.rivet_pos.is_equal_approx(last):
		heading = last.direction_to(pit.rivet_pos)
	last = pit.rivet_pos
	blind = 0


## n43: a club or claw man who sees Rivet over a parked car walks round it. Straight at him he
## stood pressed against the car for the rest of the fight. False with --hunters-n43 off.
static func walled(e: EnemyAgent, pit: EnemyPit, map: GuardRouteMap) -> bool:
	if SquadMemory.of(pit) == null or not e.melee():
		return false
	return e.pos.distance_to(pit.rivet_pos) > ROUND_M and not map.clear_line(e.pos, pit.rivet_pos)


## Where a member with no line walks; Rivet himself with the flag off.
static func where(e: EnemyAgent, pit: EnemyPit) -> Vector2:
	return pit.rivet_pos if pit.tactics == null else pit.tactics.sight.goal(e, pit)


func searching() -> bool:
	if knows != null:
		return knows.lost()
	return last.is_finite() and blind > LOST_TICKS and blind <= GIVE_UP_TICKS


## Where a member without a line walks: Rivet himself while the squad knows where he is, its
## own search spot while it does not.
func goal(e: EnemyAgent, pit: EnemyPit) -> Vector2:
	if knows != null or not searching():
		return pit.rivet_pos  # n43: already this member's own search spot (SquadMemory.show)
	@warning_ignore("integer_division")
	var k: int = (e.id + (blind - LOST_TICKS) / LEG_TICKS) % 4
	var on: Vector2 = heading if heading != Vector2.ZERO else Vector2.RIGHT
	var spot: Vector2 = last
	if k == 1:
		spot += on * FAN_M
	elif k >= 2:
		spot += on.orthogonal() * (FAN_M if k == 2 else -FAN_M)
	return spot.clamp(pit.bounds.position, pit.bounds.end)
