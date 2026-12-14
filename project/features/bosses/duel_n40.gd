class_name DuelN40
extends RefCounted
## Night n40, the duel lane: `--duel-n40=on`, or the umbrella `--n40=on` unless `--duel-n40=off` is
## named. With both off every boss fights exactly as on main. Read once when a fight binds.

const FLAG: String = "--duel-n40"
const UMBRELLA: String = "--n40"


static func on() -> bool:
	if LaunchArgs.has(FLAG):
		return LaunchArgs.on(FLAG)
	return LaunchArgs.on(UMBRELLA)
