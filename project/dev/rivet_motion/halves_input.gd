class_name HalvesInput
extends InputSource
## The course's hands: a heading to run, an aim beside it, one press and an optional sprint.

var actions: PlayerActions
var move: Vector2 = Vector2.ZERO
var aim: Vector2 = Vector2.RIGHT
var press: StringName = &""
var sprint: bool = false


func sample(_tick: int) -> TickInput:
	var bits: int = PlayerCommand.pack_aim(aim, actions, 6.0)
	if press != &"":
		bits |= 1 << actions.bit(press)
	if sprint:
		bits |= 1 << actions.bit(&"sprint")
	var axes: Vector2 = move * TickInput.AXIS_MAX
	return TickInput.new(bits, roundi(axes.x), roundi(axes.y))
