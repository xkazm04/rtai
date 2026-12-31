extends Scenario
## The slice's main scene (boot/quest1.tscn) played headless to "paid" through the bound input
## only: the Start button is pressed, then every tick CollectCallInputDriver turns the bot's
## decision into simulated input events (joypad sticks and trigger, the interact key), LiveInput
## samples them into TickInput, and StagePilot moves Rivet. The run is recorded and the log
## replays bit-identically on a fresh session (SIM-05). Leaves quest1-input.json.

const BEFORE: String = "1111b382a4df6c875c9e75718faa4c281cbd340b947ab5905982691691f8bbb2"
## n45 yes-live: 1eefa04f with --n45=off. --traffic-n45 moves the passers-by (they wait for a car at
## the kerb and appear elsewhere). Same: the five checkpoints' ticks, the end (19109), the totals of
## kills, shots and deaths, the pay. Not the same: 1071 changes of the pad's input, before 1057.
## n45 yes-three: 10646664 with --city-spell-n45=off (people make way, a car clears its junction).
## Same: the beats, four of the five checkpoints' ticks, kills, shots, deaths, the pay. The last
## beat and the end come one tick later (16173, 19110); 1066 changes of the pad's input.
const PROMOTED: String = "9e2de166e9d84bda9361b60fb6f328159111ae922e401a7e6650fd7d38b5fb49"
const EVIDENCE_FILE: String = "quest1-input.json"
const TIMEOUT_TICKS: int = 25 * 60 * SimClock.TICK_RATE
const LOAD_BEAT: String = "b4-dock"
var _save_path: String = TestTmp.dir("quest1").path_join("checkpoint.json")
## The exported exe checks this input log with --replay.
var _log_path: String
var _expected: String


func run(tree: SceneTree) -> String:
	# Keep the original golden too. The new pilot reaches hot-walk one tick earlier.
	LaunchArgs.parse(["--n41=off"])
	var control: String = _run_profile(tree, BEFORE)
	LaunchArgs.parse()
	if control != "":
		return "pre-promotion control: " + control
	return _run_profile(tree, PROMOTED)


func _run_profile(tree: SceneTree, expected: String) -> String:
	_expected = expected
	_log_path = TestTmp.dir("quest1").path_join(expected.left(8) + ".replay.json")
	var scene: PackedScene = load("res://boot/quest1.tscn") as PackedScene
	var game: Quest1Game = scene.instantiate() as Quest1Game
	game.save_path = ""
	game.settings_path = ""
	tree.root.add_child(game)
	game.boot()
	game.card.start_button.pressed.emit()
	if game.session == null:
		game.free()
		return "the Start button did not open quest 1"
	var s: Quest1Session = game.session
	s.world.set_process(false)
	s.world.loop().start_recording()
	var driver: CollectCallInputDriver = CollectCallInputDriver.new(s.stage, s.system)
	var beats: Array[String] = []
	var saves: Array[Checkpoint] = []
	var hints: Array[StringName] = []
	_play(s, driver, beats, saves, hints)
	var log: ReplayLog = s.world.loop().finish_recording()
	var out: Dictionary = _evidence(s, driver, beats, log)
	out["log"] = ProjectSettings.globalize_path(_log_path)
	out["log_saved"] = log.save(_log_path) == OK
	var reason: String = _verdict(s, log, out)
	out["hints"] = hints
	if reason == "" and hints.size() < 10:
		reason = "the objective hints covered only %d prompts: %s" % [hints.size(), hints]
	out["checkpoints"] = saves.map(func(c: Checkpoint) -> String: return "%s@%d" % [c.beat, c.tick])
	if reason == "":
		reason = _check_checkpoint(saves, out)
	if reason == "":
		reason = _check_restart(game)
	out["verdict"] = "pass" if reason == "" else reason
	var file: String = EVIDENCE_FILE if expected == PROMOTED else "quest1-input-before.json"
	var write_error: String = write_evidence(file, out)
	Log.info("scenario", "quest1 input: %s" % JSON.stringify(out))
	game.free()
	return reason if reason != "" else write_error


## The failed card's Retry: the game drops its session and resumes the Dock 9 checkpoint.
func _check_restart(game: Quest1Game) -> String:
	game.restart(Checkpoint.load_file(_save_path))
	var ok: bool = game.session != null and game.session.beat_id() == LOAD_BEAT
	return "" if ok else "Retry did not resume the %s checkpoint" % LOAD_BEAT


