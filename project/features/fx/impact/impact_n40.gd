class_name ImpactN40
extends RefCounted
## n40 impact: is tonight's hits-and-deaths pass on? `--impact-n40=on`, or the night's umbrella
## `--n40=on` unless `--impact-n40=off` says otherwise. View only: nothing here is read by the sim.

const FLAG: String = "--impact-n40"
const UMBRELLA: String = "--n40"

static var mode: StringName = &""  # tests: &"on" / &"off" overrides the flags


static func on() -> bool:
	if mode != &"":
		return mode == &"on"
	if LaunchArgs.has(FLAG):
		return LaunchArgs.value(FLAG) != "off"
	return LaunchArgs.on(UMBRELLA)
