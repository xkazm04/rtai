class_name KrumpEject
extends RefCounted
## The eject between Krump's two fights, as the view shows it (render only): the suit shudders
## through the transition, then the general flies from the cockpit over its back to the floor.

## Frames the general flies from the cockpit to the floor, and the arc's height (m).
const FRAMES: int = 26
const UP_M: float = 4.5


## The transition into the last stand is running.
static func running(f: BossFight) -> bool:
	return f.state == BossFight.State.TRANSITION and f.phase == f.spec.phases.size() - 2


## The suit's body, shaken sideways for the frame (a copy: the view never moves the sim's body).
static func shaken(f: BossFight) -> Fighter:
	var b: Fighter = f.body
	var copy: Fighter = Fighter.make(Fighter.Kind.BOSS, b.id, b.pos, b.hp)
	copy.radius_m = b.radius_m
	copy.facing = b.facing
	copy.pos.x += 0.12 * (1.0 if f.now() % 6 < 3 else -1.0)
	return copy


## `frames` after he ejected: where he is drawn against where he will land (m; zero once down).
static func lift(f: BossFight, m: KrumpMoves, frames: int) -> Vector2:
	if frames < 0 or frames >= FRAMES:
		return Vector2.ZERO
	var k: float = float(frames) / float(FRAMES)
	var back: Vector2 = (m.wreck_at - f.body.pos) * (1.0 - k)
	return back + Vector2(0.0, -UP_M * (1.0 - k * k))
