class_name RoamFight
extends RefCounted
## Night n40 roam's switch: `--roam-fight=on`, or the night's umbrella `--n40=on`; an explicit
## `--roam-fight=off` wins over the umbrella. On = Rivet on foot in the free-roam city is quest 1's
## fighter (StagePilot: walk, sprint, roll, claw, guard, parry; the stance book under the n39
## night), and police on foot who reach him at wanted 1+ fight him in a pocket (RoamPocket). Off =
## the free roam as on a12aa6fcd (the focus steered at 25 m/s, the tackle as the only touch).
## Tests and dev entries set `override` ("on" / "off"; "" reads the flags).

const FLAG: String = "--roam-fight"
const UMBRELLA: String = "--n40"

static var override: String = ""


static func on() -> bool:
	if override != "":
		return override == "on"
	if LaunchArgs.has(FLAG):
		return LaunchArgs.value(FLAG) != "off"
	return LaunchArgs.on(UMBRELLA)
