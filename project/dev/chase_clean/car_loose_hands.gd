class_name CarLooseHands
extends InputSource
## The escape driver's hands up to tick `cut`, then one stick held still (dev, CarLooseProbe): gas
## or reverse, with the wheel left, straight or right.

const NAMES: PackedStringArray = [
	"gas left", "gas", "gas right", "reverse left", "reverse", "reverse right"
]

var driver: CarEscapeDriver = null
var cut: int = -1
var plan: int = 0
## What the driver did with the car at the last tick (x steer, y throttle, in -1..1).
var last: Vector2 = Vector2.ZERO


func _init(p_driver: CarEscapeDriver) -> void:
	driver = p_driver


func sample(tick: int) -> TickInput:
	var out: TickInput = driver.sample(tick)
	if cut >= 0 and tick >= cut:
		var full: int = TickInput.AXIS_MAX
		out = TickInput.new(0, (plan % 3 - 1) * full, -full if plan < 3 else full)
	last = Vector2(out.move_x, -out.move_y) / TickInput.AXIS_MAX
	return out
