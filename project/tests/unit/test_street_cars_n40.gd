extends GutTest
## d40 vehicles (owner call 4): `street_cars_n40` adds parked cars to the gauntlet street under the
## n40 cars: every segment parks one or more. Each added car stands GATE_M or more into its segment
## (just past the block gate a cop behind a car is out of Rivet's reach until the wave timeout),
## and keeps off the segment's cover props, its other cars, its foe spawns, its zebra crossing and
## its landmark's floor print (the kiosk square, the market strips, the bus bay, the dock hatch:
## GauntletLandmarks.ground), and leaves a clear middle lane; off, the rows are the w07 ones.

const GAUNTLET: String = "res://data/tables/gauntlet.json"
const FOOT: Vector2 = GauntletCars.FOOT
const PROP_GAP_M: float = 0.8
const CAR_GAP_M: float = 1.0
const SPAWN_GAP_M: float = 1.2
const CROSSING_GAP_M: float = 1.0
const LANE_M: float = 3.5
const HALF_ROAD_M: float = 6.0
const GATE_M: float = 8.0

var _actions_before: Array[StringName] = []


func before_all() -> void:
	_actions_before = InputMap.get_actions()


func after_all() -> void:
	for id: StringName in InputMap.get_actions():
		if not _actions_before.has(id):
			InputMap.erase_action(id)


func after_each() -> void:
	GauntletCars.mode = &""
	CarsN40.override = ""


func test_off_the_rows_are_the_w07_rows() -> void:
	var rules: VehicleCombatRules = VehicleCombatRules.shipped()
	assert_eq(rules.street_rows(false), rules.street_cars)


func test_on_every_segment_parks_a_car_and_keeps_its_own_rows_first() -> void:
	var rules: VehicleCombatRules = VehicleCombatRules.shipped()
	var rows: Dictionary = rules.street_rows(true)
	for seg: Dictionary in _segments():
		var id: String = seg["id"]
		var own: Array = rules.street_cars.get(id, [])
		var all: Array = rows.get(id, [])
		assert_gte(all.size(), 1, id)
		for i: int in own.size():
			var mine: Dictionary = all[i]
			var was: Dictionary = own[i]
			assert_eq(mine, was, id)


func test_every_added_car_keeps_clear_of_props_spawns_crossing_and_the_middle_lane() -> void:
	var rows: Dictionary = VehicleCombatRules.shipped().street_rows(true)
	for seg: Dictionary in _segments():
		var id: String = seg["id"]
		var cars: Array[Rect2] = []
		for row: Dictionary in rows.get(id, []):
			cars.append(_car(row))
		var props: Array[Rect2] = _cover(seg)
		var own: Array = VehicleCombatRules.shipped().street_cars.get(id, [])
		for k: int in range(own.size(), cars.size()):  # the w07 rows stand as they were
			var c: Rect2 = cars[k]
			var where: String = "%s car %d" % [id, k]
			assert_true(
				c.get_center().x >= GATE_M and c.end.x <= _num(seg, "length_m"), where + " in"
			)
			assert_true(absf(c.get_center().y) + FOOT.y * 0.5 <= HALF_ROAD_M, where + " kerb")
			for p: Rect2 in props:
				assert_false(c.grow(PROP_GAP_M).intersects(p), where + " prop")
			for j: int in k:
				assert_false(c.grow(CAR_GAP_M).intersects(cars[j]), where + " car")
			for s: Array in seg["spawns"]:
				var at: Vector2 = _xy(s)
				assert_false(c.grow(SPAWN_GAP_M).has_point(at), where + " spawn")
			if seg.has("crossing"):
				assert_false(
					c.grow(CROSSING_GAP_M).intersects(_rect(_dict(seg, "crossing"))),
					where + " zebra"
				)
			assert_gte(_lane(c, props + cars), LANE_M, where + " lane")
			for slab: Rect2 in _prints(seg):
				assert_false(c.intersects(slab), where + " floor print")


func test_the_street_parks_the_added_cars_under_the_n40_cars() -> void:
	GauntletCars.mode = &"on"
	CarsN40.override = "on"
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	var s: GauntletSession = GauntletSession.open_street(bus, data, GauntletRun.new())
	autofree(s.world)
	var rows: Dictionary = VehicleCombatRules.shipped().street_rows(true)
	var want: int = 0
	for seg: GauntletSegment in s.street.window:
		var here: Array = rows.get(String(seg.id), [])
		want += here.size()
	assert_eq(s.cars.parked.size(), want)
	assert_eq(s.stage.vehicles.cars.size(), want)


## The widest clear span across the road (y) beside car `c`, over its length, between solids.
static func _lane(c: Rect2, solids: Array[Rect2]) -> float:
	var cuts: Array[Vector2] = [Vector2(-INF, -HALF_ROAD_M), Vector2(HALF_ROAD_M, INF)]
	for r: Rect2 in solids:
		if r.position.x < c.end.x and r.end.x > c.position.x:
			cuts.append(Vector2(r.position.y, r.end.y))
	cuts.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var best: float = 0.0
	var reach: float = cuts[0].y
	for cut: Vector2 in cuts:
		best = maxf(best, cut.x - reach)
		reach = maxf(reach, cut.y)
	return best


## The landmark floor prints a parked car would stand on (GauntletLandmarks.ground's rects).
static func _prints(seg: Dictionary) -> Array[Rect2]:
	var deck: Dictionary = seg["dressing"]
	var length: float = _num(seg, "length_m")
	match str(deck["landmark"]):
		"square":
			return [Rect2(4.0, -HALF_ROAD_M, length - 8.0, HALF_ROAD_M * 2.0)]
		"market":
			return [Rect2(6.0, -5.2, length - 12.0, 2.4), Rect2(6.0, 2.8, length - 12.0, 2.4)]
		"bus":
			return [Rect2(10.0, -5.6, 12.0, 3.5)]
		"dock":
			return [Rect2(2.0, -HALF_ROAD_M, length - 4.0, 3.25)]
	return []


static func _car(row: Dictionary) -> Rect2:
	var at: Array = row["at"]
	return Rect2(_xy(at) - FOOT * 0.5, FOOT)


static func _rect(box: Dictionary) -> Rect2:
	var at: Array = box["at"]
	var size: Array = box["size"]
	var sz: Vector2 = _xy(size)
	return Rect2(_xy(at) - sz * 0.5, sz)


## The segment's props other than its two 1 m street walls.
static func _cover(seg: Dictionary) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for p: Dictionary in seg["props"]:
		var size: Array = p["size"]
		if str(p["kind"]) == "wall_high" and _xy(size).y <= 1.0:
			continue
		out.append(_rect(p))
	return out


static func _segments() -> Array[Dictionary]:
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(GAUNTLET))
	var segs: Array = raw["segments"]
	var out: Array[Dictionary] = []
	for seg: Dictionary in segs:
		out.append(seg)
	return out


static func _xy(pair: Array) -> Vector2:
	var x: float = pair[0]
	var y: float = pair[1]
	return Vector2(x, y)


static func _num(row: Dictionary, key: String) -> float:
	var v: float = row[key]
	return v


static func _dict(row: Dictionary, key: String) -> Dictionary:
	var v: Dictionary = row[key]
	return v
