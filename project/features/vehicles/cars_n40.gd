class_name CarsN40
extends RefCounted
## Night n40's car switch: `--cars-n40=on`, or the night's umbrella `--n40=on`; an explicit
## `--cars-n40=off` wins over the umbrella. Off = the cars exactly as n39 left them. Tests and dev
## entries set `override` ("on" / "off"; "" reads the flags).

const FLAG: String = "--cars-n40"
const UMBRELLA: String = "--n40"

static var override: String = ""


static func on() -> bool:
	if override != "":
		return override == "on"
	if LaunchArgs.has(FLAG):
		return LaunchArgs.value(FLAG) != "off"
	return LaunchArgs.on(UMBRELLA)
