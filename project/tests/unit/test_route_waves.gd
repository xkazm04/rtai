extends GutTest
## n43 run: the road is asked for after the cards, the seam stays shut until it is chosen, and a
## goal ends its wave: nobody else comes and the living run off the street.


class Chooser:
	extends GauntletPilot
	var want: int = 0
	var asked: Array[int] = []

	func route(ways: Array[RouteBlock]) -> int:
		asked.append(ways.size())
		return mini(want, ways.size() - 1)


var run: GauntletRun
var session: GauntletSession
var waves: RouteWaves
var picker: Chooser
var _guard: TestStateGuard


func before_all() -> void:
	_guard = TestStateGuard.snapshot(get_tree())


func after_all() -> void:
	_guard.restore(get_tree())


func before_each() -> void:
	RouteTable.mode = &"on"
	_open(0)


func after_each() -> void:
	RouteTable.mode = &""
	session.close()


func _open(limit: int) -> void:
	run = GauntletRun.new()
	run.seed = 7
	picker = Chooser.new()
	picker.configure(&"average", &"greedy", run.seed)
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	session = GauntletSession.open_street(bus, data, run, picker)
	waves = GauntletWaves.attach(session, run, picker, limit) as RouteWaves


func _enter() -> void:
	session.stage.arena.rivet.pos = Vector2(session.street.current().end_x() + 0.1, 0)
	session.step()


func _fell_all() -> void:
	var arena: CombatArena = session.stage.arena
	arena.rivet.hp_floor = 1.0
	for i: int in 1700:  # a held block has to be stood out
		for foe: Fighter in arena.hostiles.duplicate():
			if foe.alive():
				arena.damage(foe, foe.max_hp * 10, arena.rivet.id, &"claw")
		session.step()
		if waves.live_wave_count() == 0:
			return


## Puts a block of `goal` ahead of Rivet and walks him in.
func _walk_into(goal: StringName, wave: int = 1) -> RouteLiveWave:
	run.wave = wave - 1
	var block: RouteBlock = RouteBlock.new()
	block.wave = wave
	block.lane = 1
	block.crowd = waves.map.table.crowd(&"beat")
	block.goal = waves.map.table.goal(goal)
	block.reward = waves.map.table.rewards[&"scrap_large"]
	waves.here = block
	session.stage.arena.rivet.hp_floor = 1.0
	_enter()
	return waves.newest()


func test_a_cleared_wave_asks_for_the_road_and_lays_the_chosen_block() -> void:
	waves.manual_picks = true
	_enter()
	assert_eq(run.wave, 1)
	_fell_all()
	assert_true(waves.choosing())
	assert_true(waves.ways.is_empty())
	assert_true(waves.choose(0))
	assert_eq(waves.ways.size(), 3)
	assert_true(is_finite(session.street.forward_limit))
	var pick: RouteBlock = waves.ways[2]
	assert_false(waves.choose_route(3))
	assert_true(waves.choose_route(2))
	assert_false(waves.choosing())
	assert_eq(session.street.window[-1].id, pick.place)
	assert_eq(session.street.forward_limit, INF)
	assert_eq(run.route.size(), 1)
	_enter()
	assert_eq(run.wave, 2)
	assert_eq(waves.newest().goal.block, pick)


func test_a_bot_walks_the_map_and_never_leaves_its_lanes() -> void:
	_enter()
	for wave: int in 6:
		_fell_all()
		if run.wave == 6:
			break
		_enter()
	assert_eq(picker.asked, [3, 2, 2, 3, 2])
	var lanes: Array[int] = []
	for row: Dictionary in run.route:
		lanes.append(row["lane"])
	assert_eq(lanes, [0, 0, 0, 0, 0, 0])
	assert_true(run.to_result().has("route"))


func test_cutting_the_call_stops_the_groups_and_the_rest_run_off() -> void:
	var wave: RouteLiveWave = _walk_into(&"caller")
	assert_true(wave.goal.marked.is_empty(), "he is not on the block yet")
	assert_gt(wave.remaining(), 0)
	var gap: int = wave.goal.rule().gap_ticks
	for tick: int in gap + 2:
		session.step()
	assert_eq(wave.goal.marked.size(), 1, "he came in with the second group")
	var arena: CombatArena = session.stage.arena
	var caller: Fighter = wave.goal.marked[0]
	assert_gt(caller.pos.distance_to(arena.rivet.pos), 15.0, "from out of the picture")
	assert_eq(RouteOrders.of(arena).calls, 1, "heard once")
	arena.damage(caller, caller.max_hp * 10, arena.rivet.id, &"claw")
	session.step()
	assert_eq(wave.goal.state, RouteGoal.State.MET)
	assert_eq(wave.remaining(), 0)
	for tick: int in RouteOrders.GIVE_UP_TICKS + 2:
		session.step()
		if waves.live_wave_count() == 0:
			break
	assert_eq(waves.live_wave_count(), 0)
	assert_lt(session.tick() - wave.goal.met_tick, 6 * SimClock.TICK_RATE, "a rout is short")
	assert_gt(wave.goal.ran_off, 0)
	assert_eq(run.route.size(), 1, "the next block is chosen")


func test_a_held_block_never_runs_dry() -> void:
	var wave: RouteLiveWave = _walk_into(&"hold")
	var size: int = wave.kinds().size()
	var arena: CombatArena = session.stage.arena
	for tick: int in wave.goal.rule().seconds * SimClock.TICK_RATE - 5:
		for foe: Fighter in arena.hostiles.duplicate():
			if foe.alive():
				arena.damage(foe, foe.max_hp * 10, arena.rivet.id, &"claw")
		session.step()
	assert_eq(wave.goal.state, RouteGoal.State.OPEN)
	assert_gt(wave.members.size(), size)
	assert_gt(wave.remaining(), 0)


func test_a_held_block_ends_on_its_clock() -> void:
	var wave: RouteLiveWave = _walk_into(&"hold")
	var arena: CombatArena = session.stage.arena
	for tick: int in wave.goal.rule().seconds * SimClock.TICK_RATE - 5:
		for foe: Fighter in arena.hostiles:
			foe.hp = foe.max_hp
		session.step()
	assert_eq(wave.goal.state, RouteGoal.State.OPEN)
	for tick: int in 10:
		session.step()
	assert_eq(wave.goal.state, RouteGoal.State.MET)


func test_a_late_clock_ends_the_wave_unpaid() -> void:
	var wave: RouteLiveWave = _walk_into(&"quick")
	run.purse.earned = 0
	for tick: int in wave.goal.rule().seconds * SimClock.TICK_RATE + 2:
		session.step()
	assert_eq(wave.goal.state, RouteGoal.State.LATE)
	assert_false(wave.goal.won())
	_fell_all()
	assert_eq(run.purse.earned, 0)


func test_with_the_flag_off_the_gauntlet_has_no_road() -> void:
	RouteTable.mode = &"off"
	assert_false(RouteWaves.shipped() is RouteWaves)
