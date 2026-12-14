class_name BossArtN40
extends RefCounted
## n40 bossart (render only): `--bossart-n40=on`, or the night's umbrella `--n40=on` unless
## `--bossart-n40=off` says otherwise. On = the n40 boss looks: Kronk's legs pose with the duel
## (planted, stomp, buckled, lunge), and a boss shows a pulled blow and his brace on his body.

const FLAG: String = "--bossart-n40"
const UMBRELLA: String = "--n40"

## Tests and the pose meter force it (-1 = read the launch flags).
static var forced: int = -1


static func on() -> bool:
	if forced >= 0:
		return forced == 1
	if LaunchArgs.on(FLAG):
		return true
	return LaunchArgs.on(UMBRELLA) and LaunchArgs.value(FLAG) != "off"
