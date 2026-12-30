class_name SpellEyes
extends RefCounted
## n45 city-spell (dev): looks at the city sim's cars and people in the picture round Rivet every
## EVERY ticks and names each fault (SpellFaults). Cars are their drawn boxes. People: SpellPeople.

const EVERY: int = 6
const DT: float = EVERY * SimClock.TICK_DT
const VIEW: Vector2 = Vector2(20.0, 11.5)  # half the picture (m) at 1280 x 720
const REACH_M: float = 34.0
const TOUCH_M: float = 0.05
const DEEP_M: float = 0.3
const STILL: float = 0.3
const ASKEW_DEG: float = 15.0
const ASKEW_S: float = 3.0
const STAND_S: float = 10.0
const JUMP_M: float = 3.0
const SPIN_DEG: float = 60.0
const SPIN_LOOKS: int = 15
const HALF: Array[Vector2] = [
	Vector2(2.45, 1.075),
	Vector2(2.35, 1.05),
	Vector2(2.45, 1.075),
	Vector2(2.55, 1.075),
	Vector2(2.9, 1.35),
	Vector2(2.85, 1.2),
	Vector2(2.9, 1.35),
	Vector2(2.45, 1.075),
	Vector2(2.8, 1.125),
	Vector2(1.0, 0.375),
]

var faults: SpellFaults = SpellFaults.new()
var people: SpellPeople = SpellPeople.new(faults)
var car_s: float = 0.0
var metres: float = 0.0
var still_s: float = 0.0
var longest_s: float = 0.0
var _city: CitySystem
var _world: World
var _trail: Dictionary[int, PackedVector4Array] = {}
var _still: Dictionary[int, float] = {}
var _kerb: Array[PackedFloat64Array] = []


func _init(city: CitySystem, world: World) -> void:
	_city = city
	_world = world


