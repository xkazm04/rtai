class_name SquadLanes
extends RefCounted
## n39 squad: lines of fire. A ranged member never fires with a mate's body between its muzzle
## and Rivet (before: a third of the wave's rounds were fired through a mate's back). The
## blocked shooter keeps its token and steps sideways, away from the mate, until the line opens.
## Only a member that strafes is held (ArenaSquad._ranged): a planted or peeking signature kind
## cannot step aside, and a gun that stands silent behind a mate is worse than the round.

const PAD_M: float = 0.2
const NEAR_M: float = 0.3
## How far off a held gun's line a strafer walks before it stops giving way.
const GIVE_M: float = 0.6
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


## True when a living mate's body lies on the ray from `e` along `dir` inside `reach` metres (a
## turret's sweep points where its barrel is, not at Rivet). Round 4: with the round's `speed`,
## also where the mate will stand when the round gets to him (he walks into it on its way).
static func on_ray(
	e: EnemyAgent, pit: EnemyPit, dir: Vector2, reach: float, speed: float = 0.0
) -> bool:
	for o: EnemyAgent in pit.agents:
		if o == e or not o.alive() or o.arch.id == SCREEN:
			continue
		if _on(o.pos - e.pos, dir, reach, o.radius()):
			return true
		var t: float = maxf((o.pos - e.pos).dot(dir), 0.0) / speed if speed > 0.0 else 0.0
		if t > 0.0 and _on(o.pos + o.vel * t - e.pos, dir, reach, o.radius()):
			return true
	return false


static func _on(rel: Vector2, dir: Vector2, reach: float, radius: float) -> bool:
	var along: float = rel.dot(dir)
	return along > NEAR_M and along < reach and absf(rel.cross(dir)) < radius + PAD_M


## Round 2: the other half of the rule. A member that strafes and stands on the line of a gun
## that cannot step aside (a planted, paired or mounted kind holding a fire token) steps off
## that line, away from it, at its strafing speed. Zero when it is on nobody's line.
static func give_way(e: EnemyAgent, pit: EnemyPit) -> Vector2:
	for g: EnemyAgent in pit.agents:
		if g == e or g.melee() or not g.token or not g.sees or not g.alive():
			continue
		if NewFoes.is_kind(g.arch.id) or SquadSlots.steerable(g, pit.roster):
			continue
		var to: Vector2 = pit.rivet_pos - g.pos
		var dist: float = to.length()
		var dir: Vector2 = to / maxf(dist, 0.001)
		var rel: Vector2 = e.pos - g.pos
		var along: float = rel.dot(dir)
		var off: float = rel.cross(dir)
		if along < NEAR_M or along > dist - NEAR_M or absf(off) >= e.radius() + GIVE_M:
			continue
		var away: float = e.strafe_sign if is_zero_approx(off) else signf(off)
		return dir.orthogonal() * away * e.arch.strafe_mps
	return Vector2.ZERO


## A sideways step at strafe speed that takes `e` off the blocked line (zero when it is clear).
static func sidestep(e: EnemyAgent, pit: EnemyPit) -> Vector2:
	var o: EnemyAgent = blocker(e, pit)
	if o == null:
		return Vector2.ZERO
	var dir: Vector2 = e.pos.direction_to(pit.rivet_pos)
	var side: float = (o.pos - e.pos).cross(dir)
	var away: float = e.strafe_sign if is_zero_approx(side) else -signf(side)
	return dir.orthogonal() * away * e.arch.strafe_mps
