extends Node
## Plays random cases until the time is gone, and writes one JSON line a case to
## `<out>/hunt.jsonl`. Then the earliest run that broke each rule is cut down and saved as
## `<out>/<signature>.json`, a `gtai.replay/1` tape that breaks the rule again when played.
## tools/fuzz/fuzz.mjs launches it and prints the table.

const KNOWN_FLAGS: PackedStringArray = [
	"--out",
	"--cases",
	"--minutes",
	"--seed",
	"--player",
	"--mode",
	"--ticks",
	"--shrink",
	"--waves-from",
	"--verify",
	"--per-rule",
	"--keep",
	"--boss-phase"
]
const StreetEntry = preload("res://dev/gauntlet/gauntlet.gd")
const SHRINK_TICKS: int = 40000
const LATEST_WAVE: int = 12
const SKILLS: Array[StringName] = [&"novice", &"average", &"expert"]
const MODES: Array[StringName] = [&"gauntlet", &"gauntlet", &"survival"]

var _errors: FuzzErrors = FuzzErrors.new()
var _args: ArenaArgs
var _out: String
## signature -> the run that broke it on the earliest tick.
var _found: Dictionary[String, FuzzTrial] = {}
var _times: Dictionary[String, int] = {}


func _ready() -> void:
	_args = ArenaArgs.parse()
	var problem: String = StreetEntry.invalid_flag(_args, KNOWN_FLAGS)
	_out = _args.text("--out")
	if problem != "" or not _out.is_absolute_path():
		Log.error("fuzz", "invalid argument %s" % (problem if problem != "" else "--out"))
		get_tree().quit(2)
		return
	OS.add_logger(_errors)
	if DirAccess.make_dir_recursive_absolute(_out) != OK:
		get_tree().quit(1)
		return
	FuzzBossWatch.from_phase = _args.text("--boss-phase", "1").to_int()
	_hunt.call_deferred()


func _hunt() -> void:
	var first: int = _args.text("--seed", "1").to_int()
	var cases: int = _args.text("--cases", "1000000").to_int()
	var until: int = Time.get_ticks_msec() + int(_args.text("--minutes", "5").to_float() * 60000.0)
	var total: int = 0
	for i: int in cases:
		if Time.get_ticks_msec() >= until:
			break
		total += _case(first + i, i < _args.text("--keep", "0").to_int())
	for signature: String in _worth_cutting():
		_keep(_found[signature], signature)
	Log.info("fuzz", "hunt over: %d ticks, %d distinct faults" % [total, _found.size()])
	OS.remove_logger(_errors)
	get_tree().quit(0)


## The most often broken signatures, at most `--per-rule` of one rule: a body in a wall is one bug,
## whoever it is.
func _worth_cutting() -> Array[String]:
	var names: Array[String] = _found.keys()
	names.sort_custom(func(a: String, b: String) -> bool: return _times[a] > _times[b])
	var most: int = _args.text("--per-rule", "2").to_int()
	var taken: Dictionary[String, int] = {}
	var out: Array[String] = []
	for name_of: String in names:
		var rule: String = name_of.get_slice(":", 0)
		if taken.get(rule, 0) < most:
			taken[rule] = taken.get(rule, 0) + 1
			out.append(name_of)
	return out


## Plays one case; `keep` saves its whole tape as run_<seed>.json (for `fuzz.mjs views`).
func _case(seed: int, keep: bool) -> int:
	var started: int = Time.get_ticks_msec()
	var rng: RandomNumberGenerator = RngRegistry.new(seed).stream(&"fuzz_case")
	var case: WaveCase = _draw_case(seed, rng)
	var name: String = _args.text("--player", "mutant")
	var player: GauntletPilot = FuzzMonkey.new() if name == "monkey" else FuzzMutant.new()
	player.configure(SKILLS[rng.randi_range(0, 2)], &"random", seed)
	var trial: FuzzTrial = FuzzTrial.new(case, _errors)
	trial.live(player, _args.text("--ticks", "7200").to_int())
	var row: Dictionary = {
		"seed": seed,
		"player": name,
		"case": case.to_dict(),
		"ticks": trial.ticks,
		"wave": trial.wave,
		"picks": trial.picks,
		"used": trial.used,
		"ms": Time.get_ticks_msec() - started,
		"looks": trial.looks,
		"boss": trial.bosses,
		"cars": trial.cars,
		"faults": trial.faults.map(func(f: FuzzFault) -> Dictionary: return f.to_dict()),
	}
	if _args.text("--verify", "off") == "on":
		row["replay"] = _verify(trial)
	_write_line(row)
	if keep and trial.to_log().save(_out.path_join("run_%d.json" % seed)) != OK:
		Log.error("fuzz", "cannot keep the tape of seed %d" % seed)
	for fault: FuzzFault in trial.faults:
		var name_of: String = fault.signature()
		_times[name_of] = _times.get(name_of, 0) + 1
		var best: FuzzTrial = _found.get(name_of)
		if best == null or fault.tick < best.fault(name_of).tick:
			_found[name_of] = trial
	return trial.ticks


func _draw_case(seed: int, rng: RandomNumberGenerator) -> WaveCase:
	var case: WaveCase = WaveCase.new()
	case.seed = seed
	var mode: String = _args.text("--mode", "both")
	var pick: int = rng.randi_range(0, 2)
	case.mode = StringName(mode) if mode != "both" else MODES[pick]
	var from: String = _args.text("--waves-from", "")
	var drawn: int = rng.randi_range(1, LATEST_WAVE)
	case.start_wave = from.to_int() if from != "" else drawn
	return case


## Does the run come out the same from its own tape? "" = yes.
func _verify(trial: FuzzTrial) -> String:
	var again: FuzzTrial = FuzzTrial.new(trial.case, _errors)
	again.taped(trial.words, trial.choices, false, "")
	if again.final_hash == trial.final_hash:
		return ""
	return "tick %d/%d wave %d/%d" % [trial.ticks, again.ticks, trial.wave, again.wave]


func _keep(trial: FuzzTrial, signature: String) -> void:
	var started: int = Time.get_ticks_msec()
	var tick: int = trial.fault(signature).tick
	var budget: int = _args.text("--shrink", str(SHRINK_TICKS)).to_int()
	var shrink: FuzzShrink = FuzzShrink.new(trial, signature, _errors, budget)
	var small: FuzzTrial = shrink.run()
	var kept: FuzzTrial = small if small != null else trial
	var log: ReplayLog = kept.to_log(small != null)
	var last: FuzzFault = kept.fault(signature)
	var options: Dictionary = log.get_meta(&"record_options", {})
	options["fault"] = last.to_dict()
	log.set_meta(&"record_options", options)
	var path: String = _out.path_join(signature.validate_filename().replace(" ", "_") + ".json")
	if log.save(path) != OK:
		Log.error("fuzz", "cannot save %s" % path)
	_write_line(
		{
			"found": signature,
			"seed": trial.case.seed,
			"tick": tick,
			"times": _times[signature],
			"detail": last.detail,
			"tape": path,
			"tape_ticks": log.ticks,
			"reproduced": small != null,
			"replays": shrink.replays,
			"ms": Time.get_ticks_msec() - started,
		}
	)


func _write_line(row: Dictionary) -> void:
	var path: String = _out.path_join("hunt.jsonl")
	var file: FileAccess = FileAccess.open(path, FileAccess.READ_WRITE)
	if file == null:
		file = FileAccess.open(path, FileAccess.WRITE)
	file.seek_end()
	if not file.store_line(JSON.stringify(row, "", true)):
		Log.error("fuzz", "cannot write %s" % path)
	file.close()
