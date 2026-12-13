class_name SoulsStreetCars
extends RefCounted
## n39 ghosts, round 4 (owner verdict): the umbrella `--n39=on` parks the gauntlet's street cars
## (`--street-cars`, the w07 row) so Dent's drop has cars to take. An explicit `--street-cars=off`
## wins; `--duel-stack` alone parks none. Called from LaunchArgs.parse beside DuelStack.imply.

const FLAG: String = "--street-cars"
const UMBRELLA: String = "--n39"


static func imply(args: PackedStringArray, values: Dictionary[String, String]) -> void:
	if values.has(FLAG):
		return
	for arg: String in args:
		if arg == UMBRELLA or arg == UMBRELLA + "=on":
			values[FLAG] = "on"
			return
