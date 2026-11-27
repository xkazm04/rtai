class_name ReplayFlags
extends RefCounted
## The launch options that a SIM-05 input tape needs when reconstructing its world.
## Controls and seed already have header fields. Bot decisions are on the input tape.

const SIM_FLAGS: PackedStringArray = [
	"--bikes",
	"--car-doors",
	"--cover",
	"--enemy-brain",
	"--foe-cover",
	"--foe-fire",
	"--foe-gun-damage",
	"--foe-moves",
	"--foe-shooters",
	"--hit-shove",
	"--kill-feed",
	"--melee-sweep",
	"--no-cover",
	"--no-vault",
	"--ohm-bolt-delay",
	"--plasma-wide",
	"--quest-blade",
	"--quest-guns",
	"--shard-pop",
	"--sim-police",
	"--traffic-yields",
	"--vault",
]


static func _argument(flag: String) -> String:
	var value: String = LaunchArgs.value(flag)
	return flag if value.is_empty() else flag + "=" + value


static func capture() -> Array[String]:
	var flags: Array[String] = []
	for flag: String in SIM_FLAGS:
		if LaunchArgs.has(flag):
			flags.append(_argument(flag))
	return flags


## A present flags header describes the entire set, including switches left at their defaults.
## A tape without that field keeps the CLI's sim options and the caller's existing statics.
static func restore(header: Dictionary, controls: PackedStringArray) -> bool:
	var has_flags: bool = header.has("flags")
	var saved: Array = header.get("flags", [])
	var flags: PackedStringArray = PackedStringArray(saved)
	for arg: String in flags:
		if not SIM_FLAGS.has(arg.get_slice("=", 0)):
			return false
	if has_flags and flags != PackedStringArray(capture()):
		Log.info("replay", "recorded flags win: %s" % str(flags))
	var args: PackedStringArray = LaunchArgs.unknown()
	for flag: String in LaunchArgs.KNOWN_FLAGS:
		if LaunchArgs.has(flag) and not (has_flags and SIM_FLAGS.has(flag)):
			@warning_ignore("return_value_discarded")
			args.append(_argument(flag))
	LaunchArgs.parse(args + controls + flags)
	if has_flags:
		_apply_statics(flags)
	return true


static func _apply_statics(flags: PackedStringArray) -> void:
	MeleeHit.sweep = not flags.has("--melee-sweep=off")
	MeleeHit.plasma_wide = flags.has("--plasma-wide")
	# Quest1Game.boot reads these before it opens the replay.
	StagePolice.sim_police = LaunchArgs.has("--sim-police")
	Quest1Session.table_guns = LaunchArgs.value("--quest-guns") != "off"
	Quest1Session.blade = Quest1Game.blade_of(LaunchArgs.value("--quest-blade"))
