class_name MendWatch
extends RefCounted
## Shared by the scenarios that watch the mends of run 45 (street_wave, torque_duel): the launch
## they play in, the seeds, and faults put in on purpose. A normal run has neither variable set.
##   GTAI_WATCH_SEEDS=1-10      every seed in one engine, a line each
##   GTAI_WATCH_BREAK=<what>    a mend's switch (`--walk-in-n45`) or a name the scenario knows;
##                              a/b/c plays the seeds with each broken in turn, `none` with nothing

const SEEDS: String = "GTAI_WATCH_SEEDS"
const BREAK: String = "GTAI_WATCH_BREAK"
## A normal launch as it is today, named: a later default changes neither the night nor a mend.
const LAUNCH: String = "--n44=on"

static var _broken: String = ""


static func broken(what: String) -> bool:
	return what == _broken


## `play` (seed -> its faults) on each seed, with `mends` on; "" when no seed has a fault.
static func judge(tag: String, own: Array[int], mends: Array[String], play: Callable) -> String:
	var saved: PackedStringArray = _launch_args()
	var kept: Dictionary = RunMemory.snapshot()
	var said: PackedStringArray = []
	for arm: String in OS.get_environment(BREAK).split("/"):
		_broken = arm
		var red: PackedStringArray = _arm(tag, _seeds(own), mends, play)
		if not red.is_empty():
			@warning_ignore("return_value_discarded")
			said.append(
				(
					"%s%d of %d seeds, %s"
					% [
						"" if arm == "" else arm + " broken: ",
						red.size(),
						_seeds(own).size(),
						red[0]
					]
				)
			)
	_broken = ""
	RunMemory.restore(kept)
	LaunchArgs.parse(saved)
	return " | ".join(said)


static func _arm(
	tag: String, seeds: Array[int], mends: Array[String], play: Callable
) -> PackedStringArray:
	var args: PackedStringArray = [LAUNCH]
	for mend: String in mends:
		@warning_ignore("return_value_discarded")
		args.append(mend + ("=off" if broken(mend) else "=on"))
	LaunchArgs.parse(args)
	var red: PackedStringArray = []
	for seed_value: int in seeds:
		RunMemory.restore({})  # what a boss learned in the fight before
		var faults: PackedStringArray = play.call(seed_value)
		var text: String = "seed %d: %s" % [seed_value, "; ".join(faults)]
		Log.info(tag, "[%s] %s" % [_broken, text if not faults.is_empty() else text + "ok"])
		if not faults.is_empty():
			@warning_ignore("return_value_discarded")
			red.append(text)
	return red


static func _seeds(own: Array[int]) -> Array[int]:
	var ends: PackedStringArray = OS.get_environment(SEEDS).split("-", false)
	var out: Array[int] = own.duplicate()
	if not ends.is_empty():
		out.assign(range(ends[0].to_int(), ends[-1].to_int() + 1))
	return out


static func _launch_args() -> PackedStringArray:
	var out: PackedStringArray = LaunchArgs.unknown()
	for flag: String in LaunchArgs.known():
		if LaunchArgs.has(flag):
			@warning_ignore("return_value_discarded")
			out.append("%s=%s" % [flag, LaunchArgs.value(flag)])
	return out
