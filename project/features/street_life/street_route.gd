class_name StreetRoute
extends RefCounted
## Which way somebody runs from a fight on an open pavement (n43 street): to the door or corner
## that takes him away from Rivet and from every foe, straight or out along the kerb, never over
## the line between Rivet and the foe nearest to him. Further is fine; past a gun is not.

const PX: float = SimConst.PX_PER_M
## How far a way keeps from everybody in the fight.
const CLEAR_PX: float = 3.0 * PX
## One broken rule outweighs any detour on one street.
const BROKEN: float = 10000.0


## The way from `from` to the best of `ways`, corner by corner; `kerb_y` = the outer lane.
static func pick(
	from: Vector2, ways: Array[Vector2], kerb_y: float, env: StreetEnv
) -> PackedVector2Array:
	var best: PackedVector2Array = PackedVector2Array()
	var least: float = INF
	for way: Vector2 in ways:
		var straight: PackedVector2Array = [way]
		var round_it: PackedVector2Array = [Vector2(from.x, kerb_y), Vector2(way.x, kerb_y), way]
		for path: PackedVector2Array in [straight, round_it] as Array[PackedVector2Array]:
			var cost: float = price(from, path, env)
			if cost < least:
				least = cost
				best = path
	return best


## Its length, plus BROKEN for each leg that passes close to a fighter or crosses their line, and
## for an end that is nearer to the fight than the start.
static func price(from: Vector2, path: PackedVector2Array, env: StreetEnv) -> float:
	var danger: PackedVector2Array = env.foes.duplicate()
	if env.rivet != StreetEnv.NOWHERE:
		@warning_ignore("return_value_discarded")
		danger.append(env.rivet)
	var foe: Vector2 = _nearest(env.rivet, env.foes)
	var cost: float = 0.0
	var a: Vector2 = from
	for b: Vector2 in path:
		cost += a.distance_to(b)
		for d: Vector2 in danger:
			var near: Vector2 = Geometry2D.get_closest_point_to_segment(d, a, b)
			if near.distance_to(d) < minf(CLEAR_PX, a.distance_to(d) - 1.0):
				cost += BROKEN
		if foe != StreetEnv.NOWHERE and a != b:
			if Geometry2D.segment_intersects_segment(a, b, env.rivet, foe) != null:
				cost += BROKEN
		a = b
	if _closest(a, danger) < minf(_closest(from, danger), CLEAR_PX * 2.0):
		cost += BROKEN
	return cost


static func _nearest(at: Vector2, foes: PackedVector2Array) -> Vector2:
	var best: Vector2 = StreetEnv.NOWHERE
	if at != StreetEnv.NOWHERE:
		for f: Vector2 in foes:
			if best == StreetEnv.NOWHERE or f.distance_to(at) < best.distance_to(at):
				best = f
	return best


static func _closest(at: Vector2, danger: PackedVector2Array) -> float:
	var least: float = INF
	for d: Vector2 in danger:
		least = minf(least, d.distance_to(at))
	return least
