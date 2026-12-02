extends GutTest
## wk 02 CL-04: --start-loadout grants weapon and ghost rows before wave 1 and lists them.

var run: GauntletRun
var session: GauntletSession

var _guard: TestStateGuard  # 09 CH-04: the street installs the shipped InputMap


func before_all() -> void:
	_guard = TestStateGuard.snapshot(get_tree())


func after_all() -> void:
	_guard.restore(get_tree())


func before_each() -> void:
	run = GauntletRun.new()
	run.seed = 7
	run.profile = &"average"
	run.controls = &"wheel"
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	session = GauntletSession.open_street(bus, data, run, GauntletPilot.new())


func after_each() -> void:
	session.close()


func test_parse_drops_blanks() -> void:
	assert_eq(
		RunLoadout.parse("chainsaw, ,ghost_ohm,"), [&"chainsaw", &"ghost_ohm"] as Array[StringName]
	)


func test_chainsaw_is_in_the_carry_at_tick_zero_and_the_result_lists_it() -> void:
	var ids: Array[StringName] = [&"chainsaw"]
	var granted: Array[StringName] = RunLoadout.apply(session.bonuses, run, ids)
	assert_eq(granted, [&"weapon_chainsaw"] as Array[StringName])
	assert_eq(session.tick(), 0)
	assert_has(session.bonuses.owned(), &"chainsaw")
	var result: Dictionary = run.to_result()
	var listed: Array = result["loadout"]
	assert_eq(listed, ["weapon_chainsaw"])


func test_ghost_rows_by_id_unknown_ids_skipped_and_no_field_when_empty() -> void:
	assert_false(run.to_result().has("loadout"))
	var ids: Array[StringName] = [&"ghost_ohm", &"no_such_row", &"stat_damage_10"]
	var granted: Array[StringName] = RunLoadout.apply(session.bonuses, run, ids)
	assert_eq(granted, [&"ghost_ohm"] as Array[StringName])
	assert_has(session.bonuses.owned(), &"ohm")
