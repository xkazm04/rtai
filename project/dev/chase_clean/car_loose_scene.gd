class_name CarLooseScene
extends RefCounted
## What a stuck car stands in, for CarLooseProbe's list: the cars near it and the solid cells.

const NEAR_M: float = 6.0

@warning_ignore_start("return_value_discarded")


## Where he stands and what stands round him.
static func about(chase: CarChase, car: VehicleBody) -> Dictionary:
	var out: Dictionary = {"at": "%.2f,%.2f" % [car.pos.x, car.pos.y]}
	out["head"] = "%.2f,%.2f" % [car.head.x, car.head.y]
	var round_him: PackedStringArray = []
	for b: VehicleBody in chase.cars.cars:
		if b != car and b.pos.distance_to(car.pos) < NEAR_M:
			var hunts: bool = chase.cars.night.pursuit.cursor.has(b.id)
			var name_of: String = "hunter" if hunts else "own"
			round_him.append(_said(name_of, b.pos, b.head, b.speed(), car))
	var recs: PackedFloat64Array = chase.cars.world.cars_near(car.pos, NEAR_M)
	for r: int in range(0, recs.size(), VehicleWorld.CAR_STRIDE):
		var name_of: String = "police" if recs[r + 1] > 0.5 else "traffic"
		var at: Vector2 = Vector2(recs[r + 2], recs[r + 3])
		var head: Vector2 = Vector2(recs[r + 4], recs[r + 5])
		round_him.append(_said(name_of, at, head, recs[r + 6], car))
	out["near"] = round_him
	out["cells"] = _cells(chase, car)
	return out


static func _said(what: String, at: Vector2, head: Vector2, v: float, car: VehicleBody) -> String:
	var d: Vector2 = at - car.pos
	var here: Vector2 = Vector2(d.dot(car.head), d.cross(car.head) * -1.0)
	var turn: float = rad_to_deg(car.head.angle_to(head))
	return "%s ahead %.1f right %.1f turned %.0f v %.1f" % [what, here.x, here.y, turn, v]


## The cells round him, 13 x 13 with him in the middle: `#` house, `P` prop or kerb car, `o` his
## hull's ground, `*` his hull on something solid.
static func _cells(chase: CarChase, car: VehicleBody) -> PackedStringArray:
	var out: PackedStringArray = []
	var under: Array[Vector2i] = CityCarCells.under(car.pos, car.head)
	var mid: Vector2i = Vector2i(car.pos.floor())
	for y: int in range(mid.y - 6, mid.y + 7):
		var row: String = ""
		for x: int in range(mid.x - 6, mid.x + 7):
			var solid: bool = chase.cars.world.solid(x + 0.5, y + 0.5)
			var code: int = chase.city.sim.cell_at(x + 0.5, y + 0.5)
			var sign_of: String = "." if not solid else ("P" if code == SimConst.C_PROP else "#")
			if under.has(Vector2i(x, y)):
				sign_of = "*" if solid else "o"
			row += sign_of
		out.append(row)
	return out
