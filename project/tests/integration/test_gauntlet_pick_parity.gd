extends GutTest
## wk 02 CL-03: a pick taken between ticks (the filmed view, manual_picks) and a pick taken on
## the clear tick (the headless batch) leave the same run, so a --pick-hold=0 take is the batch run.

const WAVES: int = 2

var _guard: TestStateGuard  # 09 CH-04: the street installs the shipped InputMap


func before_all() -> void:
	_guard = TestStateGuard.snapshot(get_tree())


func after_all() -> void:
	_guard.restore(get_tree())


func _play(manual: bool) -> Dictionary:
	var run: GauntletRun = GauntletRun.new()
	run.seed = 11
	var picker: GauntletPilot = GauntletPilot.new()
	picker.configure(&"average", &"random", run.seed)
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	var session: GauntletSession = GauntletSession.open_street(bus, data, run, picker)
	var waves: GauntletWaves = GauntletWaves.attach(session, run, picker, WAVES)
	waves.manual_picks = manual
	var offers: int = 0
	var arena: CombatArena = session.stage.arena
	for n: int in WAVES:
		arena.rivet.pos = Vector2(session.street.current().end_x() + 0.1, 0)
		session.step()
		for foe: Fighter in arena.hostiles:
			arena.damage(foe, foe.max_hp * 10, arena.rivet.id, &"claw")
		session.step()
		while manual and not waves.pending.is_empty():
			offers += 1
			assert_true(waves.choose(picker.pick(waves.pending)))
		session.step()
	var result: Dictionary = run.to_result()
	session.close()
	assert_true(waves.done, "both waves cleared")
	if manual:
		assert_gt(offers, 0, "the manual path took its picks between ticks")
	return result


func test_manual_picks_between_ticks_equal_instant_picks() -> void:
	var instant: Dictionary = _play(false)
	var manual: Dictionary = _play(true)
	var reached: int = instant["wave_reached"]
	assert_eq(reached, WAVES)
	var picks: Array = instant["picks"]
	assert_eq(picks.size(), WAVES)
	assert_eq(JSON.stringify(manual, "", true), JSON.stringify(instant, "", true))
