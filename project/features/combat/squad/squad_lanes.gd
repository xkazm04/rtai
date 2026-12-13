class_name SquadLanes
extends RefCounted
## n39 squad: lines of fire. A ranged member never fires with a mate's body between its muzzle
## and Rivet (before: a third of the wave's rounds were fired through a mate's back). The
## blocked shooter keeps its token and steps sideways, away from the mate, until the line opens.
## Only a member that strafes is held (ArenaSquad._ranged): a planted or peeking signature kind
## cannot step aside, and a gun that stands silent behind a mate is worse than the round.

const PAD_M: float = 0.2
const NEAR_M: float = 0.3
## The shield robot's job is to stand in front of the guns (its `screen` signature): they fire
## past it as before, it never blocks a line.
const SCREEN: StringName = &"shield_robot"


## The nearest living mate on the segment from `e` to Rivet, or null.
static func blocker(e: EnemyAgent, pit: EnemyPit) -> EnemyAgent:
	var to: Vector2 = pit.rivet_pos - e.pos
	var dist: float = to.length()
	if dist < 2.0 * NEAR_M:
		return null
	var dir: Vector2 = to / dist
	var best: EnemyAgent = null
	var best_along: float = INF
	for o: EnemyAgent in pit.agents:
		if o == e or not o.alive() or o.arch.id == SCREEN:
			continue
		var rel: Vector2 = o.pos - e.pos
		var along: float = rel.dot(dir)
		if along < NEAR_M or along > dist - NEAR_M or along >= best_along:
			continue
		if absf(rel.cross(dir)) < o.radius() + PAD_M:
			best = o
			best_along = along
	return best


## A sideways step at strafe speed that takes `e` off the blocked line (zero when it is clear).
static func sidestep(e: EnemyAgent, pit: EnemyPit) -> Vector2:
	var o: EnemyAgent = blocker(e, pit)
	if o == null:
		return Vector2.ZERO
	var dir: Vector2 = e.pos.direction_to(pit.rivet_pos)
	var side: float = (o.pos - e.pos).cross(dir)
	var away: float = e.strafe_sign if is_zero_approx(side) else -signf(side)
	return dir.orthogonal() * away * e.arch.strafe_mps
