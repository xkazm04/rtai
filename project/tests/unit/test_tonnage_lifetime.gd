extends GutTest
## GhostPilot assigns the lane's stage on first use. A stage owns its pilot.
## The last drop must not keep an arena, squad and all their callbacks alive.

var _actions: Array[StringName]


func before_all() -> void:
	_actions = InputMap.get_actions()


func after_all() -> void:
	for id: StringName in InputMap.get_actions():
		if not _actions.has(id):
			InputMap.erase_action(id)


func test_the_first_step_does_not_keep_a_closed_session_alive() -> void:
	var run: GauntletRun = GauntletRun.new()
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	var s: GauntletSession = GauntletSession.open_street(bus, data, run, GauntletPilot.new())
	var watch: WeakRef = weakref(s.stage)
	var arena: WeakRef = weakref(s.stage.arena)
	var dump: TonnageDump = s.pilot.ghosts.deploy.dump
	s.step()
	assert_same(dump.stage_now, s.stage)
	s.close()
	s = null
	assert_true(watch.get_ref() == null)
	assert_true(arena.get_ref() == null)
	assert_null(dump.stage_now)


func test_the_drop_can_move_between_stages_and_clear_explicitly() -> void:
	var dump: TonnageDump = TonnageDump.new()
	var first: CollectCallStage = CollectCallStage.new(StageLayout.shipped())
	var second: CollectCallStage = CollectCallStage.new(StageLayout.shipped())
	dump.stage_now = first
	assert_same(dump.stage_now, first)
	dump.stage_now = second
	assert_same(dump.stage_now, second)
	dump.stage_now = null
	assert_null(dump.stage_now)
