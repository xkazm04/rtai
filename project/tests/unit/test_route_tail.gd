extends GutTest
## n45 --road-ahead-n45: a road is chosen, and what the picture shows of the street stays. The
## chosen block starts past it, its wave on its own first metre.

const PROBE: GDScript = preload("res://dev/road_ahead/road_ahead_probe.gd")

var run: GauntletRun
var session: GauntletSession
var waves: RouteWaves
var _guard: TestStateGuard


func before_all() -> void:
	_guard = TestStateGuard.snapshot(get_tree())


func after_all() -> void:
	LaunchArgs.parse()
	_guard.restore(get_tree())


func before_each() -> void:
	RouteTable.mode = &"on"
	_open("on")


func after_each() -> void:
	RouteTable.mode = &""
	session.close()


func _open(value: String) -> void:
	LaunchArgs.parse(["--walk-in-n45=on", "--road-ahead-n45=" + value])
	run = GauntletRun.new()
	run.seed = 7
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	session = GauntletSession.open_street(bus, data, run, GauntletPilot.new())
	waves = GauntletWaves.attach(session, run, GauntletPilot.new(), 0) as RouteWaves


## Rivet stands `back` metres before the seam and takes a road to `place`; what changed in view.
func _choose(place: StringName, back: float) -> Array[String]:
	var street: GauntletStreet = session.street
	var x: float = street.current().end_x() - back
	session.stage.arena.rivet.pos = Vector2(x, 0.0)
	var block: RouteBlock = RouteBlock.new()
	block.wave = run.wave + 1
	block.lane = 1
	block.place = place
	block.crowd = waves.map.table.crowd(&"beat")
	block.goal = waves.map.table.goal(RouteGoal.CLEAR)
	var probe: Node = PROBE.new()
	@warning_ignore("return_value_discarded")
	autofree(probe)
	probe.set(&"_half", 22.2)
	var before: Dictionary = probe.call(&"shown", street.window, x)
	waves._go(block, [block])
	var after: Dictionary = probe.call(&"shown", street.window, x)
	var changed: Array[String] = []
	for key: String in before.keys() + after.keys():
		if before.has(key) != after.has(key):
			changed.append(key)
	return changed


func _next_block() -> void:
	@warning_ignore("return_value_discarded")
	session.street.advance_to(session.street.current().end_x())
	session.street._install(session.stage)
	session.street.window_changed.emit()


func test_nothing_in_the_picture_changes_wherever_he_stands() -> void:
	var cuts: int = 0
	for place: StringName in RouteStreet.places(session.street):
		for back: float in [0.5, 6.0, 11.0, 17.0, 22.0, 26.0]:
			_next_block()
			if session.street.window[-1].id == place:
				continue
			assert_eq(_choose(place, back), [] as Array[String], "%s, %.1f m" % [place, back])
			cuts += int(session.street.current().rest_m > 0.0)
			assert_eq(session.street.window[-1].id, place)
	assert_gt(cuts, 20)


func test_off_the_block_is_swapped_as_before() -> void:
	session.close()
	_open("off")
	_next_block()
	var seam: float = session.street.current().end_x()
	var place: StringName = &"crosswalk"
	if session.street.window[-1].id == place:
		place = &"underpass"
	assert_ne(_choose(place, 6.0), [] as Array[String])
	assert_eq(session.street.window.size(), 3)
	assert_eq(session.street.window[-1].start_x, seam)
	assert_eq(session.street.current().end_x(), seam)


func test_he_walks_through_the_rest_and_the_next_block_is_the_chosen_one() -> void:
	var street: GauntletStreet = session.street
	for n: int in 6:
		_next_block()
		var here: GauntletSegment = street.current()
		var place: StringName = &"crosswalk"
		if street.window[-1].id == place:
			place = &"underpass"
		@warning_ignore("return_value_discarded")
		_choose(place, 4.0)
		var ahead: GauntletSegment = street.window[-1]
		assert_eq(ahead.start_x, here.end_x())
		assert_same(street.current(), here)
		assert_false(street.advance_to(ahead.start_x - 0.1), "the rest starts no wave")
		assert_true(street.advance_to(ahead.start_x))
		assert_same(street.current(), ahead)
		assert_lt(street.window[0].start_x, ahead.start_x - 28.0, "the street behind him stays")
		assert_lte(street.window.size(), 4)


