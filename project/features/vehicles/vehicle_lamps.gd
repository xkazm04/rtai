class_name VehicleLamps
extends RefCounted
## Night n39 (render only, under CarsN39.on()): what the service cars cast on the light layer.
## A hunting cruiser, and one parked with its crew out, carries the `siren` strobe on every
## grade (by day too: it is how a hunter is told from the sim's parked police cars). On a lit
## grade (lights.json car_lights.grades: dusk, night) the car Rivet drives and every hunting
## cruiser also carry the `headlight` cone per lamp (car_lights.lamps_m, the cones the sim's
## traffic gets from CityHeadlights), and a car on its fuse the `fire` flicker at its bonnet.
## Held lights move with their car; an add the layer's budget refuses is tried again
## RETRY_FRAMES later; a car that is gone releases its lights.

const TABLE: String = "res://data/tables/lights.json"
const RETRY_FRAMES: int = 30
const HEAD: StringName = &"headlight"
const SIREN: StringName = &"siren"
const FIRE: StringName = &"fire"
const FIRE_AT: Vector2 = Vector2(1.5, 0.0)

var lights: LightLayer = null
var lamps: PackedVector2Array = PackedVector2Array()
var grades: PackedStringArray = PackedStringArray()
## Lights held now (tests and the cost note).
var held: int = 0
## Per car id: its handles (the headlights, then the siren, then the fire; -1 = none).
var _h: Dictionary[int, PackedInt32Array] = {}
var _frame: int = 0
var _retry_at: int = -1


func _init() -> void:
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(TABLE)) != OK or not parser.data is Dictionary:
		return
	var d: Dictionary = parser.data
	var row: Dictionary = d.get("car_lights", {})
	var g: Array = row.get("grades", [])
	grades = PackedStringArray(g)
	var rows: Array = row.get("lamps_m", [])
	for p: Array in rows:
		var x: float = p[0]
		var y: float = p[1]
		@warning_ignore("return_value_discarded")
		lamps.push_back(Vector2(x, y))


## Once a drawn frame: every service car's lights for its state now.
func observe(svc: VehicleService) -> void:
	if lights == null:
		return
	_frame += 1
	var lit: bool = grades.has(String(lights.grade))
	held = 0
	var seen: Dictionary[int, bool] = {}
	for b: VehicleBody in svc.cars:
		seen[b.id] = true
		var want: Vector3i = _wants(svc, b)
		want = want if lit else Vector3i(0, want.y, 0)
		if want == Vector3i.ZERO and not _h.has(b.id):
			continue
		_place(b, want)
	for id: int in _h.keys():
		if not seen.has(id):
			_release(id)


## What `b` casts: (headlights, siren, fire) as 0 / 1.
static func _wants(svc: VehicleService, b: VehicleBody) -> Vector3i:
	if b.state == VehicleBody.State.WRECK:
		return Vector3i.ZERO
	var pu: VehiclePursuit = svc.night.pursuit if svc.night != null else null
	var hunting: bool = pu != null and pu.cursor.has(b.id)
	var crewed: bool = pu != null and pu.crew.parked.has(b.id)
	var head: bool = b == svc.driving or hunting
	var siren: bool = crewed or (hunting and not pu.stalled(b.id))
	return Vector3i(int(head), int(siren), int(b.fire_t >= 0.0))


func _place(b: VehicleBody, want: Vector3i) -> void:
	if not _h.has(b.id):
		var fresh: PackedInt32Array = PackedInt32Array()
		@warning_ignore("return_value_discarded")
		fresh.resize(lamps.size() + 2)
		fresh.fill(-1)
		_h[b.id] = fresh
	var h: PackedInt32Array = _h[b.id]
	var xf: Transform2D = Transform2D(b.head, Vector2(-b.head.y, b.head.x), b.pos)
	var ang: float = b.head.angle()
	for j: int in lamps.size():
		h[j] = _hold(h[j], HEAD, want.x == 1, xf * lamps[j], ang)
	h[lamps.size()] = _hold(h[lamps.size()], SIREN, want.y == 1, b.pos, ang)
	h[lamps.size() + 1] = _hold(h[lamps.size() + 1], FIRE, want.z == 1, xf * FIRE_AT, 0.0)
	_h[b.id] = h


## Holds (adds or moves) a light of `kind` at `at_m`, or releases it; the handle it has after.
func _hold(handle: int, kind: StringName, on: bool, at_m: Vector2, ang: float) -> int:
	if not on:
		if handle >= 0:
			lights.remove(handle)
		return -1
	var px: Vector2 = at_m * SimConst.PX_PER_M
	if handle >= 0:
		lights.move(handle, px, ang)
	elif _frame >= _retry_at:
		handle = lights.add(kind, px, ang, _frame)
		if handle < 0:
			_retry_at = _frame + RETRY_FRAMES
	held += 1 if handle >= 0 else 0
	return handle


func _release(id: int) -> void:
	for handle: int in _h[id]:
		if handle >= 0:
			lights.remove(handle)
	@warning_ignore("return_value_discarded")
	_h.erase(id)
