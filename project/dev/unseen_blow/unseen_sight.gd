class_name UnseenSight
extends RefCounted
## n45 unseen-blow (dev): what of a foe a player sees at one tick, reckoned from the ground and not
## from the drawing: each body is a box standing on its own spot, as large as its card is drawn, in
## metres of the 70 degree picture at 32 px/m that follows Rivet. Who stands nearer the camera is
## drawn over who stands behind (RigDepthSort), a parked car over who stands behind it, and Rivet
## over everybody (RivetSeen). The street's other props are painted on the floor and hide nobody.

## Half the 16:9 picture (1422 x 800 px at 32 px/m).
const HALF: Vector2 = Vector2(22.2, 12.5)
## sin(70): a metre of ground up the screen.
const GROUND_K: float = 0.94
const COLS: int = 5
const ROWS: int = 9
const ARM_ROWS: int = 4
## Drawn width and height of a card (m of screen), by kind; the rest are men.
const MAN: Vector2 = Vector2(0.8, 1.9)
const RIVET: Vector2 = Vector2(1.3, 2.3)
const SIZES: Dictionary[StringName, Vector2] = {
	&"riot_cop": Vector2(0.95, 1.9),
	&"robot_thug": Vector2(1.5, 2.3),
	&"robot_gunner": Vector2(1.2, 2.0),
	&"sentry_turret": Vector2(1.2, 1.3),
	&"shield_robot": Vector2(1.4, 2.0),
	&"war_machine": Vector2(1.9, 2.7),
	&"pouncer": Vector2(1.2, 1.1),
	&"winch": Vector2(1.4, 1.9),
	&"lobber": Vector2(1.1, 1.7),
	&"snapper": Vector2(1.1, 1.7),
}
## A card is not a full box: this much of its width hides what is behind it.
const SOLID_K: float = 0.8

## A parked car: half its hull, and how far its roof is drawn up the screen past its far side.
const CAR_HALF: Vector2 = Vector2(2.3, 0.95)
const CAR_UP_M: float = 0.55
## A man crouched behind a car (SquadCars) is this much of himself.
const CROUCH_K: float = 0.65


## A foe's parts: in the picture, hidden behind mates, hidden behind Rivet (0..1 of his box).
class Seen:
	var inside: float = 1.0
	var mates: float = 0.0
	var rivet: float = 0.0
	var by: StringName = &""
	## The same for the upper part of him alone, where a raised arm is: how much is to be seen.
	var arm: float = 1.0

	func open() -> float:
		return inside - mates - rivet


static func box(at: Vector2, size: Vector2) -> Rect2:
	return Rect2(at.x - size.x * 0.5, at.y * GROUND_K - size.y, size.x, size.y)


static func size_of(kind: StringName) -> Vector2:
	return SIZES.get(kind, MAN)


static func own_box(h: Fighter, arena: CombatArena) -> Rect2:
	var size: Vector2 = size_of(h.archetype)
	var tactics: SquadTactics = arena.squad_ai.pit.tactics
	if tactics != null and tactics.n40 != null and tactics.n40.cars.held.has(h.id):
		size.y *= CROUCH_K
	return box(h.pos, size)


## The parked cars `h` stands behind, as they are drawn.
static func cars_over(h: Fighter, arena: CombatArena) -> Array[Rect2]:
	var out: Array[Rect2] = []
	if not arena.has_meta(SquadCarBoxes.STREET):
		return out
	var svc: VehicleService = arena.get_meta(SquadCarBoxes.STREET)
	for b: VehicleBody in svc.cars:
		var half: Vector2 = CAR_HALF
		if absf(b.head.y) > absf(b.head.x):
			half = Vector2(half.y, half.x)
		if h.pos.y > b.pos.y + half.y or h.pos.distance_to(b.pos) > 5.0:
			continue
		var top: float = (b.pos.y - half.y) * GROUND_K - CAR_UP_M
		var low: float = (b.pos.y + half.y) * GROUND_K
		out.append(Rect2(b.pos.x - half.x, top, half.x * 2.0, low - top))
	return out


static func look(h: Fighter, arena: CombatArena) -> Seen:
	var out: Seen = Seen.new()
	var mine: Rect2 = own_box(h, arena)
	var middle: Vector2 = Vector2(arena.rivet.pos.x, arena.rivet.pos.y * GROUND_K)
	var picture: Rect2 = Rect2(middle - HALF, HALF * 2.0)
	var over: Array[Rect2] = cars_over(h, arena)
	var kinds: Array[StringName] = []
	for _car: Rect2 in over:
		kinds.append(&"car")
	_mates_over(h, arena, over, kinds)
	var him: Rect2 = box(arena.rivet.pos, Vector2(RIVET.x * SOLID_K, RIVET.y))
	var n: Vector3i = Vector3i.ZERO
	var arm: int = 0
	for i: int in COLS * ROWS:
		@warning_ignore("integer_division")
		var cell: Vector2 = Vector2((i % COLS + 0.5) / COLS, (i / COLS + 0.5) / ROWS)
		var p: Vector2 = mine.position + mine.size * cell
		if not picture.has_point(p):
			continue
		var open: int = n.x - n.y - n.z
		n.x += 1
		if him.has_point(p):
			n.z += 1
			continue
		for k: int in over.size():
			if over[k].has_point(p):
				n.y += 1
				out.by = kinds[k]
				break
		arm += int(i < COLS * ARM_ROWS and n.x - n.y - n.z > open)
	var all: float = float(COLS * ROWS)
	out.inside = n.x / all
	out.mates = n.y / all
	out.rivet = n.z / all
	out.arm = arm / float(COLS * ARM_ROWS)
	return out


## Adds the mates nearer the camera, and what they are.
static func _mates_over(
	h: Fighter, arena: CombatArena, over: Array[Rect2], kinds: Array[StringName]
) -> void:
	for o: Fighter in arena.hostiles:
		if o == h or not o.alive() or o.pos.y <= h.pos.y or o.pos.distance_to(h.pos) > 4.0:
			continue
		var size: Vector2 = size_of(o.archetype)
		over.append(box(o.pos, Vector2(size.x * SOLID_K, size.y)))
		kinds.append(o.archetype)
