class_name ContactFloor
extends Node2D
## A one-metre grid behind the actors, plus the same obstacle bounds the motor receives.

var _walls: Array[Rect2] = []
var _cars: VehicleCards
var _origin: Vector2


func setup(route: ContactRoute, stations: Array[Vector2]) -> void:
	z_index = -4095
	_origin = stations[0]
	_walls.clear()
	if route.car and VehicleCards.atlas() != null:
		_cars = VehicleCards.new()
		add_child(_cars)
		add_child(_cars.under)
		_cars.begin(VehicleCards.atlas())
	for i: int in stations.size() - 1:
		for box: Rect2 in route.solids:
			_walls.append(Rect2(box.position + stations[i], box.size))
			if _cars != null:
				_cars.put(0, stations[i], Vector2.RIGHT, Color.WHITE)
	if _cars != null:
		_cars.finish()
	queue_redraw()


func _draw() -> void:
	var unit: float = SimConst.PX_PER_M
	for i: int in range(-48, 48):
		var weight: float = 0.18 if i % 5 == 0 else 0.08
		var colour: Color = Color(CastPlate.INK, weight)
		var x: Vector2 = (_origin + Vector2.RIGHT * i) * unit
		var y: Vector2 = (_origin + Vector2.DOWN * i) * unit
		var long: Vector2 = Vector2.ONE * 60 * unit
		draw_line(x - Vector2.DOWN * long, x + Vector2.DOWN * long, colour, 2.0)
		draw_line(y - Vector2.RIGHT * long, y + Vector2.RIGHT * long, colour, 2.0)
	for box: Rect2 in _walls:
		var bounds: Rect2 = Rect2(box.position * unit, box.size * unit)
		draw_rect(bounds, Color(CastPlate.INK, 0.5))
		draw_rect(bounds, CastPlate.INK, false, 2.0)
