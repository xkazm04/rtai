class_name ControlsReplay
extends RefCounted
## Player input is decoded with the bindings and initial wheel selection used at recording.
## The first replay format omitted both fields and its player always used legacy controls.


static func bind(loop: SimLoop, actions: PlayerActions) -> void:
	var controls: Dictionary = {"mode": "wheel" if actions.wheel else "legacy"}
	if actions.wheel and ControlsMode.start_drawn():
		controls["wheel_start"] = "drawn"
	var options: Dictionary = {"controls": controls}
	var flags: Array[String] = ReplayLog.launch_flags()
	if not flags.is_empty():
		options["flags"] = flags
	loop.set_record_options(options)


## A scripted pilot can attach
## after recording has begun, before it supplies its first input.
static func record_cadence(loop: SimLoop, old: bool) -> void:
	var current: Dictionary = loop.get_meta(&"record_options")
	var options: Dictionary = current.duplicate()
	var flags: Array[String] = []
	for flag: String in options.get("flags", []):
		if flag.get_slice("=", 0) != "--gun-cadence":
			flags.append(flag)
	flags.append("--gun-cadence=old" if old else "--gun-cadence=new")
	flags.sort()
	options["flags"] = flags
	loop.set_record_options(options)


static func old_cadence(log: ReplayLog) -> bool:
	var options: Dictionary = log.get_meta(&"record_options", {})
	return "--gun-cadence=new" not in options.get("flags", [])


## Apply the tape's options before constructing the replay world. A CLI replay exits afterwards.
## In-process scenarios restore LaunchArgs when their verification finishes.
static func load_for_playback(path: String) -> ReplayLog:
	var log: ReplayLog = ReplayLog.load_file(path)
	if log == null:
		return null
	var header: Dictionary = log.get_meta(&"record_options", {})
	var recorded: Variant = header.get("controls", {})
	if not recorded is Dictionary:
		Log.error("replay", "invalid recorded controls in %s" % path)
		return null
	var controls: Dictionary = recorded
	var mode: String = str(controls.get("mode", "legacy"))
	var start: String = str(controls.get("wheel_start", "hands"))
	if mode not in ["wheel", "legacy"] or start not in ["hands", "drawn"]:
		Log.error("replay", "invalid recorded controls in %s" % path)
		return null
	if not ReplayFlags.restore(header, ["--controls=" + mode, "--wheel-start=" + start]):
		Log.error("replay", "invalid recorded simulation flag in %s" % path)
		return null
	return log
