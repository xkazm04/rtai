class_name TorqueGround
extends RefCounted
## The street as Torque's leaps see it (TorqueWay, --torque-walls-n45): where his body has room,
## which straight ways are clear of every solid, the points he can kick off, the spots he can land.

## Kept clear of a solid on the way, short of his radius: brushing a corner is no crossing.
const GRAZE_M: float = 0.05
## A solid narrower than this is a post: nobody kicks off it.
const FACE_M: float = 1.2
const MOST_KICKS: int = 16
## A kick one can see: he runs at least RUN_M to the wall and leaps at least LEAP_M from it.
const RUN_M: float = 1.5
const LEAP_M: float = 4.0
## Landings tried round the spot he wants, all with Rivet still inside the ring.
const ASIDE_M: Array[float] = [0.9, 1.7]
const ASIDE_TURNS: int = 8


## Points just off the solids in reach: on each the one nearest to him, the one nearest to `want`
## and the one between. Nearest to him first, those with no run-up or no leap to speak of last.
static func kick_points(f: BossFight, want: Vector2, tuning: TorqueTuning) -> Array[Vector2]:
	var from: Vector2 = f.body.pos
	var off: float = f.body.radius_m + tuning.kick_skin_m
	var out: Array[Vector2] = []
	for box: Rect2 in walls_of(f).solids():
		if maxf(box.size.x, box.size.y) < FACE_M:
			continue
		if from.distance_to(from.clamp(box.position, box.end)) > tuning.kick_reach_m + off:
			continue
		for near: Vector2 in [from, from.lerp(want, 0.5), want]:
			var face: Vector2 = near.clamp(box.position, box.end)
			var on: Vector2 = face + face.direction_to(near) * off
			var far: bool = from.distance_to(on) > tuning.kick_reach_m
			if far or near.distance_to(face) <= off or on in out or not room(f, on):
				continue
			out.append(on)
	out.sort_custom(
		func(a: Vector2, b: Vector2) -> bool: return _cost(from, a, want) < _cost(from, b, want)
	)
	return out.slice(0, MOST_KICKS)


static func _cost(from: Vector2, at: Vector2, want: Vector2) -> float:
	var run: float = from.distance_to(at)
	return run + (100.0 if run < RUN_M or at.distance_to(want) < LEAP_M else 0.0)


## Free floor beside `want` with nothing solid between it and there, nearest first.
static func landings(f: BossFight, want: Vector2) -> Array[Vector2]:
	var walls: ArenaWalls = walls_of(f)
	var inner: Rect2 = f.track.walk.route().floor_rect().grow(-f.body.radius_m)
	var goal: Vector2 = walls.push_out(want.clamp(inner.position, inner.end), f.body.radius_m)
	var out: Array[Vector2] = []
	if room(f, goal):
		out.append(goal)
	for m: float in ASIDE_M:
		for i: int in ASIDE_TURNS:
			var at: Vector2 = goal + Vector2.from_angle(TAU * i / ASIDE_TURNS) * m
			if room(f, at) and not walls.blocks(at, goal):
				out.append(at)
	return out


static func room(f: BossFight, at: Vector2) -> bool:
	return f.track.walk.route().has_room(at, f.body.radius_m)


## His body goes `from` - `to` in a straight line and touches no solid.
static func clear(f: BossFight, from: Vector2, to: Vector2) -> bool:
	var walls: ArenaWalls = walls_of(f)
	var r: float = f.body.radius_m - GRAZE_M
	var start: Vector2 = walls.push_out(from, f.body.radius_m)
	for box: Rect2 in walls.boxes:
		if touches(box, start, to, r):
			return false
	for i: int in walls.moving.size():
		var into: Transform2D = walls.moving.frames[i].affine_inverse()
		var half: Vector2 = walls.moving.halves[i]
		if touches(Rect2(-half, half * 2.0), into * start, into * to, r):
			return false
	return true


## The segment a-b passes nearer than `r` to `box`.
static func touches(box: Rect2, a: Vector2, b: Vector2, r: float) -> bool:
	if not ArenaWalls._crosses(box.grow(r), a, b):
		return false
	if ArenaWalls._crosses(box, a, b):
		return true
	for end: Vector2 in [a, b]:
		if end.distance_to(end.clamp(box.position, box.end)) < r:
			return true
	for i: int in 4:
		var corner: Vector2 = box.position + box.size * Vector2(i % 2, i / 2)
		if Geometry2D.get_closest_point_to_segment(corner, a, b).distance_to(corner) < r:
			return true
	return false


## The walls as last observed; null in a bare fight or without the tracking layer (then the leaps
## are as they were).
static func walls_of(f: BossFight) -> ArenaWalls:
	return f.track.walk.route().solid_walls() if f.track != null and f.brain != null else null
