extends GutTest
## Opening the kerb does not open the next block while the wave is live.

var _actions: Array[StringName] = []
var _session: GauntletSession
var _cli: PackedStringArray
var _car_mode: StringName


func before_each() -> void:
	_actions = InputMap.get_actions()
	_cli = TestStateGuard.launch_args()
	_car_mode = GauntletCars.mode
	GauntletCars.mode = &"on"


func after_each() -> void:
	if _session != null:
		_session.close()
		_session = null
	GauntletCars.mode = _car_mode
	LaunchArgs.parse(_cli)
	for id: StringName in InputMap.get_actions():
		if id not in _actions:
			InputMap.erase_action(id)


func _street(mode: String, previous: String = "on", mind: String = "off") -> GauntletWaves:
	LaunchArgs.parse(
		["--n41=on", "--squad-n41=" + mode, "--squad-n40=" + previous, "--mind-n42=" + mind]
	)
	var run: GauntletRun = GauntletRun.new()
	run.seed = 3
	var bot: GauntletPilot = GauntletPilot.new()
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	_session = GauntletSession.open_street(bus, data, run, bot)
	bot.bind(run, _session)
	return GauntletWaves.attach(_session, run, bot, 3)


func _remove_car(seized: bool = false) -> void:
	var stage: ArenaStage = _session.stage
	var block: GauntletSegment = _session.street.current()
	for car: VehicleBody in stage.vehicles.cars:
		if car.pos.x >= block.start_x and car.pos.x < block.end_x():
			var map: GuardRouteMap = stage.arena.guard_map
			if seized:
				DentCurbGap.seized(stage, car.pos)
			else:
				assert_true(DentCurbGap.on_stage(stage, car.pos))
			assert_ne(stage.arena.guard_map, map)
			return
	fail_test("The loading bay needs a car")


func _parked_guard(x: float) -> Fighter:
	var arena: CombatArena = _session.stage.arena
	var at: Vector2 = Vector2(x, 0.0)
	var guard: Fighter = arena.squad_ai.spawn_member(arena, at, &"patrol_cop")
	guard.pos = at
	return guard


func test_a_car_gap_does_not_open_the_next_block_to_a_live_squad() -> void:
	var waves: GauntletWaves = _street("on")
	var street: GauntletStreet = _session.street
	var stage: ArenaStage = _session.stage
	var arena: CombatArena = stage.arena
	var index: int = street.index
	street.hold_block(arena)
	var edge: float = street.forward_limit
	_remove_car()
	var guard: Fighter = _parked_guard(edge + 0.05)
	var goals: Rect2 = arena.squad_ai.pit.bounds
	street.step(stage, 1)
	assert_almost_eq(guard.pos.x, edge, 0.0001)
	assert_eq(arena.squad_ai.pit.bounds, goals, "do not steer the brain")
	guard.pos.x = edge - 0.05
	var before: Vector2 = guard.pos
	street.step(stage, 2)
	assert_eq(guard.pos, before, "ordinary in-bounds motion is unchanged")
	waves.step(stage, 3)
	assert_false(is_finite(street.forward_limit))
	guard.pos.x = edge + 0.5
	arena.rivet.pos.x = street.current().end_x() + 0.25
	street.step(stage, 4)
	assert_eq(street.index, index + 1)
	assert_gt(guard.pos.x, edge)
	assert_gt(arena.squad_ai.pit.bounds.end.x, edge)
	street.hold_block(arena)
	_remove_car(true)
	guard = _parked_guard(street.forward_limit + 0.05)
	street.step(stage, 5)
	assert_almost_eq(guard.pos.x, street.forward_limit, 0.0001)


func test_squad_off_keeps_the_original_window_bounds_after_a_throw() -> void:
	_expect_original_hold(_street("off", "on"))


func test_parent_squad_off_wins_even_with_car_orders_enabled() -> void:
	_expect_original_hold(_street("on", "off"))


