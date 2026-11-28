extends RefCounted
## Two-process SIM-05 probe. The dev gauntlet CLI has no record/replay switches.
## Compose its street and waves as usual, then use the game's recorder and verifier.


func run() -> int:
	var tape: ReplayLog = null
	var play: bool = LaunchArgs.has("--replay")
	if play:
		tape = ControlsReplay.load_for_playback(LaunchArgs.value("--replay"))
		if tape == null or tape.ticks != 600:
			return 2
	elif not LaunchArgs.has("--record"):
		return 2
	var run_state: GauntletRun = GauntletRun.new()
	run_state.seed = tape.master_seed if play else 7
	run_state.controls = ControlsMode.id()
	var pilot: GauntletTestPlayer = GauntletTestPlayer.new()
	var session: GauntletSession = GauntletSession.open_street(Events, Data, run_state, pilot)
	if session == null:
		return 2
	pilot.configure(&"expert", &"random", run_state.seed)
	pilot.bind(run_state, session)
	var waves: GauntletWaves = GauntletWaves.attach(session, run_state, pilot, 0)
	waves.manual_picks = true
	ControlsReplay.bind(session.world.loop(), session.actions)
	Log.info("proof", "melee sweep %s" % MeleeHit.sweep)
	var result: int = 0
	if play:
		var difference: String = session.world.verify_replay(tape)
		Log.info("proof", difference if difference != "" else "identical")
		result = 0 if difference == "" else 1
	else:
		session.world.loop().start_recording()
		while session.tick() < 600:
			session.step()
		tape = session.world.loop().finish_recording()
		result = 0 if tape.save(LaunchArgs.value("--record")) == OK else 2
	Log.info(
		"proof",
		"%d ticks, %d input changes, %s" % [tape.ticks, tape.input_changes(), tape.final_hash]
	)
	session.close()
	return result