## Drives the run to the end, noting beats, beat checkpoints and objective prompts seen.
func _play(
	s: Quest1Session,
	driver: CollectCallInputDriver,
	beats: Array[String],
	saves: Array[Checkpoint],
	hints: Array[StringName]
) -> void:
	while not driver.done() and s.tick() < TIMEOUT_TICKS:
		driver.act()
		s.step()
		var hint: StringName = ObjectiveHint.of(s.stage, s.system).key
		if hint != &"" and not hints.has(hint):
			hints.append(hint)
		var cp: Checkpoint = s.poll_checkpoint()
		if cp != null:
			saves.append(cp)
		if beats.is_empty() or beats[-1] != s.beat_id():
			beats.append(s.beat_id())
	driver.release()


func _verdict(s: Quest1Session, log: ReplayLog, out: Dictionary) -> String:
	if not s.paid():
		var at: Array = [s.system.runner.state_name(), s.beat_id(), s.tick()]
		return "not paid: state %s at beat %s, tick %d" % at
	if log.input_changes() < 100:
		return "too few input changes (%d): the input path was idle" % log.input_changes()
	if log.final_hash != _expected:
		return "quest 1 input final hash changed: " + log.final_hash
	LaunchArgs.parse(["--controls=legacy" if s.actions.wheel else "--controls=wheel"])
	var loaded: ReplayLog = ControlsReplay.load_for_playback(_log_path) if out.log_saved else null
	if loaded == null:
		LaunchArgs.parse()
		return "cannot reopen the quest input tape"
	var bus: EventBus = EventBus.new()
	var data: DataStore = DataStore.new()
	var again: Quest1Session = Quest1Session.open(bus, data)
	var divergence: String = again.world.verify_replay(loaded)
	if again.actions.wheel != s.actions.wheel:
		divergence = "quest replay opened with different controls from the recording"
	if _expected == BEFORE:
		LaunchArgs.parse(["--n41=off"])
	else:
		LaunchArgs.parse()
	out["replay"] = "identical" if divergence == "" else divergence
	again.world.free()
	bus.free()
	data.free()
	return "" if divergence == "" else "the recorded input did not replay: %s" % divergence


## The beat checkpoints: one per beat after the first, the Dock 9 one saved to a file, loaded,
## resumed on a fresh world to the same hash; a tampered copy is refused (TST-05).
func _check_checkpoint(saves: Array[Checkpoint], out: Dictionary) -> String:
	if saves.size() != 5:
		return "expected 5 beat checkpoints (b2..b6), got %d" % saves.size()
	var pick: Array[Checkpoint] = saves.filter(
		func(c: Checkpoint) -> bool: return c.beat == LOAD_BEAT
	)
	if pick.is_empty() or pick[0].save(_save_path) != OK:
		return "cannot save the %s checkpoint to %s" % [LOAD_BEAT, _save_path]
	var loaded: Checkpoint = Checkpoint.load_file(_save_path)
	if loaded == null or JSON.stringify(loaded.to_dict()) != JSON.stringify(pick[0].to_dict()):
		return "the checkpoint did not round-trip through %s" % _save_path
	var bus: EventBus = EventBus.new()
	var data: DataStore = DataStore.new()
	var resumed: Quest1Session = Quest1Session.resume(bus, data, loaded)
	var ok: bool = resumed != null and resumed.beat_id() == LOAD_BEAT
	if resumed != null:
		resumed.world.free()
	loaded.inputs[loaded.inputs.size() / 2] = TickInput.new(0, 127, 0).pack()
	var tampered: Quest1Session = Quest1Session.resume(bus, data, loaded)
	var refused: bool = tampered == null
	if tampered != null:
		tampered.world.free()
	bus.free()
	data.free()
	out["checkpoint_load"] = {"beat": LOAD_BEAT, "resumed": ok, "tamper_refused": refused}
	if not ok:
		return "the %s checkpoint did not resume to its hash" % LOAD_BEAT
	return "" if refused else "a tampered checkpoint loaded (planted fault not caught)"


func _evidence(
	s: Quest1Session, d: CollectCallInputDriver, beats: Array[String], log: ReplayLog
) -> Dictionary:
	return {
		"scene": "res://boot/quest1.tscn",
		"path": "simulated InputEvents -> InputMap -> LiveInput -> TickInput -> StagePilot",
		"ticks": s.tick(),
		"seconds": s.tick() / float(SimClock.TICK_RATE),
		"state": s.system.runner.state_name(),
		"paid": s.stage.wallet.cash - s.cash_before,
		"beats": beats,
		"deaths": s.stage.deaths,
		"kills": s.stage.arena.kills,
		"shots": s.stage.shots_fired,
		"interact_presses": d.presses,
		"input_events": d.events_sent,
		"input_changes": log.input_changes(),
		"final_hash": log.final_hash,
	}
