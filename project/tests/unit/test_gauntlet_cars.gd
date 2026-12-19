extends GutTest
## GauntletCars (w07 VC-06): off, the street has no car service; on, every window segment with
## `street_cars` rows has its cars parked (and their cover props in the walls), cars of a segment
## that left the window are dropped, and parking draws no RNG (the street's seeded sequence is
## unchanged).

var _actions_before: Array[StringName] = []
var _sessions: Array[GauntletSession] = []


func before_all() -> void:
	_actions_before = InputMap.get_actions()


## The street session installs the shipped InputMap; erase what it added (09 CH-04 leak guard).
func after_all() -> void:
	for id: StringName in InputMap.get_actions():
		if not _actions_before.has(id):
			InputMap.erase_action(id)


func after_each() -> void:
	for s: GauntletSession in _sessions:
		s.close()
	_sessions.clear()
	GauntletCars.mode = &""


func _open() -> GauntletSession:
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	var run: GauntletRun = GauntletRun.new()
	run.seed = 3  # loading_bay starts with two cars, even without the n40 extra rows
	var s: GauntletSession = GauntletSession.open_street(bus, data, run)
	_sessions.append(s)
	return s


func _rows_in_window(s: GauntletSession) -> int:
	var n: int = 0
	for seg: GauntletSegment in s.street.window:
		var rows: Array = VehicleCombatRules.shipped().street_cars.get(String(seg.id), [])
		n += rows.size()
	return n


func test_off_the_street_has_no_cars() -> void:
	var s: GauntletSession = _open()
	assert_null(s.cars)
	assert_null(s.stage.vehicles)


func test_on_the_window_segments_park_their_cars() -> void:
	GauntletCars.mode = &"on"
	var s: GauntletSession = _open()
	assert_not_null(s.cars)
	assert_eq(s.stage.vehicles.cars.size(), _rows_in_window(s))
	assert_eq(s.cars.parked.size(), _rows_in_window(s))


func test_leaving_segments_drop_their_cars_and_no_rng_is_drawn() -> void:
	var plain: GauntletSession = _open()
	GauntletCars.mode = &"on"
	var s: GauntletSession = _open()
	for x: float in [60.0, 120.0, 200.0]:
		@warning_ignore("return_value_discarded")
		plain.street.advance_to(x)
		s.stage.arena.rivet.pos.x = x
		s.street.step(s.stage, 0)
		assert_eq(s.stage.vehicles.cars.size(), _rows_in_window(s), "at %d m" % x)
	var ids: Array[StringName] = []
	var plain_ids: Array[StringName] = []
	for seg: GauntletSegment in s.street.window:
		ids.append(seg.id)
	for seg: GauntletSegment in plain.street.window:
		plain_ids.append(seg.id)
	assert_eq(ids, plain_ids, "the same street with and without cars")


func test_squad_releases_real_wreck_but_keeps_other_parked_cars() -> void:
	LaunchArgs.parse(["--n40=on", "--squad-n41=on"])
	var s: GauntletSession = _open()
	LaunchArgs.parse()
	var arena: CombatArena = s.stage.arena
	var boxes: SquadCarBoxes = SquadCarBoxes.new()
	boxes.read(arena, true)
	var before: int = s.stage.vehicles.cars.size()
	assert_gt(before, 1)
	assert_eq(boxes.boxes.size(), before)
	var car: VehicleBody = s.stage.vehicles.cars[0]
	var box: Rect2 = SquadCarBoxes.of(car.pos, car.head)
	assert_true(boxes.boxes.has(box))
	car.state = VehicleBody.State.WRECK
	boxes.read(arena, true)
	assert_false(boxes.boxes.has(box))
	assert_true(arena.walls.boxes.has(box))
	assert_eq(boxes.boxes.size(), before - 1)


func test_a_parked_car_is_a_cover_prop() -> void:
	GauntletCars.mode = &"on"
	var s: GauntletSession = _open()
	assert_gt(s.stage.vehicles.cars.size(), 0)
	for b: VehicleBody in s.stage.vehicles.cars:
		var inside: bool = false
		for i: int in s.stage.walls.boxes.size():
			if s.stage.walls.kinds[i] == "cover_low" and s.stage.walls.boxes[i].has_point(b.pos):
				inside = true
		assert_true(inside, "car %d stands in a cover_low box" % b.id)


func test_dent_car_boxes_are_solid_without_being_printed_as_furniture() -> void:
	GauntletCars.mode = &"on"
	LaunchArgs.parse(PackedStringArray(["--dent-n41=on", "--n40=on"]))
	var s: GauntletSession = _open()
	LaunchArgs.parse()
	var marked: int = 0
	for seg: GauntletSegment in s.street.window:
		for prop: ArenaStation.Prop in seg.station.props:
			if prop is GauntletCars.CarFootprint:
				marked += 1
				assert_eq(prop.kind, "cover_low")
				assert_eq(prop.size, GauntletCars.FOOT)
	assert_gt(marked, 0)
	assert_eq(marked, s.cars.parked.size())
