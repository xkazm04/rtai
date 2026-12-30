extends GutTest
## n45 --road-ahead-n45: a run whose roads were chosen with the seam in the picture replays from
## its tape to the same state: where the chosen block starts comes from the sim alone.

## A seed whose fight cuts a block in the picture. If the way a wave runs in changes, look for
## another: 1, 3 and 7 of the first seven do today.
const SEED: int = 7

var _guard: TestStateGuard


func before_all() -> void:
	_guard = TestStateGuard.snapshot(get_tree())
	LaunchArgs.parse(["--n44=on", "--walk-in-n45=on", "--road-ahead-n45=on"])


func after_all() -> void:
	LaunchArgs.parse()
	_guard.restore(get_tree())


func _open(c: WaveCase, pilot: GauntletPilot = null) -> WavePlay:
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	var w: WavePlay = c.open(bus, data, pilot)
	w.session.stage.arena.rivet.hp_floor = 1.0
	return w


func test_a_run_with_a_road_chosen_in_the_picture_replays() -> void:
	var c: WaveCase = WaveCase.new()
	c.seed = SEED
	c.waves = 2
	var bot: GauntletTestPlayer = GauntletTestPlayer.new()
	bot.configure(&"expert", &"random", SEED)
	var w: WavePlay = _open(c, bot)
	w.loop().start_recording()
	var rests: int = 0
	for i: int in 9000:
		if w.over():
			break
		var blocks: int = w.session.street.window.size()
		w.step()
		rests += int(w.session.street.window.size() > maxi(3, blocks))
	assert_true(w.over(), "both waves can be won")
	assert_gt(rests, 0, "a block was cut")
	var log: ReplayLog = w.loop().finish_recording()
	w.close()
	var again: WavePlay = _open(WaveCase.of_log(log))
	assert_eq(again.verify(log), "")
	again.close()
