class_name ImpactFlag
extends RefCounted
## n39 impact: is the impact pass on? `--impact=on`, or the night's umbrella `--n39=on` unless
## `--impact=off` says otherwise. Everything under features/fx/impact asks here.

const FLAG: String = "--impact"
const UMBRELLA: String = "--n39"

static var mode: StringName = &""  # tests: &"on" / &"off" overrides the flags


static func on() -> bool:
	if mode != &"":
		return mode == &"on"
	if LaunchArgs.has(FLAG):
		return LaunchArgs.value(FLAG) != "off"
	return LaunchArgs.on(UMBRELLA)


## The director's seam decision (n39 round 2): with the impact pass on, the boss's parry star
## (BossParryFlash, 1.9 m for 16 ticks over his body) is always the small one, so the contact's
## own answer (ImpactFx: the flare, the sparks, the held frame) is what the player sees.
static func small_star() -> bool:
	return on()