func _expect_original_hold(waves: GauntletWaves) -> void:
	assert_not_null(waves)
	var stage: ArenaStage = _session.stage
	var street: GauntletStreet = _session.street
	street.hold_block(stage.arena)
	_remove_car()
	var guard: Fighter = _parked_guard(street.forward_limit + 0.05)
	var before: Vector2 = guard.pos
	street.step(stage, 1)
	assert_eq(guard.pos, before)


func test_a_gap_keeps_station_foes_and_open_streets_free() -> void:
	var waves: GauntletWaves = _street("on")
	assert_not_null(waves)
	var stage: ArenaStage = _session.stage
	var street: GauntletStreet = _session.street
	var edge: float = street.current().end_x()
	_remove_car()
	var guard: Fighter = _parked_guard(edge + 1.0)
	street.step(stage, 1)
	assert_gt(guard.pos.x, edge)
	street.hold_block(stage.arena)
	street.rebuild(stage)
	var other: Fighter = stage.arena.spawn_guard(Vector2(edge + 1.0, 0.0))
	other.pos.x = edge + 1.0
	var down: Fighter = _parked_guard(edge + 2.0)
	down.hp = 0.0
	var spot: Vector2 = street.rest.body_position(down)
	assert_gt(spot.x, street.forward_limit)
	street.step(stage, 2)
	assert_gt(other.pos.x, edge)
	assert_eq(down.pos, spot, "bodies still land at the nearest free spot")


func test_reconsidering_squad_keeps_its_live_goals_inside_the_seam_after_a_car_is_taken() -> void:
	var waves: GauntletWaves = _street("off", "on", "on")
	assert_not_null(waves)
	var stage: ArenaStage = _session.stage
	var street: GauntletStreet = _session.street
	var arena: GauntletCombat = stage.arena as GauntletCombat
	street.hold_block(arena)
	arena.note_roster(&"gauntlet", [&"patrol_cop"])
	arena.wave_live = true
	var edge: float = street.forward_limit
	var guard: Fighter = _parked_guard(edge - 0.1)
	@warning_ignore("return_value_discarded")
	arena.squad_ai.assign(arena)
	var mind: SquadMind = arena.squad_ai.minds[guard.id]
	mind.decision.turn.bend = Vector2(edge - 2.0, 0)
	_remove_car(true)
	assert_false(mind.decision.turn.bend.is_finite())
	assert_eq(mind.decision.why, SquadDecision.Why.NEW_MAP)
	assert_almost_eq(arena.squad_ai.pit.bounds.end.x, edge, 0.0001)
	@warning_ignore("return_value_discarded")
	mind.walk_to(Vector2(edge + 10, 0), arena.guard_map)
	assert_almost_eq(mind.agent.goal.x, edge, 0.0001)
	guard.pos.x = edge + 0.2
	street.step(stage, 1)
	assert_almost_eq(guard.pos.x, edge, 0.0001)


func test_reconsidering_squad_still_checks_for_a_wreck_with_scatter_disabled() -> void:
	var waves: GauntletWaves = _street("off", "on", "on")
	assert_not_null(waves)
	var stage: ArenaStage = _session.stage
	var arena: GauntletCombat = stage.arena as GauntletCombat
	_session.street.hold_block(arena)
	arena.note_roster(&"gauntlet", [&"patrol_cop"])
	arena.wave_live = true
	var pit: EnemyPit = arena.squad_ai.pit
	var cars: SquadCars = pit.tactics.n40.cars
	assert_null(cars.scatter)
	var body: VehicleBody = stage.vehicles.cars[0]
	var box: Rect2 = SquadCarBoxes.of(body.pos, body.head)
	cars.note(arena, pit)
	assert_true(cars.boxes.has(box))
	body.state = VehicleBody.State.WRECK
	cars.note(arena, pit)
	assert_false(cars.boxes.has(box))
