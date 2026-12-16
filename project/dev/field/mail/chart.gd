class_name MailChart
extends RefCounted
## Each sorting district has eight hand-laid gates. Negative Z is outbound.
## A gold route runs alongside a regular gate at the same depth.

const SIZE := 8
const VIOLET: Array[int] = [7, 15, 20]
const HATCH := 5.72
const BRIDGES: Array[int] = [1, 3, 7, 10, 12, 15, 17, 20, 23]
const HOOKS: Array[int] = [0, 4, 7, 10, 15, 20, 23]
const STOPS: Array[Vector3] = [
	Vector3(-4, 68, -39),
	Vector3(24, 73, -152),
	Vector3(49, 83, -266),
	Vector3(27, 75, -372),
	Vector3(-3, 61, -488),
	Vector3(-32, 53, -602),
	Vector3(-39, 63, -708),
	Vector3(-17, 82, -817),
	Vector3(13, 93, -939),
	Vector3(43, 75, -1054),
	Vector3(53, 50, -1161),
	Vector3(26, 35, -1279),
	Vector3(-9, 47, -1392),
	Vector3(-36, 69, -1509),
	Vector3(-57, 87, -1623),
	Vector3(-32, 98, -1734),
	Vector3(-4, 80, -1852),
	Vector3(24, 54, -1976),
	Vector3(51, 46, -2072),
	Vector3(25, 70, -2194),
	Vector3(-7, 90, -2308),
	Vector3(-44, 76, -2429),
	Vector3(-27, 57, -2538),
	Vector3(8, 68, -2650)
]
const FORKS: Dictionary[int,Vector2] = {
	2: Vector2(-12, 16),
	5: Vector2(12, -16),
	9: Vector2(-13, -15),
	13: Vector2(17, 11),
	16: Vector2(7, 18),
	19: Vector2(-18, -7),
	22: Vector2(-13, 15)
}
const SEA_LEVEL := 18.
const CEILING := 117.
const SPAWN := Vector3(0, 66, 0)


static func target(index: int, gold: bool = false) -> Vector3:
	var p := STOPS[clampi(index, 0, STOPS.size() - 1)]
	if gold and FORKS.has(index):
		var shift := FORKS[index]
		p.x += shift.x
		p.y += shift.y
	return p


static func radius(index: int, gold: bool = false) -> float:
	if gold:
		return 6.03
	if index == STOPS.size() - 1:
		return 10.86
	return 10.52 - floorf(index / float(SIZE)) * .98


static func xy(p: Vector3) -> Vector2:
	return Vector2(p.x, p.y)


static func spine(index: int, z: float) -> Vector3:
	var before := SPAWN if index == 0 else target(index - 1)
	var after := target(index)
	var s := clampf(inverse_lerp(before.z, after.z, z), 0., 1.)
	return before.lerp(after, s)


static func near(index: int, p: Vector3) -> bool:
	if not FORKS.has(index):
		return false
	var a := xy(p).distance_to(xy(target(index)))
	var b := xy(p).distance_to(xy(target(index, true)))
	return b < a and a > radius(index)


static func under(index: int) -> Vector3:
	var center := target(index)
	center.y = deck(index) - 16.
	return center


static func below(index: int, p: Vector3) -> bool:
	return index in VIOLET and p.y < deck(index)


static func choice(index: int, p: Vector3) -> Vector3:
	return under(index) if below(index, p) else target(index, near(index, p))


static func aperture(index: int, p: Vector3) -> float:
	return HATCH if below(index, p) else radius(index, near(index, p))


static func offset(index: int, p: Vector3) -> Vector2:
	return xy(choice(index, p) - p)


## Narrow the corridor near solid landmarks. Entering below a bridge keeps
## the lower path open where there is room beneath its truss.
static func rails(index: int, p: Vector3) -> Rect2:
	var x := spine(index, p.z).x
	var low := Vector2(x - 32., SEA_LEVEL)
	var high := Vector2(x + 32., CEILING)
	for i: int in range(maxi(0, index - 1), mini(STOPS.size(), index + 1)):
		var delta := p - STOPS[i]
		var ahead := absf(delta.z)
		if ahead >= 32.:
			continue
		var strength := 1. - smoothstep(14., 32., ahead)
		var width := 31.9 if i else 22.
		low.x = lerpf(low.x, maxf(low.x, STOPS[i].x - width), strength)
		high.x = lerpf(high.x, minf(high.x, STOPS[i].x + 31.9), strength)
		if i in BRIDGES:
			var road := deck(i)
			if road < SEA_LEVEL + 9.:
				low.y = lerpf(low.y, maxf(low.y, road + 6.), strength)
			elif p.y < road:
				high.y = minf(high.y, road - 8.5 * strength)
			else:
				low.y = maxf(low.y, road + 6. * strength)
		if i in HOOKS and delta.x * side(i) > -12.:
			var top := STOPS[i].y + arm(i)
			var guard := strength * smoothstep(-12., -5., delta.x * side(i))
			if top > CEILING - 6.:
				high.y = lerpf(high.y, minf(high.y, top - 4.1), guard)
			elif p.y < top:
				high.y = minf(high.y, top - 4.1 * guard)
			else:
				low.y = maxf(low.y, top + 5.4 * guard)
	return Rect2(low, high - low)


static func side(index: int) -> float:
	return 1. if index % 3 == 1 else -1.


static func deck(index: int) -> float:
	return maxf(9.4, STOPS[index].y - 25.)


static func arm(index: int) -> float:
	return radius(index) * 1.198 + 2.55