func test_the_street_stays_walled_and_open_through_the_rest() -> void:
	_next_block()
	@warning_ignore("return_value_discarded")
	_choose(
		&"loading_bay" if session.street.window[-1].id != &"loading_bay" else &"alley_neck", 5.0
	)
	var street: GauntletStreet = session.street
	var x: float = street.window[0].start_x + 1.0
	while x < street.window[-1].end_x() - 1.0:
		assert_true(
			session.stage.walls.blocks(Vector2(x, 6.5), Vector2(x, 6.5)), "wall at %.1f" % x
		)
		x += 1.0
	var map: GuardRouteMap = session.stage.arena.guard_map
	var from: Vector2 = Vector2(street.current().end_x() - street.current().rest_m - 5.0, 0.0)
	assert_false(map.route(from, Vector2(street.window[-1].start_x + 2.0, 0.0)).is_empty())


func test_a_runner_is_let_go_where_the_picture_ends_and_never_runs_into_a_car() -> void:
	var arena: CombatArena = session.stage.arena
	arena.rivet.pos = Vector2(40.0, 0.0)
	var orders: RouteOrders = RouteOrders.of(arena)
	waves.step(session.stage, 0)
	assert_eq(orders.out_m, waves.walk_in.reach().x)
	var foe: Fighter = arena.squad_ai.spawn_member(arena, Vector2(62.0, 1.0))
	orders.break_off(foe, arena.tick, 40.0, arena.squad_ai.pit.bounds)
	foe.pos = Vector2(40.0 + 22.6, 1.0)
	assert_eq(orders.gone(arena).size(), 0, "his arm is still in the picture")
	foe.pos.x = 40.0 + 23.5
	assert_eq(orders.gone(arena), [foe] as Array[Fighter])
	orders.exits[foe.id] = _car()
	orders.open_exit(foe, arena.guard_map)
	assert_eq(orders.exits[foe.id].y, 0.0)


## The middle of a solid thing on the road.
func _car() -> Vector2:
	for box: Rect2 in session.stage.walls.boxes:
		if absf(box.get_center().y) < 5.2 and box.size.x < 8.0 and box.size.x > 3.0:
			return box.get_center()
	return Vector2.INF


func test_the_people_and_fronts_in_the_picture_stay_too() -> void:
	var life: StreetLife = StreetLife.new()
	add_child_autofree(life)
	life.add_child(life.cast)
	life.set_process(false)
	life.blocks = StreetBlocks.new(life, session.street)
	for place: StringName in RouteStreet.places(session.street):
		for back: float in [4.0, 12.0, 20.0]:
			_next_block()
			for tick: int in range(0, 90):
				life.env.tick += 1
				life.step()
			if session.street.window[-1].id == place:
				continue
			var edge: float = (session.street.current().end_x() - back + 22.2) * StreetLife.PX
			var before: Array[String] = _life_west_of(life, edge)
			assert_eq(_choose(place, back), [] as Array[String])
			assert_eq(_life_west_of(life, edge), before, "%s, %.0f m" % [place, back])
	assert_gt(_life_west_of(life, INF).size(), 0)


## Everybody and every opening of the fronts as drawn west of `edge` (world px), sorted.
func _life_west_of(life: StreetLife, edge: float) -> Array[String]:
	var out: Array[String] = []
	for spot: StreetPlace in life.places:
		for person: StreetPerson in spot.people:
			if person.pos.x < edge:
				out.append("%s %s %.2f" % [person.who, person.pos, person.seen])
		for r: Rect2 in spot.shutters + spot.doors + spot.awnings:
			if r.position.x < edge:
				out.append("opening %s to %.2f" % [r.position, minf(r.end.x, edge)])
		for p: StreetPlace.Prop in spot.props:
			if p.foot.x < edge:
				out.append("%s %s" % [p.art, p.foot])
	out.sort()
	return out
