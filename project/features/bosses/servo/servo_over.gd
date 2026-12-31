class_name ServoOver
extends RefCounted
## Servo in the air is drawn over what he flies over (n45 krump-call, render only). A standing prop
## with Rivet behind it is painted once more over the actors (PropOcclusion), and a parked van
## stands in the vehicles band over them: both covered Servo too, also while he flew above them.
## He is no CutRig, so nothing lifted him. On his feet he stays where he was: behind is behind.

## Over PropOcclusion's band, under the effects.
const LIFT_Z: int = PropOcclusion.FRONT_DZ
## How far his drawn body and wings reach from his feet: to each side, up the screen, down (m).
const HALF_M: float = 3.4
const UP_M: float = 4.0
const DOWN_M: float = 2.4
## How far up the screen a prop's or a van's drawing stands over its ground (m).
const PROP_UP_M: float = 2.6


## What his view's z is raised by now; `level` = the rotors' lift (ServoHover).
static func dz(at: Vector2, level: float, walls: ArenaWalls) -> int:
	if level < ServoLegs.AIR or walls == null:
		return 0
	var drawn: Rect2 = Rect2(at - Vector2(HALF_M, UP_M), Vector2(HALF_M * 2.0, UP_M + DOWN_M))
	for b: Rect2 in walls.boxes:
		if drawn.intersects(b.grow_side(SIDE_TOP, PROP_UP_M)):
			return LIFT_Z
	for i: int in walls.moving.size():
		var half: Vector2 = walls.moving.halves[i]
		var b: Rect2 = walls.moving.frames[i] * Rect2(-half, half * 2.0)
		if drawn.intersects(b.grow_side(SIDE_TOP, PROP_UP_M)):
			return LIFT_Z
	return 0
