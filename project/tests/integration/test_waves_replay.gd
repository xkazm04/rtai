extends GutTest
## A gauntlet or survival run replays from its seed, its input tape and its recorded decisions
## (ChoiceTape), whether a bot took the cards inside the clearing tick or a menu took them later.

const WAVES: int = 1
const MENU_TICKS: int = 40  # the world keeps running this long behind a live card screen

var _guard: TestStateGuard


func before_all() -> void:
	_guard = TestStateGuard.snapshot(get_tree())


func after_all() -> void:
	_guard.restore(get_tree())


func _case(mode: StringName) -> WaveCase:
	var c: WaveCase = WaveCase.new()
	c.mode = mode
	c.seed = 11
	c.waves = WAVES
	return c


func _open(c: WaveCase, pilot: GauntletPilot = null) -> WavePlay:
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	return c.open(bus, data, pilot)


func _record(mode: StringName, menu: bool) -> ReplayLog:
	var bot: GauntletTestPlayer = GauntletTestPlayer.new()
	bot.configure(&"expert", &"random", 11)
	var w: WavePlay = _open(_case(mode), bot)
	w.waves.manual_picks = menu
	w.session.stage.arena.rivet.hp_floor = 1.0
	w.loop().start_recording()
	var waited: int = 0
	for i: int in 9000:
		if w.over():
			break
		w.step()
		waited = waited + 1 if not w.waves.pending.is_empty() else 0
		if menu and waited > MENU_TICKS:
			assert_true(w.waves.choose(waited % w.waves.pending.size()))
	assert_eq(w.run.wave, WAVES, "%s reached its last wave" % mode)
	assert_eq(w.run.picks.size(), WAVES)
	var log: ReplayLog = w.loop().finish_recording()
	w.close()
	return log


func _verify(log: ReplayLog) -> String:
	var w: WavePlay = _open(WaveCase.of_log(log))
	w.session.stage.arena.rivet.hp_floor = 1.0
	var reason: String = w.verify(log)
	w.close()
	return reason


func _reload(log: ReplayLog) -> ReplayLog:
	var path: String = TestTmp.dir("waves_replay").path_join("run.json")
	assert_eq(log.save(path), OK)
	return ReplayLog.load_file(path)


func _side(log: ReplayLog) -> int:
	return log.choices[0][1]


func test_a_bot_run_replays_without_its_bot() -> void:
	for mode: StringName in WaveCase.MODES:
		var log: ReplayLog = _reload(_record(mode, false))
		assert_eq(log.choices.size(), WAVES, "%s: the picks are on the tape" % mode)
		assert_eq(_side(log), 1, "taken inside the clearing tick")
		assert_eq(_verify(log), "", String(mode))


func test_a_menu_run_replays_its_picks_between_ticks() -> void:
	var log: ReplayLog = _reload(_record(&"gauntlet", true))
	assert_eq(log.choices.size(), WAVES)
	assert_eq(_side(log), 0, "taken between ticks")
	assert_eq(_verify(log), "")


func test_another_card_is_another_run() -> void:
	var log: ReplayLog = _record(&"gauntlet", false)
	var card: int = log.choices[0][3]
	log.choices[0][3] = (card + 1) % 3
	assert_ne(_verify(log), "")