## Cars of the sim within `reach` of `at`: [slot, x, y, heading x, y, speed, half length, half
## width, direction].
static func cars_of(city: CitySystem, at: Vector2, reach: float) -> Array[PackedFloat64Array]:
	var out: Array[PackedFloat64Array] = []
	var s: PackedFloat64Array = city.sim.snapshot()
	var arts: PackedByteArray = city.sim.get_variants()
	for k: int in range(0, s.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if s[k] >= SimConst.SNAP_PROJ_BASE:
			break
		if int(s[k + 1]) != SimConst.K_CAR and int(s[k + 1]) != SimConst.K_PCAR:
			continue
		if Vector2(s[k + 4], s[k + 5]).distance_to(at) > reach:
			continue
		var h: Vector2 = HALF[arts[int(s[k])]]
		out.append(
			PackedFloat64Array(
				[s[k], s[k + 4], s[k + 5], s[k + 6], s[k + 7], s[k + 8], h.x, h.y, s[k + 12]]
			)
		)
	return out


func see(tick: int) -> void:
	faults.now = tick * SimClock.TICK_DT
	if tick % 60 == 0:
		_kerb = _kerb_cars()
	var cars: Array[PackedFloat64Array] = cars_of(_city, _city.focus, REACH_M)
	var there: Array[PackedFloat64Array] = _kerb.duplicate()
	for b: VehicleBody in _world.vehicles.cars:
		var h: Vector2 = HALF[b.art]
		there.append(
			PackedFloat64Array([-b.id, b.pos.x, b.pos.y, b.head.x, b.head.y, 0.0, h.x, h.y, -1.0])
		)
	for a: int in cars.size():
		_pairs(cars, a, there)
		if in_view(at_of(cars[a])):
			_alone(cars[a], cars, there)
	_comings(cars)
	people.see(_city, cars)
	faults.end()


static func at_of(r: PackedFloat64Array) -> Vector2:
	return Vector2(r[1], r[2])


func in_view(at: Vector2) -> bool:
	return absf(at.x - _city.focus.x) < VIEW.x and absf(at.y - _city.focus.y) < VIEW.y


func _pairs(cars: Array[PackedFloat64Array], a: int, there: Array[PackedFloat64Array]) -> void:
	for r: PackedFloat64Array in cars.slice(a + 1) + there:
		if not in_view(at_of(cars[a])) and not in_view(at_of(r)):
			continue
		if at_of(r).distance_to(at_of(cars[a])) > 7.0:
			continue
		var who: String = "%d:%d" % [int(cars[a][0]), int(r[0])]
		var deep: float = TrafficOverlapTally.depth(cars[a], r)
		if deep > TOUCH_M:
			faults.see("touch", who, at_of(cars[a]), 0.0, _note(cars[a], r, deep))
		if deep > DEEP_M:
			faults.see("car_in_car", who, at_of(cars[a]), 0.0, _note(cars[a], r, deep))
		if _face(cars[a], r):
			faults.see("standoff", who, at_of(cars[a]), STAND_S, _note(cars[a], r, deep))


static func _note(a: PackedFloat64Array, b: PackedFloat64Array, deep: float) -> String:
	var way: String = "%.1f,%.1f h %.2f,%.2f v %.1f"
	var one: String = way % [a[1], a[2], a[3], a[4], a[5]]
	return "%.2f: %s | %s" % [deep, one, way % [b[1], b[2], b[3], b[4], b[5]]]


## Both stand, each before the other's nose.
static func _face(a: PackedFloat64Array, b: PackedFloat64Array) -> bool:
	if b[8] < 0.0 or a[5] > STILL or b[5] > STILL:
		return false
	var d: Vector2 = at_of(b) - at_of(a)
	var ha: Vector2 = Vector2(a[3], a[4])
	var hb: Vector2 = Vector2(b[3], b[4])
	var a_sees: bool = d.dot(ha) > 0.0 and d.dot(ha) < 12.0 and absf(d.cross(ha)) < 2.2
	return a_sees and d.dot(hb) < 0.0 and absf(d.cross(hb)) < 2.2


func _alone(
	r: PackedFloat64Array, cars: Array[PackedFloat64Array], there: Array[PackedFloat64Array]
) -> void:
	var who: String = str(int(r[0]))
	car_s += DT
	metres += r[5] * DT
	var off: float = rad_to_deg(asin(clampf(minf(absf(r[3]), absf(r[4])), 0.0, 1.0)))
	if r[5] < 0.5 and off > ASKEW_DEG:
		faults.see("askew", who, at_of(r), ASKEW_S, "h %.2f,%.2f" % [r[3], r[4]])
	if r[5] < STILL:
		still_s += DT
		_still[int(r[0])] = _still.get(int(r[0]), 0.0) + DT
		longest_s = maxf(longest_s, _still[int(r[0])])
		faults.see("stands", who, at_of(r), STAND_S, _why(r, cars, there))
	else:
		_still[int(r[0])] = 0.0
	var wall: String = _wall(r)
	if wall != "":
		faults.see("car_in_wall", who, at_of(r), 0.2, wall)


## Who stands before a car that stands.
func _why(
	r: PackedFloat64Array, cars: Array[PackedFloat64Array], there: Array[PackedFloat64Array]
) -> String:
	var h: Vector2 = Vector2(r[3], r[4])
	for o: PackedFloat64Array in cars + there:
		var d: Vector2 = at_of(o) - at_of(r)
		if d.dot(h) > 0.5 and d.dot(h) < 10.0 and absf(d.cross(h)) < 2.0:
			return "behind %d v %.1f h %.2f,%.2f" % [int(o[0]), o[5], o[3], o[4]]
	for m: float in [4.0, 8.0, 12.0, 16.0]:
		var p: Vector2 = at_of(r) + h * m
		if _city.sim.tile_at(p.x, p.y) == SimConst.T_INTER:
			return "junction %.0f m on" % m
	return "nothing before it"


## A corner or side of the box, 0.35 m in, on a building or a prop that is not a car's ground.
func _wall(r: PackedFloat64Array) -> String:
	var f: Vector2 = Vector2(r[3], r[4]) * (r[6] - 0.35)
	var s: Vector2 = Vector2(-r[4], r[3]) * (r[7] - 0.35)
	for p: Vector2 in [f + s, f - s, -f + s, -f - s, s, -s]:
		var at: Vector2 = at_of(r) + p
		var c: int = _city.sim.cell_at(at.x, at.y)
		if c == SimConst.C_BUILD or c == SimConst.C_PROP:
			return "cell %d at %.1f,%.1f h %.2f,%.2f v %.1f" % [c, at.x, at.y, r[3], r[4], r[5]]
	return ""


## Cars that are suddenly there or gone in the picture, and one that turns on the spot.
func _comings(cars: Array[PackedFloat64Array]) -> void:
	var live: Dictionary[int, bool] = {}
	for r: PackedFloat64Array in cars:
		var slot: int = int(r[0])
		live[slot] = true
		var old: PackedVector4Array = _trail.get(slot, PackedVector4Array())
		var at: Vector2 = at_of(r)
		if old.is_empty() or Vector2(old[-1].x, old[-1].y).distance_to(at) > JUMP_M:
			if faults.now > 0.5 and in_view(at):
				faults.see("comes", "car%d" % slot, at, 0.0, "")
			old = PackedVector4Array()
		@warning_ignore("return_value_discarded")
		old.append(Vector4(r[1], r[2], r[3], r[4]))
		if old.size() > SPIN_LOOKS:
			old = old.slice(1)
			_spin(slot, old)
		_trail[slot] = old
	for slot: int in _trail.keys():
		if live.has(slot):
			continue
		var last: Vector2 = Vector2(_trail[slot][-1].x, _trail[slot][-1].y)
		if in_view(last) and last.distance_to(_city.focus) < REACH_M - 4.0:
			faults.see("goes", "car%d" % slot, last, 0.0, "")
		@warning_ignore("return_value_discarded")
		_trail.erase(slot)


func _spin(slot: int, old: PackedVector4Array) -> void:
	var way: float = 0.0
	for k: int in range(1, old.size()):
		way += Vector2(old[k].x, old[k].y).distance_to(Vector2(old[k - 1].x, old[k - 1].y))
	var from: Vector2 = Vector2(old[0].z, old[0].w)
	var by: float = rad_to_deg(absf(from.angle_to(Vector2(old[-1].z, old[-1].w))))
	var at: Vector2 = Vector2(old[-1].x, old[-1].y)
	if by > SPIN_DEG and way < 2.5 and in_view(at):
		faults.see("spin", str(slot), at, 0.0, "%.0f deg over %.1f m" % [by, way])


func _kerb_cars() -> Array[PackedFloat64Array]:
	var out: Array[PackedFloat64Array] = []
	for key: Vector2i in _city.residency.resident_keys():
		var c: CityChunk = _city.residency.chunk_at(key)
		for k: int in c.command_count():
			var o: int = k * CityChunk.XF_STRIDE
			if VehicleParked.row(c.tex[k]) < 0 or c.xf[o + 3] > 0.5:
				continue
			var at: Vector2 = Vector2(c.xf[o], c.xf[o + 1])
			if at.distance_to(_city.focus) > REACH_M + 10.0:
				continue
			var h: Vector2 = HALF[VehicleParked.row(c.tex[k])]
			var way: Vector2 = Vector2.from_angle(c.xf[o + 2])
			out.append(
				PackedFloat64Array([1000 + k, at.x, at.y, way.x, way.y, 0.0, h.x, h.y, -1.0])
			)
	return out


func to_dict() -> Dictionary:
	var out: Dictionary = faults.to_dict()
	out["cars_seen"] = snappedf(car_s, 0.1)
	out["mps"] = snappedf(metres / maxf(car_s, 0.001), 0.01)
	out["still_share"] = snappedf(still_s / maxf(car_s, 0.001), 0.001)
	out["longest_still_s"] = snappedf(longest_s, 0.1)
	out["people_seen_s"] = snappedf(people.seen_s, 0.1)
	return out
