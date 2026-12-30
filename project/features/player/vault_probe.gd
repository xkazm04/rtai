class_name VaultProbe
extends RefCounted
## A press-time query. The nearest face wins, even when its height is unknown. Other solids
## along the crossing can veto it, including city cells underneath an arena station.

enum Contact { TARGET = 1, OTHER = 2 }


class Hit:
	extends RefCounted
	var reason: StringName = &"none"
	var entry: Vector2 = Vector2.ZERO
	var landing: Vector2 = Vector2.ZERO
	var box: Rect2
	var city_prop: VaultCity.Prop
	var kind: String = ""
	var height: float = INF
	var depth: float = 0.0
	## Cosine of the way against the face he enters by.
	var square: float = 0.0
	var over_hull: bool = false  # a car off its kerb (VaultHulls): `box` is only its outline
	var hull: Transform2D


var boxes: Dictionary[Rect2, String] = {}
var city: VaultCity
var hulls: VaultHulls = null  # n45 street-wrecks: the thrown cars
var max_height: float
var max_depth: float
var reach: float
var min_speed: float
var angle_cos: float
var land_clear: float
var heights: Dictionary[String, float] = {}


func _init(t: DataTable, row: Dictionary) -> void:
	max_height = t.num(row, "max_height_m")
	max_depth = t.num(row, "max_depth_m")
	reach = t.num(row, "reach_m")
	min_speed = t.num(row, "min_speed_mps")
	angle_cos = cos(deg_to_rad(t.num(row, "max_angle_deg")))
	land_clear = t.num(row, "land_clear_m")
	var h: Dictionary = t.object(row, "heights")
	for kind: String in h:
		heights[kind] = t.num(h, kind)


func stations(source: ArenaStations, base: Vector2) -> void:
	boxes.clear()
	for s: ArenaStation in source.stations:
		for prop: ArenaStation.Prop in s.props:
			if prop.kind in ArenaWalls.SOLID:
				var box: Rect2 = Rect2(base + prop.at - prop.size * 0.5, prop.size)
				boxes[box] = "" if boxes.has(box) else prop.kind


func clear_at(p: Vector2, r: float) -> bool:
	return contacts(p, r) == 0


## All solids touching the circle. For city props only occupied cells of the selected sprite
## count as the target, even if another cell lies inside its bounding rectangle.
func contacts(p: Vector2, r: float, hit: Hit = null) -> int:
	var mask: int = 0
	if hulls != null:
		mask = hulls.contacts(p, r, hit)
	for box: Rect2 in boxes:
		if _overlaps(p, r, box) and (hulls == null or not hulls.pieces.has(box)):
			var target: bool = hit != null and hit.city_prop == null and hit.box == box
			mask |= Contact.TARGET if target else Contact.OTHER
	if city == null:
		return mask
	for y: int in range(floori(p.y - r), floori(p.y + r) + 1):
		for x: int in range(floori(p.x - r), floori(p.x + r) + 1):
			if not city.cells.solid(x, y) or not _overlaps(p, r, Rect2(x, y, 1, 1)):
				continue
			var target: bool = hit != null and hit.city_prop != null
			target = target and city.cells.code_at(x, y) == SimConst.C_PROP
			target = target and city.owner(Vector2i(x, y)) == hit.city_prop
			mask |= Contact.TARGET if target else Contact.OTHER
	return mask


## A face + radius rounds to a Vector2. Subtracting the face back can measure less than r
## (e.g. 7.7 - 7.1). Accept the representable contact point; one float further inside still fails.
static func _overlaps(p: Vector2, r: float, box: Rect2) -> bool:
	var near: Vector2 = p.clamp(box.position, box.end)
	if p == near:
		return r > 0.0
	var d: Vector2 = p - near
	if d.length_squared() >= r * r:
		return false
	if d.x == 0.0 or d.y == 0.0:
		return p != near + d.normalized() * r
	# At a corner both coordinates rounded on ejection. Project their half-ULPs onto the
	# contact normal, so a rounded tangent remains clear even if its angle rounded as well.
	var half_bin: Vector2 = Vector2(_half_ulp(p.x), _half_ulp(p.y))
	return r - d.length() > half_bin.dot(d.normalized().abs()) + _half_ulp(r)


static func _half_ulp(x: float) -> float:
	return pow(2.0, floorf(log(maxf(absf(x), 1e-37)) / log(2.0)) - 24.0)


