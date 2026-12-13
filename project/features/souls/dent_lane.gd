class_name DentLane
extends RefCounted
## n31 ghost 15 (the owner: no placement marker, a short wind-up, then the ram). Dent's ram lane
## runs from Rivet's side along the aim to the spot. A hold-mode row lays it at the release; a
## drop-mode row lays it on the press and keeps it through the wind-up (a foe can step out).

## A body closer than this to the lane line counts as on it (n32 ghost 03 side shove).
const ON_LINE_M: float = 0.05


## Lay the lane from Rivet's side along the ghost's facing to its spot, both wall-clipped; the
## facing follows the lane. False when the lane has no length (nothing is rammed).
static func lay(stage: CollectCallStage, ghost: GhostDeploy) -> bool:
	var rivet: Fighter = stage.arena.rivet
	var side: Vector2 = ghost.facing.orthogonal() * rivet.radius_m
	ghost.origin = GhostDeploySpot.clip(stage, rivet.pos, rivet.pos + side)
	ghost.spot = GhostDeploySpot.clip(stage, ghost.origin, ghost.spot)
	var dir: Vector2 = ghost.origin.direction_to(ghost.spot)
	if dir == Vector2.ZERO:
		return false
	ghost.facing = dir
	return true


## An exposed live hostile within half_m of the lane: its centre (hold), or its body (drop:
## the foe's radius counts, as in Tonnage's circle).
static func reaches(foe: Fighter, from: Vector2, to: Vector2, half_m: float, body: bool) -> bool:
	if not foe.alive() or not foe.exposed:
		return false
	var near: Vector2 = Geometry2D.get_closest_point_to_segment(foe.pos, from, to)
	return near.distance_to(foe.pos) <= half_m + (foe.radius_m if body else 0.0)


## n32 ghost 03: the side shove out of the lane, perpendicular to it, to the side the body is
## already on; a body on the line goes away from the nearer wall (the side whose push_out
## moves the landing less), else left of the aim.
static func side_dir(
	stage: CollectCallStage, foe: Fighter, from: Vector2, to: Vector2, m: float
) -> Vector2:
	var left: Vector2 = from.direction_to(to).orthogonal()
	var near: Vector2 = Geometry2D.get_closest_point_to_segment(foe.pos, from, to)
	var across: float = (foe.pos - near).dot(left)
	if absf(across) > ON_LINE_M:
		return left if across > 0.0 else -left
	var to_left: Vector2 = foe.pos + left * m
	var to_right: Vector2 = foe.pos - left * m
	var lost_left: float = DentStage.push_out(stage, to_left, foe.radius_m).distance_to(to_left)
	var lost_right: float = DentStage.push_out(stage, to_right, foe.radius_m).distance_to(to_right)
	return -left if lost_right < lost_left else left


## n32 ghost 03: a short stagger after the shove (the squad mind's stun_until, as Ohm's short),
## so the body does not step straight back into the lane (0 ticks or a dead body: nothing).
static func stagger(arena: CombatArena, foe: Fighter, ticks: int) -> void:
	var squad: ArenaSquad = arena.squad_ai
	if ticks <= 0 or not foe.alive() or squad == null or not squad.owns(foe):
		return
	var mind: SquadMind = squad.mind_for(foe)
	mind.stun_until = maxi(mind.stun_until, arena.tick + ticks)
	mind.agent.token = false
	mind.agent.vel = Vector2.ZERO
	SoulFoes.drop(arena, foe)  # n39: a held pouncer or winch ends its attack now
