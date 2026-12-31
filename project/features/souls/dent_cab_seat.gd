class_name DentCabSeat
extends Node
## n45 who-nearer (render only): the soul at a car's wheel is painted with his car. DentCabView hung
## in the effects over everybody, so he lay over a boss who stands before the car. Here he hangs
## among the stage's car cards, after them, on the layer his own car has this frame: over the actors
## or, with somebody before it, under them.

## After the bodies' orders (WhoNearer, 102) have put the low cars where they belong.
const LAST: int = 103

var cab: DentCabView = null
var _layer: Node = null
var _cars: VehicleStageCards = null


## Seats `p_cab` among the cars on the actor `layer`; he stays where he is while there are none.
static func attach(p_cab: DentCabView, layer: Node) -> void:
	var seat: DentCabSeat = DentCabSeat.new()
	seat.cab = p_cab
	seat._layer = layer
	seat.process_priority = LAST
	layer.add_child.call_deferred(seat)


func _process(_delta: float) -> void:
	if not is_instance_valid(cab):
		queue_free()
		return
	if not is_instance_valid(_cars):
		_find()
	if _cars != null and cab.visible:
		var card: CanvasItem = _cars.cards.under if _low() else (_cars.cards as CanvasItem)
		cab.z_index = RigDepthSort.eff_z(card)


func _find() -> void:
	_cars = null
	for c: Node in _layer.get_children():
		var cars: VehicleStageCards = c as VehicleStageCards
		if cars != null and cars.cards.under.get_parent() != null:
			_cars = cars
			cab.reparent(cars, false)  # both spaces are the sim's px
			cab.z_as_relative = false


## Is his car under the actors now? Asked where its card was put.
func _low() -> bool:
	return _cars.cards.front.blocks(cab.at_m)
