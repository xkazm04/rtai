class_name GuardSides
extends RefCounted
## n45 (GuardRoom): which side of Rivet each of a boss's helpers has. The nearest bearing to where
## he stands that is open ground, not the boss's own side and not behind the boss's drawing, and
## far enough round from the helpers who have theirs already; whoever is in a blow keeps his. With
## no side left he comes in behind.

const DIRS: int = 24
## What a radian too close to another's side costs, next to a radian of walking.
const CROWD_K: float = 8.0
const KEEP_K: float = 0.5
## Radians the middle of the ground behind the boss's drawing counts as.
const SHADE_K: float = 1.5

var rules: GuardRules = GuardRules.shipped()
var bearing: Dictionary[int, float] = {}
## How far from Rivet each one's place is.
var ring: Dictionary[int, float] = {}
var _boss: BossFight
var _floor: Rect2


func _init(boss: BossFight, ground: Rect2) -> void:
	_boss = boss
	_floor = ground


func plan(up: Array[BossFight], r: Vector2, walls: ArenaWalls) -> void:
	var before: Dictionary[int, float] = bearing.duplicate()
	bearing.clear()
	ring.clear()
	if up.size() < 2:
		return
	var open: PackedFloat32Array = _open(up[0].body.radius_m, r, walls)
	var order: Array[BossFight] = up.duplicate()
	order.sort_custom(_first.bind(r))
	var taken: Array[float] = []
	for f: BossFight in order:
		var here: float = (f.body.pos - r).angle()
		var side: float = here
		ring[f.body.id] = rules.place_m
		if f.state == BossFight.State.IDLE:
			var was: float = before.get(f.body.id, here)
			side = _pick(open, here, was, taken, r)
			if crowding(side, taken, r) > rules.side_rad * 0.5:
				ring[f.body.id] += rules.behind_m
		bearing[f.body.id] = side
		taken.append(side)


## Whoever is in a blow has his side; then the nearest to Rivet chooses first.
static func _first(a: BossFight, b: BossFight, r: Vector2) -> bool:
	var a_free: bool = a.state == BossFight.State.IDLE
	if a_free != (b.state == BossFight.State.IDLE):
		return not a_free
	var da: float = a.body.pos.distance_squared_to(r)
	var db: float = b.body.pos.distance_squared_to(r)
	return da < db or (da == db and a.body.id < b.body.id)


func _pick(
	open: PackedFloat32Array, here: float, was: float, taken: Array[float], r: Vector2
) -> float:
	var best: float = here
	var least: float = INF
	for a: float in open:
		var cost: float = CROWD_K * crowding(a, taken, r)
		cost += absf(angle_difference(here, a)) + KEEP_K * absf(angle_difference(was, a))
		if cost < least - 0.0001:
			least = cost
			best = a
	return best


## Radians `a` is too close to the sides taken and to the boss's own.
func crowding(a: float, taken: Array[float], r: Vector2) -> float:
	var sum: float = 0.0
	for o: float in taken:
		sum += maxf(rules.side_rad - absf(angle_difference(a, o)), 0.0)
	var to: Vector2 = _boss.body.pos - r
	if _boss.state != BossFight.State.DEFEATED and to.length() < rules.boss_near_m:
		sum += maxf(rules.boss_rad - absf(angle_difference(a, to.angle())), 0.0)
		var p: Vector2 = r + Vector2.from_angle(a) * rules.place_m
		sum += maxf(1.0 - ((p - rules.shade(_boss)) / rules.boss_m).length(), 0.0) * SHADE_K
	return sum


## The bearings with free ground at a place's distance and nothing solid on the way to Rivet.
func _open(radius: float, r: Vector2, walls: ArenaWalls) -> PackedFloat32Array:
	var out: PackedFloat32Array = PackedFloat32Array()
	var inner: Rect2 = _floor.grow(-radius)
	for i: int in DIRS:
		var a: float = wrapf(TAU * i / DIRS, -PI, PI)
		var p: Vector2 = r + Vector2.from_angle(a) * rules.place_m
		var free: bool = inner.has_point(p)
		if free and walls != null:
			free = walls.push_out(p, radius) == p and not walls.blocks(r, p)
		if free:
			@warning_ignore("return_value_discarded")
			out.append(a)
	return out


func write_state(out: StreamPeerBuffer) -> void:
	for id: int in bearing:
		out.put_32(id)
		out.put_float(bearing[id])
