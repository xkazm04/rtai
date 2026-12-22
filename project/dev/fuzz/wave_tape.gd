class_name WaveTape
extends RefCounted
## Tapes of played runs. A person's windowed run always leaves one in `user://tapes/` (the last
## KEEP), written at every card and at the end from what the session keeps anyway, so a crash or a
## stuck wave can be played again. `--tape=<file>` records any run in full, with a hash a second.

const FLAG: String = "--tape"
const DIR: String = "user://tapes"
const KEEP: int = 8

var _case: WaveCase
var _session: GauntletSession
var _path: String = ""
var _full: bool = false
## What earlier runs of this launch had left when the run began.
var _carried: Dictionary = {}


## Starts keeping `session`'s run; null when nobody asked and no person plays.
static func attach(
	case: WaveCase, session: GauntletSession, waves: GauntletWaves, args: ArenaArgs
) -> WaveTape:
	var asked: String = args.text(FLAG)
	var person: bool = case.profile == &"human" and DisplayServer.get_name() != "headless"
	if asked.is_empty() and not person:
		return null
	var t: WaveTape = WaveTape.new()
	t._case = case
	t._session = session
	t._carried = RunMemory.snapshot()
	case.tag(session.world.loop(), session.actions)
	t._full = not asked.is_empty()
	t._path = asked if t._full else _next_path(case.mode)
	if t._full:
		session.world.loop().start_recording()
	else:
		@warning_ignore("return_value_discarded")
		waves.pick_offered.connect(t._on_offer)
	return t


## Seals the tape; its path, or "" when it could not be written.
func close() -> String:
	var log: ReplayLog = _session.world.loop().finish_recording() if _full else _sketch()
	var err: Error = log.save(_path)
	Log.info(
		"tape", "%d ticks in %s (%d)" % [log.ticks, ProjectSettings.globalize_path(_path), err]
	)
	return _path if err == OK else ""


func _on_offer(_ids: Array[StringName]) -> void:
	@warning_ignore("return_value_discarded")
	_sketch().save(_path)


## The run so far without per-second hashes: the session's own input tape and the decisions.
func _sketch() -> ReplayLog:
	var loop: SimLoop = _session.world.loop()
	var log: ReplayLog = ReplayLog.new(_case.seed)
	log.set_meta(RunMemory.META, _carried)
	var tape: InputTape = _session.tape
	for i: int in tape.change_ticks.size():
		log.record_input(tape.change_ticks[i], TickInput.unpack(tape.change_inputs[i]))
	log.choices = loop.choices.entries()
	log.ticks = _session.tick()
	log.final_hash = loop.state_hash()
	log.set_meta(&"record_options", loop.get_meta(&"record_options", {}))
	return log


## A new file name, after dropping all but the newest KEEP - 1 tapes.
static func _next_path(mode: StringName) -> String:
	@warning_ignore("return_value_discarded")
	DirAccess.make_dir_recursive_absolute(DIR)
	var names: Array[String] = []
	for file: String in DirAccess.get_files_at(DIR):
		if file.get_extension() == "json":
			names.append(file)
	names.sort_custom(func(a: String, b: String) -> bool: return _stamp(a) < _stamp(b))
	while names.size() >= KEEP:
		var old: String = names.pop_front()
		@warning_ignore("return_value_discarded")
		DirAccess.remove_absolute(DIR.path_join(old))
	return DIR.path_join("%s-%d.json" % [mode, int(Time.get_unix_time_from_system())])


static func _stamp(file: String) -> int:
	return file.get_basename().get_slice("-", 1).to_int()
