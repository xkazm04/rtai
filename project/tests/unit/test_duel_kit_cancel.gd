extends GutTest
## --duel-kit: a swing's recovery cancels into a roll or a dash through the pilot; off, the swing
## plays on as before.

var _stage: CollectCallStage
var _pilot: StagePilot


func after_each() -> void:
	DuelKit.on = false


func _setup(on: bool) -> void:
	DuelKit.on = on
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	_stage = CollectCallStage.new(StageLayout.shipped())
	_stage.setup(World.build_context(bus, data, 1))
	_pilot = StagePilot.new(PlayerActions.shipped())
	_stage.pilot = _pilot
	_stage.arena.rivet.pos = Vector2(200.0, 200.0)


func _drive(buttons: int) -> void:
	_pilot.drive(_stage, TickInput.new(buttons, 0, 0))
	_stage.intent.clear()


## Starts a claw swing and plays it into its recovery.
func _into_recovery() -> void:
	_drive(1 << _pilot.actions.bit(&"melee"))
	for i: int in 60:
		if _pilot.melee.combo.phase() == MeleeCombo.Phase.RECOVERY:
			return
		_drive(0)
	fail_test("the swing never reached its recovery")


func test_a_roll_or_a_dash_cuts_the_recovery() -> void:
	for action: StringName in [&"roll", &"dash"]:
		_setup(true)
		_into_recovery()
		assert_true(_pilot.melee.busy())
		_drive(1 << _pilot.actions.bit(action))
		var phase: PlayerMotion.Phase = _pilot.motion.phase
		assert_true(
			phase in [PlayerMotion.Phase.ROLL, PlayerMotion.Phase.DASH], "%s began" % action
		)
		assert_false(_pilot.melee.busy(), "the %s ended the swing" % action)


func test_a_dash_cancel_goes_on_with_the_chain() -> void:
	_setup(true)
	_into_recovery()
	_drive(1 << _pilot.actions.bit(&"dash"))
	for i: int in _pilot.motion.dash.ticks:
		_drive(0)
	assert_eq(_pilot.motion.phase, PlayerMotion.Phase.FREE)
	assert_lt(_pilot.motion.dash.ticks, _pilot.melee.combo.table.combo_window_ticks)
	_drive(1 << _pilot.actions.bit(&"melee"))
	assert_eq(_pilot.melee.combo.hit_index, 2, "the dash kept the chain's place")


func test_the_windup_is_not_cut() -> void:
	_setup(true)
	_drive(1 << _pilot.actions.bit(&"melee"))
	assert_eq(_pilot.melee.combo.phase(), MeleeCombo.Phase.WINDUP)
	_drive(1 << _pilot.actions.bit(&"dash"))
	assert_true(_pilot.melee.busy(), "a committed wind-up plays on")


func test_off_a_roll_leaves_the_swing_playing() -> void:
	_setup(false)
	_into_recovery()
	_drive(1 << _pilot.actions.bit(&"roll"))
	assert_eq(_pilot.motion.phase, PlayerMotion.Phase.ROLL)
	assert_true(_pilot.melee.busy(), "today's swing plays through the roll")
