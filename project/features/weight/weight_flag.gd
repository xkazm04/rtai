class_name WeightFlag
extends RefCounted
## n43 weight (render only): `--weight-n43=on`, or the night's umbrella `--n43=on`. On = bosses
## and street machines carry their limbs from one drawing to the next (PoseCarry).

const FLAG: String = "--weight-n43"

## Tests and the travel lab force it (-1 = read the launch flags).
static var forced: int = -1


static func on() -> bool:
	return forced == 1 if forced >= 0 else LaunchArgs.on(FLAG)
