extends GutTest
## n45 --walk-in-n45: a run played in a very wide window (32:9) brings everybody in from outside
## that picture, past the block's seam if it must, and replays: the picture is on the tape.

const HALF_M: Vector2 = Vector2(44.5, 13.3)

var _guard: TestStateGuard


func before_all() -> void:
	_guard = TestStateGuard.snapshot(get_tree())


func before_each() -> void:
	LaunchArgs.parse(["--n44=on", "--walk-in-n45=on"])  # as a normal launch: squad tactics on


func after_all() -> void:
	LaunchArgs.parse()
	_guard.restore(get_tree())


func _open(c: WaveCase, pilot: GauntletPilot = null) -> WavePlay:
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	var w: WavePlay = c.open(bus, data, pilot)
	w.session.stage.arena.rivet.hp_floor = 1.0
	return w


func _record(mode: StringName) -> ReplayLog:
	var c: WaveCase = WaveCase.new()
	c.mode = mode
	c.seed = 11
	c.waves = 1
	var bot: GauntletTestPlayer = GauntletTestPlayer.new()
	bot.configure(&"expert", &"random", 11)
	var w: WavePlay = _open(c, bot)
	w.loop().start_recording()
	assert_true(w.waves.choices.take(SquadWalkIn.CHOICE, SquadWalkIn.packed(HALF_M)))
	var seen: Dictionary[int, bool] = {}
	var popped: int = 0
	for i: int in 9000:
		if w.over():
			break
		w.step()
		for foe: Fighter in w.session.stage.arena.hostiles:
			if not seen.has(foe.id):
				seen[foe.id] = true
				var off: Vector2 = (foe.pos - w.session.stage.arena.rivet.pos).abs()
				popped += int(off.x < HALF_M.x and off.y < HALF_M.y)
	assert_true(w.over(), "%s: the wave can be won, left: %s" % [mode, _left(w)])
	assert_gt(seen.size(), 5)
	assert_eq(popped, 0, "%s: nobody is suddenly in the picture" % mode)
	var log: ReplayLog = w.loop().finish_recording()
	w.close()
	return log


func _left(w: WavePlay) -> PackedStringArray:
	var left: PackedStringArray = []
	for foe: Fighter in w.session.stage.arena.hostiles:
		if foe.alive():
			@warning_ignore("return_value_discarded")
			left.append("%s %s" % [foe.archetype, foe.pos.snappedf(0.1)])
	return left


func _check(mode: StringName) -> void:
	var log: ReplayLog = _record(mode)
	assert_eq(str(log.choices[0][2]), String(SquadWalkIn.CHOICE))
	var w: WavePlay = _open(WaveCase.of_log(log))
	assert_eq(w.verify(log), "", String(mode))
	w.close()


func test_the_street_in_a_very_wide_window() -> void:
	_check(&"gauntlet")


func test_the_yard_in_a_very_wide_window() -> void:
	_check(&"survival")
