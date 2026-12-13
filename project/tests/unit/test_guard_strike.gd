extends GutTest
## n39 rivet (--rivet-feel): a melee press under the raised guard swings (PlayerGuardInput).

var _stage: CollectCallStage
var _aim: int
var _guard: int
var _strike: int


func before_each() -> void:
	_stage = CollectCallStage.new(StageLayout.shipped())
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	_stage.setup(World.build_context(bus, data, 22))
	var actions: PlayerActions = PlayerActions.shipped(true)
	_stage.pilot = StagePilot.new(actions)
	_stage.arena.rivet.pos = Vector2.ZERO
	_stage.arena.rivet.facing = Vector2.RIGHT
	_aim = PlayerCommand.pack_aim(Vector2.RIGHT, actions)
	_guard = 1 << actions.bit(&"guard")
	_strike = 1 << actions.bit(&"melee")


func after_each() -> void:
	LaunchArgs.parse()


func _drive(buttons: int) -> void:
	_stage.pilot.drive(_stage, TickInput.new(_aim | buttons))


func test_flag_off_the_press_under_the_guard_is_lost() -> void:
	LaunchArgs.parse([])
	_drive(_guard)
	assert_true(_stage.pilot.guard.up())
	_drive(_guard | _strike)
	assert_eq(_stage.pilot.melee.combo.starts, 0)
	assert_true(_stage.pilot.guard.up())


func test_flag_on_the_press_swings_and_the_held_guard_stays_down() -> void:
	LaunchArgs.parse(["--rivet-feel=on"])
	_drive(_guard)
	assert_true(_stage.pilot.guard.up())
	_drive(_guard | _strike)
	assert_eq(_stage.pilot.melee.combo.starts, 1, "the swing starts on the press")
	assert_false(_stage.pilot.guard.up(), "the guard gives way")
	for i: int in 90:
		_drive(_guard)
	assert_false(_stage.pilot.guard.up(), "a held button does not raise it again")
	assert_eq(_stage.pilot.melee.combo.starts, 1)


func test_flag_on_a_new_guard_press_blocks_again_and_cuts_the_swing() -> void:
	LaunchArgs.parse(["--rivet-feel=on"])
	_drive(_guard)
	_drive(_guard | _strike)
	_drive(_guard)
	assert_ne(_stage.pilot.melee.combo.phase(), MeleeCombo.Phase.NONE, "the swing is running")
	_drive(0)
	_drive(_guard)
	assert_true(_stage.pilot.guard.up())
	assert_eq(_stage.pilot.melee.combo.phase(), MeleeCombo.Phase.NONE, "and is cut short")


func test_draw_only_keeps_the_input_as_before() -> void:
	LaunchArgs.parse(["--rivet-feel=draw"])
	assert_true(RivetBeats.on(), "the body plays")
	_drive(_guard)
	_drive(_guard | _strike)
	assert_eq(_stage.pilot.melee.combo.starts, 0, "the press is lost, as on the base")
	assert_true(_stage.pilot.guard.up())


func test_the_umbrella_turns_it_on_and_the_lane_flag_can_turn_it_off() -> void:
	LaunchArgs.parse(["--n39=on"])
	assert_true(RivetBeats.on())
	LaunchArgs.parse(["--n39=on", "--rivet-feel=off"])
	assert_false(RivetBeats.on())
	LaunchArgs.parse(["--rivet-feel=on"])
	assert_true(RivetBeats.on())


func test_flag_off_the_guard_hashes_as_before() -> void:
	LaunchArgs.parse([])
	_drive(_guard)
	_drive(_guard | _strike)
	var with: StreamPeerBuffer = StreamPeerBuffer.new()
	_stage.pilot.guard.write_state(with)
	var plain: PlayerGuard = PlayerGuard.new()
	plain.step(true, true)
	plain.step(true, true)
	var without: StreamPeerBuffer = StreamPeerBuffer.new()
	plain.write_state(without)
	assert_eq(with.get_size(), without.get_size())
