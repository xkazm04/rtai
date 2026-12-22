extends Node
## Does a tape still break its rule? Each tape of `--tapes` is played under FuzzRules with this
## launch's own flags, and then its street is played `--tries` times by other hands: a fix changes
## the fight, so one quiet tape alone proves little. tools/fuzz/fuzz.mjs check launches it.

const KNOWN_FLAGS: PackedStringArray = ["--tapes", "--tries"]
const StreetEntry = preload("res://dev/gauntlet/gauntlet.gd")
## Other hands get this much longer than the tape to break the rule.
const SPARE_TICKS: int = 1200

var _errors: FuzzErrors = FuzzErrors.new()


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var problem: String = StreetEntry.invalid_flag(args, KNOWN_FLAGS)
	if problem != "" or args.text("--tapes") == "":
		Log.error("fuzz", "invalid argument %s" % (problem if problem != "" else "--tapes"))
		get_tree().quit(2)
		return
	OS.add_logger(_errors)
	var broken: int = 0
	for path: String in args.text("--tapes").split(","):
		broken += int(_check(path, args.text("--tries", "8").to_int()))
	OS.remove_logger(_errors)
	get_tree().quit(1 if broken > 0 else 0)


func _check(path: String, tries: int) -> bool:
	var log: ReplayLog = ReplayLog.load_file(path)
	var case: WaveCase = WaveCase.of_log(log) if log != null else null
	if case == null:
		Log.error("check", "%s is not a tape of a waves run" % path)
		return true
	var options: Dictionary = log.get_meta(&"record_options", {})
	var kept: Dictionary = options.get("fault", {})
	var want: String = "%s:%s" % [kept.get("rule", ""), kept.get("subject", "")]
	var tape: FuzzTrial = FuzzTrial.new(case, _errors)
	tape.carried = log.get_meta(RunMemory.META, {})
	tape.taped(FuzzTape.of_log(log), log.choices, true, want)
	var again: int = _others(tape, want, log.ticks + SPARE_TICKS, tries)
	var broke: bool = tape.fault(want) != null
	var said: String = "breaks" if broke else "quiet"
	var others: Array[String] = []
	for fault: FuzzFault in tape.faults:
		if fault.signature() != want:
			others.append(fault.signature())
	Log.info(
		"check",
		(
			"%s %s: the tape %s, other hands break it %d of %d%s"
			% [
				path.get_file(),
				want,
				said,
				again,
				tries,
				"; also " + ", ".join(others) if not others.is_empty() else ""
			]
		)
	)
	return broke or again > 0


## How many of `tries` other hands break the rule on the same street.
func _others(tape: FuzzTrial, want: String, limit: int, tries: int) -> int:
	var again: int = 0
	for i: int in tries:
		var hands: FuzzMutant = FuzzMutant.new()
		hands.configure(&"average", &"random", tape.case.seed * 1000 + i)
		var trial: FuzzTrial = FuzzTrial.new(tape.case, _errors)
		trial.carried = tape.carried
		trial.live(hands, limit, want)
		again += int(trial.fault(want) != null)
	return again
