extends GutTest
## n40 souls: the lane's flag, its table, and Dent's drop throwing a curb car to the lane's end
## (DentCarFling) when no car lies on the lane.

var stage: CollectCallStage
var arena: CombatArena
var squad: ArenaSquad
var pilot: StagePilot
var ghost: GhostDeploy
var ctx: WorldContext
var svc: VehicleService


func before_each() -> void:
	_build(1)


func after_each() -> void:
	SoulsN39.forced = -1
	SoulsN40.forced = -1
	LaunchArgs.parse()


func _build(flag: int) -> void:
	SoulsN39.forced = 1
	SoulsN40.forced = flag
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	stage = CollectCallStage.new(StageLayout.shipped(false))
	ctx = World.build_context(bus, data, 24)
	stage.setup(ctx)
	arena = stage.arena
	arena.rivet.pos = Vector2.ZERO
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad
	pilot = StagePilot.new(PlayerActions.shipped(false))
	stage.pilot = pilot
	ghost = pilot.ghosts.deploy
	svc = autofree(VehicleService.new())
	svc.setup(ctx)
	stage.vehicles = svc


func _spawn(at: Vector2, hp: float = 50.0) -> Fighter:
	var foe: Fighter = squad.spawn_member(arena, at, &"contractor")
	foe.pos = at
	foe.max_hp = hp
	foe.hp = hp
	return foe


## Press Dent along +x at 8 m; `ticks` later ticks (-1 = to the ram tick).
func _press(ticks: int = -1) -> void:
	pilot.ghosts.forms.selected = &"dent"
	var row: GhostAttacks.DeployRow = ghost.strike.attacks.deploy[&"dent"]
	var key: int = 1 << pilot.actions.bit(&"ghost_deploy")
	var aim: int = PlayerCommand.pack_aim(Vector2.RIGHT, pilot.actions, 8.0)
	stage.tick += 1
	pilot.drive(stage, TickInput.new(aim | key))
	for i: int in row.charge_ticks if ticks < 0 else ticks:
		stage.tick += 1
		pilot.drive(stage, TickInput.new(aim))


## A sedan at the curb 6 m off Rivet's side and two men at the end of his lane.
func _curb_car_and_a_knot() -> VehicleBody:
	@warning_ignore("return_value_discarded")
	_spawn(Vector2(8.0, 0.8))
	@warning_ignore("return_value_discarded")
	_spawn(Vector2(8.6, -1.0))
	return svc.spawn_parked(&"sedan", Vector2(2.0, 5.8), Vector2.RIGHT)


func test_off_by_default_on_under_the_umbrella_and_an_explicit_off_wins() -> void:
	SoulsN40.forced = -1
	LaunchArgs.parse([])
	assert_false(SoulsN40.on())
	LaunchArgs.parse(["--souls-n40=on"])
	assert_true(SoulsN40.on())
	LaunchArgs.parse(["--n40=on"])
	assert_true(SoulsN40.on(), "the owner's play line")
	LaunchArgs.parse(["--n40=on", "--souls-n40=off"])
	assert_false(SoulsN40.on())


func test_the_shipped_table_reads_clean() -> void:
	var t: SoulsN40 = SoulsN40.from_table(DataTable.open(SoulsN40.PATH, SoulsN40.SCHEMA))
	assert_true(t.ok())
	assert_gt(t.fling_seek_m, 0.0)


func test_the_curb_car_flies_to_the_lanes_end_and_blows_in_the_knot() -> void:
	var car: VehicleBody = _curb_car_and_a_knot()
	_press(5)
	assert_eq(ghost.dump.fling.car, car, "the press took the curb car")
	assert_true(car.soul_hijacked, "it is Dent's while it flies")
	assert_gt(car.pos.distance_to(Vector2(2.0, 5.8)), 0.0, "it has left the curb")
	assert_lt(car.pos.distance_to(ghost.spot), Vector2(2.0, 5.8).distance_to(ghost.spot))
	_press_rest()
	assert_eq(car.state, VehicleBody.State.WRECK, "it went up")
	assert_almost_eq(car.pos.distance_to(ghost.spot), 0.0, 0.001, "at the lane's end")
	assert_eq(ghost.dump.car_bomb.blasts, 1)
	assert_eq(ghost.dump.car_bomb.last_at, ghost.spot, "the fireball is drawn where it landed")
	for foe: Fighter in arena.hostiles:
		assert_lt(foe.hp, 50.0, "the blast took the knot")
	assert_eq(arena.rivet.hp, arena.rivet.max_hp, "never Rivet")


func _press_rest() -> void:
	var row: GhostAttacks.DeployRow = ghost.strike.attacks.deploy[&"dent"]
	var aim: int = PlayerCommand.pack_aim(Vector2.RIGHT, pilot.actions, 8.0)
	while stage.tick < ghost.start_tick + row.charge_ticks:
		stage.tick += 1
		pilot.drive(stage, TickInput.new(aim))


