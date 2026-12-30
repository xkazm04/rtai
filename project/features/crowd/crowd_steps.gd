class_name CrowdSteps
extends RefCounted
## A startled passer-by keeps his legs going (n45, `--bystander-steps-n45`). The sim already runs
## him while the view ducks him (CrowdReact's cower): the tuck stopped the gait, so his whole-figure
## card slid on one walk cell for as long as the duck lasted.

const FLAG: String = "--bystander-steps-n45"

## The switch, read once (asked per rig per tick); -1 = not yet.
static var _on: int = -1


static func on() -> bool:
	if _on < 0:
		_on = 1 if LaunchArgs.on(FLAG) else 0
	return _on == 1


## Tests only: the switch as given, or -1 to read the launch again.
static func force(value: int) -> void:
	_on = value


## True when `rig`'s gait must run on although its knees are drawn up.
static func keeps_step(rig: CutRig) -> bool:
	if rig.dead or rig.speed_now <= StreetWalkerCards.MOVING or rig.plan.art_dir != "ped":
		return false
	return on() and StreetWalkerCards.hides_parts(rig)