func find(p: Vector2, r: float, velocity: Vector2, heading: Vector2) -> Hit:
	var dir: Vector2 = velocity.normalized() if velocity != Vector2.ZERO else heading.normalized()
	var hit: Hit = Hit.new()
	if dir == Vector2.ZERO:
		return hit
	var nearby: Dictionary[Rect2, String] = (
		boxes.duplicate() if hulls == null else hulls.others(boxes)
	)
	var owners: Dictionary[Rect2, VaultCity.Prop] = {}
	var span: float = (reach + 2.0 * r + land_clear) / angle_cos + max_depth
	if city != null:
		city.collect(Rect2(p, Vector2.ZERO).expand(p + dir * span).grow(r), nearby, owners)
	var target: Rect2
	var nearest: Vector3 = Vector3(INF, INF, 0.0)
	for box: Rect2 in nearby:
		var ray: Vector3 = _interval(p, dir, box)
		if ray.x < nearest.x and ray.x * ray.z <= reach + r:
			target = box
			nearest = ray
	if hulls != null and hulls.first(p, dir, r, Vector2(nearest.x, reach + r), hit):
		hit.landing += dir * land_clear
		return _judged(hit, p, r, velocity.length(), nearby)
	if nearest.x == INF:
		return hit
	hit.entry = p + dir * nearest.x
	hit.depth = nearest.y - nearest.x
	hit.kind = nearby[target]
	hit.box = target
	hit.city_prop = owners.get(target)
	# A diagonal ray can exit through a different face. Growing the box also clears its corners.
	var far: float = _interval(p, dir, target.grow(r + 0.001)).y
	hit.landing = p + dir * (far + land_clear)
	hit.square = nearest.z
	return _judged(hit, p, r, velocity.length(), nearby)


func _judged(hit: Hit, p: Vector2, r: float, speed: float, nearby: Dictionary) -> Hit:
	hit.height = heights.get(hit.kind, INF)
	hit.reason = _verdict(hit, speed, hit.square)
	if hit.reason == &"ok" and _blocked(p, r, hit, nearby):
		hit.reason = &"landing_blocked"
	return hit


func _verdict(hit: Hit, speed: float, alignment: float) -> StringName:
	if hit.height > max_height:
		return &"too_high"
	if speed < min_speed:
		return &"too_slow"
	if alignment < angle_cos:
		return &"bad_angle"
	if hit.depth > max_depth:
		return &"too_deep"
	return &"ok"


func _blocked(p: Vector2, r: float, hit: Hit, nearby: Dictionary) -> bool:
	var end: Vector2 = hit.landing
	if not clear_at(p, r) or not clear_at(end, r):
		return true
	if hulls != null and hulls.bars(p, r, end, hit):
		return true
	var dir: Vector2 = p.direction_to(end)
	for box: Rect2 in nearby:
		if (
			(hit.over_hull or box != hit.box)
			and _interval(p, dir, box.grow(r)).x <= p.distance_to(end)
		):
			return true
	return false


## Ray/box slab entry, exit, and cosine against the entry face normal. Misses return INF.
static func _interval(p: Vector2, dir: Vector2, box: Rect2) -> Vector3:
	var enter: float = -INF
	var leave: float = INF
	var alignment: float = 0.0
	for axis: int in 2:
		if dir[axis] == 0.0:
			if p[axis] < box.position[axis] or p[axis] > box.end[axis]:
				return Vector3(INF, INF, 0.0)
			continue
		var a: float = (box.position[axis] - p[axis]) / dir[axis]
		var b: float = (box.end[axis] - p[axis]) / dir[axis]
		if minf(a, b) > enter:
			enter = minf(a, b)
			alignment = absf(dir[axis])
		leave = minf(leave, maxf(a, b))
	if leave < maxf(0.0, enter):
		return Vector3(INF, INF, 0.0)
	return Vector3(maxf(0.0, enter), leave, alignment)


## Compare with the arena body circles at the press, before the crossing starts.
static func landing_occupied(arena: CombatArena, landing: Vector2) -> bool:
	var table: BodyTable = ArenaBodies.table()
	var areas: FightAreas = arena.areas
	for h: Fighter in arena.hostiles:
		var fx: FighterFx = areas.fx.get(h.id) if areas != null else null
		if h.alive() and (fx == null or fx.down_ticks == 0):
			var separation: float = (
				table.radius(RivetBody.CLASS) + table.radius(ArenaBodies.class_of(h))
			)
			if landing.distance_squared_to(h.pos) < separation * separation:
				return true
	return false