func test_it_leaves_slowly_and_lands_fast() -> void:
	assert_eq(DentCarFling.progress(0, 0, 15), 0.0)
	assert_eq(DentCarFling.progress(15, 0, 15), 1.0)
	var early: float = pow(DentCarFling.progress(3, 0, 15), 2.0)
	var late: float = pow(DentCarFling.progress(15, 0, 15), 2.0)
	late -= pow(DentCarFling.progress(12, 0, 15), 2.0)
	assert_lt(early, late, "the last three ticks cover more ground than the first three")


func test_a_car_on_the_lane_still_blows_where_it_stands() -> void:
	var curb: VehicleBody = _curb_car_and_a_knot()
	var on_lane: VehicleBody = svc.spawn_parked(&"sedan", Vector2(5.0, 2.0), Vector2.RIGHT)
	_press()
	assert_eq(on_lane.state, VehicleBody.State.WRECK)
	assert_eq(on_lane.pos, Vector2(5.0, 2.0), "the n39 rule: in place")
	assert_ne(curb.state, VehicleBody.State.WRECK, "the curb car stays")
	assert_eq(curb.pos, Vector2(2.0, 5.8))


func test_a_car_out_of_reach_a_wreck_or_a_seized_car_is_left_alone() -> void:
	var far: VehicleBody = svc.spawn_parked(&"sedan", Vector2(-4.0, 12.0), Vector2.RIGHT)
	var wreck: VehicleBody = svc.spawn_parked(&"sedan", Vector2(1.0, 5.0), Vector2.RIGHT)
	wreck.state = VehicleBody.State.WRECK
	var seized: VehicleBody = svc.spawn_parked(&"sedan", Vector2(0.0, -5.0), Vector2.RIGHT)
	seized.soul_hijacked = true
	assert_null(DentCarFling.seek(svc.cars, Vector2.ZERO, Vector2(8.0, 0.0), 10.0, _sight()))
	var near: VehicleBody = svc.spawn_parked(&"sedan", Vector2(3.0, -6.0), Vector2.RIGHT)
	assert_eq(DentCarFling.seek(svc.cars, Vector2.ZERO, Vector2(8.0, 0.0), 10.0, _sight()), near)
	assert_ne(far, near)


func _sight() -> Callable:
	return func(a: Vector2, b: Vector2) -> bool: return DentCarFling.clear(arena.walls, null, a, b)


func test_no_throw_through_a_high_wall() -> void:
	var car: VehicleBody = svc.spawn_parked(&"sedan", Vector2(2.0, 5.8), Vector2.RIGHT)
	arena.walls = ArenaWalls.new()
	arena.walls.boxes.append(Rect2(4.0, 6.5, 1.0, 4.0))
	arena.walls.kinds.append("wall_high")
	assert_null(DentCarFling.seek(svc.cars, Vector2.ZERO, Vector2(8.0, 8.0), 10.0, _sight()))
	assert_eq(DentCarFling.seek(svc.cars, Vector2.ZERO, Vector2(8.0, 0.0), 10.0, _sight()), car)


func test_with_the_flag_off_the_curb_car_stays_parked() -> void:
	_build(0)
	var car: VehicleBody = _curb_car_and_a_knot()
	_press()
	assert_eq(car.pos, Vector2(2.0, 5.8))
	assert_ne(car.state, VehicleBody.State.WRECK)
	assert_false(car.soul_hijacked)
	assert_eq(ghost.dump.car_bomb.blasts, 0)


func test_rivet_dying_mid_throw_leaves_the_car_where_it_is_and_nobodys() -> void:
	var car: VehicleBody = _curb_car_and_a_knot()
	_press(5)
	arena.rivet.hp = 0.0
	_press_rest()
	assert_null(ghost.dump.fling.car)
	assert_false(car.soul_hijacked)
	assert_ne(car.state, VehicleBody.State.WRECK)


func test_the_speed_lines_grow_as_the_car_gathers_speed() -> void:
	assert_eq(DentFlingView.line_m(0.0), 0.0, "nothing on the press tick")
	assert_lt(DentFlingView.line_m(0.2), DentFlingView.line_m(0.4))
	assert_eq(DentFlingView.line_m(1.0), DentFlingView.LINE_M, "the longest on landing")


func test_the_ready_cue_shows_only_while_dent_is_selected_and_ready() -> void:
	pilot.ghosts.forms.selected = &"tonnage"
	assert_false(DentReadyCarView.ready_for(pilot.ghosts), "another soul selected")
	pilot.ghosts.forms.selected = &"dent"
	assert_true(DentReadyCarView.ready_for(pilot.ghosts))
	ghost.cooldowns[&"dent"] = 30
	assert_false(DentReadyCarView.ready_for(pilot.ghosts), "on cooldown")
	ghost.cooldowns.clear()
	_build(0)
	pilot.ghosts.forms.selected = &"dent"
	assert_false(DentReadyCarView.ready_for(pilot.ghosts), "nothing with the flag off")
