class_name CarsN40
extends RefCounted
## Night n40's car switch: `--cars-n40=on`, or the night's umbrella `--n40=on`; an explicit
## `--cars-n40=off` wins over the umbrella. Off = the cars exactly as n39 left them. Tests and dev
## entries set `override` ("on" / "off"; "" reads the flags).

const FLAG: String = "--cars-n40"
const UMBRELLA: String = "--n40"

static var override: String = ""
## n45: 0 or 1 while VehicleService steps its cars (VehicleTuning.hold), -1 = ask the flags.
static var held: int = -1


static func on() -> bool:
	if held >= 0:
		return held == 1
	if override != "":
		return override == "on"
	if LaunchArgs.has(FLAG):
		return LaunchArgs.value(FLAG) != "off"
	return LaunchArgs.on(UMBRELLA)
