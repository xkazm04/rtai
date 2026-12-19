extends GutTest
## n39 ghosts: Kerf's drop cut carries on through the file behind the first victim (KerfChain),
## only with the lane's flag on.

var stage: CollectCallStage
var arena: CombatArena
var squad: ArenaSquad
var pilot: StagePilot
var ghost: GhostDeploy
var row: GhostAttacks.DeployRow
var key: int
var tuning: SoulsN39


func before_each() -> void:
	SoulsN39.forced = 1
	_build()


func after_each() -> void:
	SoulsN39.forced = -1


func _build() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	stage = CollectCallStage.new(StageLayout.shipped(false))
	stage.setup(World.build_context(bus, data, 24))
	arena = stage.arena
	arena.rivet.pos = Vector2.ZERO
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad
	pilot = StagePilot.new(PlayerActions.shipped(false))
	stage.pilot = pilot
	ghost = pilot.ghosts.deploy
	ghost.dump.stage_now = stage
	row = ghost.strike.attacks.deploy[&"kerf"]
	pilot.ghosts.forms.selected = &"kerf"
	key = 1 << pilot.actions.bit(&"ghost_deploy")
	tuning = SoulsN39.shipped()


func _spawn(at: Vector2, hp: float = 1.0) -> Fighter:
	var foe: Fighter = squad.spawn_member(arena, at, &"contractor")
	foe.pos = at
	foe.facing = Vector2.UP
	foe.max_hp = hp
	foe.hp = hp
	return foe


func _drive(bits: int = 0) -> void:
	stage.tick += 1
	var aim: int = PlayerCommand.pack_aim(Vector2.RIGHT, pilot.actions, 5.0)
	pilot.drive(stage, TickInput.new(aim | bits))


## Press and run to the first cut's tick (inclusive).
func _cut_first() -> void:
	_drive(key)
	for _i: int in row.charge_ticks:
		_drive()


func _run(ticks: int) -> void:
	for _i: int in ticks:
		_drive()


func test_the_table_loads_and_the_flag_is_off_by_default() -> void:
	assert_true(tuning.ok(), "ghost_n39.json reads clean")
	assert_gt(tuning.chain_cuts, 0)
	SoulsN39.forced = -1
	assert_false(SoulsN39.on(), "no flag: the base game")


func test_flag_off_cuts_only_the_locked_target() -> void:
	SoulsN39.forced = 0
	_build()
	var first: Fighter = _spawn(Vector2(5, 0))
	var second: Fighter = _spawn(Vector2(7, 0))
	_cut_first()
	_run(30)
	assert_false(first.alive(), "the locked target falls as before")
	assert_true(second.alive(), "flag off: nobody behind it is touched")
	assert_false(ghost.dump.kerf.chain.pending())


func test_a_file_of_three_falls_one_gap_apart() -> void:
	var first: Fighter = _spawn(Vector2(5, 0))
	var second: Fighter = _spawn(Vector2(7, 0.4))
	var third: Fighter = _spawn(Vector2(9, -0.3))
	_cut_first()
	assert_false(first.alive(), "the first cut lands on the charge's last tick")
	assert_true(second.alive() and third.alive(), "the chain has not reached them yet")
	_run(tuning.chain_gap_ticks - 1)
	assert_true(second.alive(), "one tick short of the gap")
	_run(1)
	assert_false(second.alive(), "the second falls one gap after the first")
	assert_true(third.alive())
	_run(tuning.chain_gap_ticks)
	assert_false(third.alive(), "the third one gap later")
	assert_eq(ghost.dump.kerf.chain.path.size(), 4, "wind-up spot and three victims")
	assert_eq(ghost.phase, GhostDeploy.Phase.ACTIVE, "Kerf holds his last cut")


func test_kerf_stands_past_each_chained_victim_on_the_line() -> void:
	var first: Fighter = _spawn(Vector2(5, 0))
	var second: Fighter = _spawn(Vector2(7, 0))
	_cut_first()
	_run(tuning.chain_gap_ticks)
	assert_false(first.alive() or second.alive())
	assert_gt(ghost.spot.x, second.pos.x, "he blinked through the second body")
	assert_true(ghost.dump.kerf.chain.cut_at(stage.tick), "a release, not a cast")


func test_a_body_off_the_line_or_past_the_reach_is_left() -> void:
	var first: Fighter = _spawn(Vector2(5, 0))
	var beside: Fighter = _spawn(Vector2(7, tuning.chain_half_m + 1.2))
	var far: Fighter = _spawn(Vector2(5 + tuning.chain_reach_m + 1.0, 0))
	var behind: Fighter = _spawn(Vector2(3, 0))
	_cut_first()
	_run(40)
	assert_false(first.alive())
	assert_true(beside.alive(), "off the line")
	assert_true(far.alive(), "past the reach")
	assert_true(behind.alive(), "on the near side of the first victim")
	assert_false(ghost.dump.kerf.chain.pending())


func test_the_chain_takes_at_most_the_rows_cuts() -> void:
	var foes: Array[Fighter] = []
	for i: int in tuning.chain_cuts + 3:
		foes.append(_spawn(Vector2(5.0 + i, 0)))
	_cut_first()
	_run(60)
	var dead: int = 0
	for foe: Fighter in foes:
		dead += int(not foe.alive())
	assert_eq(dead, 1 + tuning.chain_cuts)
	assert_true(foes[tuning.chain_cuts + 1].alive(), "nearest first: the far ones stand")


func test_a_queued_body_that_fell_is_skipped_for_the_next() -> void:
	var first: Fighter = _spawn(Vector2(5, 0))
	var second: Fighter = _spawn(Vector2(6.5, 0))
	var third: Fighter = _spawn(Vector2(8, 0))
	_cut_first()
	second.hp = 0.0
	_run(tuning.chain_gap_ticks)
	assert_false(first.alive())
	assert_false(third.alive(), "the gap's cut lands on the next body still standing")


func test_a_robot_in_the_file_takes_the_robot_cut() -> void:
	var first: Fighter = _spawn(Vector2(5, 0))
	var robot: Fighter = _spawn(Vector2(7, 0), 100.0)
	robot.machine = true
	_cut_first()
	_run(tuning.chain_gap_ticks)
	assert_false(first.alive())
	var cut: float = ghost.strike.attacks.num(&"kerf", &"robot_damage")
	assert_almost_eq(robot.hp, 100.0 - cut, 0.001)


func test_preview_before_first_pilot_tick_has_no_follow_up_targets() -> void:
	var first: Fighter = _spawn(Vector2(5, 0))
	var chain: KerfChain = ghost.dump.kerf.chain
	ghost.dump.stage_now = null
	assert_true(chain.plan(ghost, Vector2.ZERO, first).is_empty())
