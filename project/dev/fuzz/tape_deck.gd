class_name TapeDeck
extends RefCounted
## Puts a saved waves tape on a dev entry's session: the recorded words, the recorded decisions and
## the skipped waves. The entry opens itself from its own flags (tools/fuzz/fuzz.mjs passes the
## tape's), so what plays is the real scene with its real view.

const FLAG: String = "--play-tape"

var log: ReplayLog
var case: WaveCase
## What the tape was kept for ({} for a plain recorded run).
var fault: Dictionary = {}
var _session: GauntletSession


static func open(args: ArenaArgs) -> TapeDeck:
	var loaded: ReplayLog = ReplayLog.load_file(args.text(FLAG))
	var c: WaveCase = WaveCase.of_log(loaded) if loaded != null else null
	if c == null:
		Log.error("tape", "%s is not a tape of a waves run" % args.text(FLAG))
		return null
	var deck: TapeDeck = TapeDeck.new()
	deck.log = loaded
	deck.case = c
	var options: Dictionary = loaded.get_meta(&"record_options", {})
	deck.fault = options.get("fault", {})
	return deck


func start(session: GauntletSession, run: GauntletRun) -> void:
	_session = session
	RunMemory.play(log)
	run.profile = case.profile
	case.skip_waves(session.stage, run)
	session.world.loop().set_input(ReplayInput.new(log))
	session.world.loop().choices.play(log.choices)


func over() -> bool:
	return _session.tick() >= log.ticks


## "" when the run came out as recorded.
func verdict() -> String:
	_session.world.loop().choices.play_last()
	var refused: String = _session.world.loop().choices.refused
	if refused != "":
		return refused
	return "" if _session.world.loop().state_hash() == log.final_hash else "final hash differs"
