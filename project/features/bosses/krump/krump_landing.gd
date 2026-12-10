class_name KrumpLanding
extends RefCounted
## Where the general lands when he ejects (n37: he landed 3.4 m behind the suit whatever stood
## there, and a suit with its back to the parade wall dropped him behind it for the rest of the
## fight). The spot behind the suit is kept when it is on open floor; otherwise the first open one
## going round the suit. Open = inside the fight's floor with room to spare, in no solid box, and
## with nothing solid between it and the suit (the wreck itself does not count).

## Kept clear of the floor's edge (m), and the eight directions tried, as turns from "behind".
const EDGE_M: float = 2.5
const TURNS: Array[float] = [0.0, 0.125, -0.125, 0.25, -0.25, 0.375, -0.375, 0.5]


## The landing spot for `body` (the general, already placed behind the wreck).
static func pick(m: KrumpMoves, body: Fighter, walls: ArenaWalls, floor: Rect2) -> Vector2:
	var away: Vector2 = body.pos - m.wreck_at
	if walls == null or away.length() < 0.01:
		return body.pos
	var others: ArenaWalls = ArenaWalls.new()
	for box: Rect2 in walls.boxes:
		if not box.has_point(m.wreck_at):
			others.boxes.append(box)
	for turn: float in TURNS:
		var at: Vector2 = m.wreck_at + away.rotated(TAU * turn)
		if open(at, body.radius_m, others, floor) and not others.blocks(at, m.wreck_at):
			return at
	return floor.get_center()


static func open(at: Vector2, r: float, walls: ArenaWalls, floor: Rect2) -> bool:
	if not floor.grow(-EDGE_M).has_point(at):
		return false
	return walls.push_out(at, r + 0.2).is_equal_approx(at)
