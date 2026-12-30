class_name DoctorBrawl
extends InputSource
## Rivet's hands in a fight scene with nobody at them: he runs, turning through all eight ways,
## and claws on the run. So his two halves are drawn, and the chain's third blow (the slam, which
## raises the claw) comes round in every facing.

const FIRST_TICK: int = 90
const LEG_TICKS: int = 75
const PRESS_EVERY: int = 14
const WAYS: Array[Vector2i] = [
	Vector2i(1, 0),
	Vector2i(-1, 0),
	Vector2i(0, 1),
	Vector2i(0, -1),
	Vector2i(1, 1),
	Vector2i(-1, -1),
	Vector2i(1, -1),
	Vector2i(-1, 1),
]

var _strike: int = 0


## `strike` is the melee action's bit.
func _init(strike: int) -> void:
	_strike = strike


func sample(tick: int) -> TickInput:
	if tick < FIRST_TICK:
		return TickInput.new()
	@warning_ignore("integer_division")
	var way: Vector2i = WAYS[(tick / LEG_TICKS) % WAYS.size()] * TickInput.AXIS_MAX
	var buttons: int = 1 << _strike if tick % PRESS_EVERY < 2 else 0
	return TickInput.new(buttons, way.x, way.y)
