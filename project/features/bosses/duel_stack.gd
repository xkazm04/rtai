class_name DuelStack
extends RefCounted
## n39 unify: one switch for the whole boss duel. `--duel-stack=on`, or the umbrella `--n39=on`
## unless `--duel-stack=off`, implies the boss's side everywhere (the brain, the tracking, the
## defence economy: none of them acts outside a boss fight) and Rivet's side (the duel kit, the
## timed parry) in the boss arena only (`--boss=<id>`), because those change every street fight
## too. A flag named on the command line keeps its own value. Under the stack each concern has
## one owner per boss (BossDuelRow, boss_duel.json). Round 4 (the owner's verdict): the umbrella
## alone also turns the stance book on everywhere (UMBRELLA_SIDE), so the street has timed
## parries, breaks and finishers under `--n39=on`; an explicit `--stance=off` still wins.

const FLAG: String = "--duel-stack"
const UMBRELLA: String = "--n39"
const BOSS_ARG: String = "--boss"
const BOSS_SIDE: Array[String] = ["--boss-brain", "--boss-track", "--defence-pays"]
const RIVET_SIDE: Array[String] = ["--duel-kit", "--stance"]
## What `--n39=on` implies by itself, in the street too, with or without the stack.
const UMBRELLA_SIDE: Array[String] = ["--stance"]


## The stack is live for this run.
static func on() -> bool:
	return LaunchArgs.on(FLAG)


## The args ask for the stack: the flag itself, or the umbrella without an explicit off.
static func wanted(args: PackedStringArray) -> bool:
	var own: String = _arg(args, FLAG)
	if own != "":
		return own != "off"
	return _arg(args, UMBRELLA) == "on"


## Rivet's side of the stack: the stack in a boss arena.
static func rivet_side(args: PackedStringArray) -> bool:
	return wanted(args) and _arg(args, BOSS_ARG) != ""


## LaunchArgs.parse, after the args are read: the flags the stack implies, each only when the
## command line did not name it.
static func imply(args: PackedStringArray, values: Dictionary[String, String]) -> void:
	var flags: Array[String] = []
	if _arg(args, UMBRELLA) == "on":
		flags.append_array(UMBRELLA_SIDE)
	if wanted(args):
		flags.append(FLAG)
		flags.append_array(BOSS_SIDE)
		if rivet_side(args):
			flags.append_array(RIVET_SIDE)
	for flag: String in flags:
		if not values.has(flag):
			values[flag] = "on"


## "" when `flag` is absent, "on" for the bare flag, else its value.
static func _arg(args: PackedStringArray, flag: String) -> String:
	for arg: String in args:
		if arg == flag:
			return "on"
		if arg.begins_with(flag + "="):
			return arg.substr(flag.length() + 1)
	return ""
