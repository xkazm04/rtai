class_name CityCarCells
extends RefCounted
## n45 (--free-spot-n45): a car somebody left on the street is as solid as the kerb's own cars. The
## 1 m cells whose middle its hull covers count as a prop (CityResidency.standing), so passers-by
## turn away from it, officers find a way round it, rounds stop at it and Rivet cannot walk into it.
## The vehicles themselves meet it as a car, not as cells: has() tells their world which are its.

## The hull people walk round (half length, half width): KerbDresser blocks as much of a kerb car.
const HALF: Vector2 = Vector2(2.3, 0.9)

var _mine: Dictionary[Vector2i, bool] = {}
var _was: PackedVector2Array = PackedVector2Array()


func has(x: float, y: float) -> bool:
	return _mine.has(Vector2i(floori(x), floori(y)))


## Called every tick; the cells change only when a car came, went or was pushed.
func update(cars: Array[VehicleBody], city: CitySystem) -> void:
	var now: PackedVector2Array = PackedVector2Array()
	for b: VehicleBody in cars:
		now.append_array([b.pos, b.head])
	if now == _was:
		return
	_was = now
	var next: Dictionary[Vector2i, bool] = {}
	for b: VehicleBody in cars:
		for cell: Vector2i in under(b.pos, b.head):
			var c: int = city.sim.cell_at(cell.x + 0.5, cell.y + 0.5)
			if c < SimConst.C_BUILD or _mine.has(cell):
				next[cell] = true
	_mine = next
	var rects: Array[Rect2] = []
	for cell: Vector2i in _mine:
		rects.append(Rect2(cell, Vector2.ONE))
	city.residency.set_standing(rects)


## The cells whose middle lies under a car at `at` heading `head`.
static func under(at: Vector2, head: Vector2) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var r: float = HALF.length()
	for y: int in range(floori(at.y - r), ceili(at.y + r)):
		for x: int in range(floori(at.x - r), ceili(at.x + r)):
			var d: Vector2 = Vector2(x + 0.5, y + 0.5) - at
			if absf(d.dot(head)) <= HALF.x and absf(d.dot(head.orthogonal())) <= HALF.y:
				out.append(Vector2i(x, y))
	return out
