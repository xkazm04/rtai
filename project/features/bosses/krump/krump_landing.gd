class_name KrumpLanding
extends RefCounted
## Where the general lands when he ejects (n37: he landed 3.4 m behind the suit whatever stood
## there, and a suit by the parade wall dropped him behind it, where Rivet could not follow, for
## the rest of the fight). The spot behind the suit is kept when it is open; otherwise the first
## open one going round the suit. Open = inside the fight's floor with room to spare, in no
## solid box, and in sight of Rivet or of the floor's middle (the wreck itself hides nothing
## here). With no open spot round the suit he lands past Rivet, on the floor, in no box.

## A step longer than this (m in one tick: a dash, charge, hop or lunge) is stopped by a wall.
const FAST_M: float = 0.2
## The last resort: this far past Rivet, seen from the suit (m).
const PAST_RIVET_M: float = 2.5
## The wreck's picture hides a spot this far up the screen from it and this near its middle (m).
const HIDE_BACK_M: float = 0.8
const HIDE_HALF_M: float = 2.4
## Kept clear of the floor's edge (m), and the eight directions tried, as turns from "behind".
const EDGE_M: float = 1.2
const TURNS: Array[float] = [0.0, 0.125, -0.125, 0.25, -0.25, 0.375, -0.375, 0.5]


## The landing spot for `body` (the general, already placed behind the wreck); `rivet` = where
## Rivet stands.
static func pick(
	m: KrumpMoves, body: Fighter, walls: ArenaWalls, floor: Rect2, rivet: Vector2
) -> Vector2:
	var away: Vector2 = body.pos - m.wreck_at
	if walls == null or away.length() < 0.01:
		return body.pos
	var others: ArenaWalls = ArenaWalls.new()
	var own: Array[Rect2] = m.solids()
	for box: Rect2 in walls.boxes:
		if not own.has(box):
			others.boxes.append(box)
	for turn: float in TURNS:
		var at: Vector2 = m.wreck_at + away.rotated(TAU * turn)
		var seen: bool = not others.blocks(at, rivet) or not others.blocks(at, floor.get_center())
		if seen and not hidden(at, m.wreck_at) and open(at, body.radius_m, others, floor):
			return at
	var past: Vector2 = rivet + m.wreck_at.direction_to(rivet) * PAST_RIVET_M  # Rivet between them
	var inner: Rect2 = floor.grow(-EDGE_M)
	return walls.push_out(past.clamp(inner.position, inner.end), body.radius_m + 0.2)


## The spot is up the screen from the wreck, inside its drawn body: he would stand IN the suit's
## picture (the camera looks down from the south: the suit is drawn 5 m up from its feet).
static func hidden(at: Vector2, wreck: Vector2) -> bool:
	var d: Vector2 = at - wreck
	return d.y < -HIDE_BACK_M and absf(d.x) < HIDE_HALF_M


static func open(at: Vector2, r: float, walls: ArenaWalls, floor: Rect2) -> bool:
	if not floor.grow(-EDGE_M).has_point(at):
		return false
	return walls.push_out(at, r + 0.2).is_equal_approx(at)


## Where a body that stepped `from` -> `to` this tick ends: a fast step that crosses a solid box
## stays where it began (the stage only pushes a body out the nearest side of a box, so a dash,
## charge, hop or lunge went THROUGH the parade wall into the strip behind it). A walk is left
## to the stage: it slides round cover as before.
static func stopped(walls: ArenaWalls, from: Vector2, to: Vector2) -> Vector2:
	if walls == null or from == Vector2.INF or from.distance_to(to) <= FAST_M:
		return to
	if not walls.push_out(from, 0.0).is_equal_approx(from):
		return to  # he began inside a box: the stage is pushing him out of it
	return from if walls.blocks(from, to) else to
