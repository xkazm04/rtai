class_name CarsN39
extends RefCounted
## Night n39's car upgrade switch: `--cars-n39=on`, or the night's umbrella `--n39=on`; an explicit
## `--cars-n39=off` wins over the umbrella. Off = the cars exactly as before (handling preset
## `shipped`, no lean, no tyre smoke, no car lights, the fixed camera). Tests and dev entries set
## `override` ("on" / "off"; "" reads the flags).

const FLAG: String = "--cars-n39"
const UMBRELLA: String = "--n39"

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
