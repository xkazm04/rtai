class_name SquadPick
extends RefCounted
## n39 squad, round 4: who a fallback orders back. Round 2 ordered every gunman near Rivet whose
## way back did not pass him; against a Rivet who runs at one of them, that man turned his back
## and died on the way (in 7 of 18 fallbacks every man ordered back died). Now the man Rivet is
## running at, or standing over, is NOT ordered: he fights on where he stands. He goes with the
## others only when a mate covers him (a body between him and Rivet). And a man Rivet catches on
## the way back (CAUGHT_M) is let go of the order: he turns and fights rather than die running.

## A Rivet slower than this chases nobody.
const CHASE_MPS: float = 1.5
## Within this cone of Rivet's run (each side) a man is the one he runs at.
const CHASE_DEG: float = 30.0
## Inside this a man is in Rivet's reach: turning his back is the end of him.
const REACH_M: float = 4.0
## A mate this close to the line Rivet -> man (and nearer Rivet) covers him.
const COVER_M: float = 1.2
## A man on the way back that Rivet is on, this close, is let go of the order.
const CAUGHT_M: float = 7.0


## The gunmen near Rivet that are ordered back: their way back does not pass him, and he is not
## on them unless a mate covers them.
static func called(pit: EnemyPit, away: Vector2) -> Array[EnemyAgent]:
	var rivet: Vector2 = pit.rivet_pos
	var back: Vector2 = rivet + away * SquadRally.BACK_M
	var who: Array[EnemyAgent] = []
	for e: EnemyAgent in pit.agents:
		if e.pos.distance_to(rivet) > SquadRally.NEAR_M or not SquadRally.falls_back(e, pit.roster):
			continue
		var near: Vector2 = Geometry2D.get_closest_point_to_segment(rivet, e.pos, back)
		if near.distance_to(rivet) < SquadRally.PASS_M:
			continue
		if hunted(e, pit) and not covered(e, pit):
			continue
		who.append(e)
	return who


## True for the man Rivet is on: inside his reach, or ahead of him in his run.
static func hunted(e: EnemyAgent, pit: EnemyPit) -> bool:
	var to: Vector2 = e.pos - pit.rivet_pos
	if to.length() <= REACH_M:
		return true
	if pit.rivet_vel.length() < CHASE_MPS:
		return false
	return absf(rad_to_deg(pit.rivet_vel.angle_to(to))) <= CHASE_DEG


## True when another living member stands between `e` and Rivet, within COVER_M of that line.
static func covered(e: EnemyAgent, pit: EnemyPit) -> bool:
	var rivet: Vector2 = pit.rivet_pos
	var gap: float = e.pos.distance_to(rivet)
	for m: EnemyAgent in pit.agents:
		if m == e or m.pos.distance_to(rivet) >= gap:
			continue
		var on: Vector2 = Geometry2D.get_closest_point_to_segment(m.pos, rivet, e.pos)
		if on.distance_to(m.pos) <= COVER_M and m.pos.distance_to(rivet) > 1.0:
			return true
	return false


## Lets go of every ordered member (`place`) Rivet has caught on the way back: within CAUGHT_M,
## hunted and not covered. Returns how many were let go.
static func release(place: Dictionary[int, Vector2], pit: EnemyPit) -> int:
	var n: int = 0
	for e: EnemyAgent in pit.agents:
		if not place.has(e.id) or e.pos.distance_to(pit.rivet_pos) > CAUGHT_M:
			continue
		if hunted(e, pit) and not covered(e, pit):
			@warning_ignore("return_value_discarded")
			place.erase(e.id)
			n += 1
	return n
