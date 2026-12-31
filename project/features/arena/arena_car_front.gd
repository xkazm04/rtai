class_name ArenaCarFront
extends VehicleFront
## n45 king-behind: the answer to "does somebody stand before this car" in a boss fight, from
## ArenaDepth's order instead of a box round the car's middle.

var depth: ArenaDepth = null


## VehicleStageCards clears the list as it starts a frame: the order is made anew then.
func clear() -> void:
	super.clear()
	depth.order_now()


func blocks(at: Vector2) -> bool:
	var i: int = depth.order.car_at(at)
	return depth.order.low[i] if i >= 0 else super.blocks(at)
