class_name BossPoseFlag
extends RefCounted
## n39 bossart (render only): `--boss-poses=on`, or the night's umbrella `--n39=on` unless
## `--boss-poses=off` says otherwise. On = every boss blow has its own anticipation, strike and
## recovery pose on the boss's body, and a staggered or parried boss reels; off = the n38 poses.

const FLAG: String = "--boss-poses"
const UMBRELLA: String = "--n39"

## Tests and the pose meter force it (-1 = read the launch flags).
static var forced: int = -1


static func on() -> bool:
	if forced >= 0:
		return forced == 1
	if LaunchArgs.on(FLAG):
		return true
	var off: bool = LaunchArgs.value(FLAG) == "off" or LaunchArgs.value(UMBRELLA) == "off"
	if BossArtN40.on() and not off:
		return true  # n40: the n40 looks build on these rows (an explicit off still wins)
	return LaunchArgs.on(UMBRELLA) and LaunchArgs.value(FLAG) != "off"
