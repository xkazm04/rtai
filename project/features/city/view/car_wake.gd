class_name CarWake
extends Node
## n39 gfx round 2 (--look-n39 under --sky-n39=rain): the ground's answer to a car in the rain.
## The rear tyres of the car Rivet drives push the water aside: their last few metres of track
## go to the street wear pass as two fading point rows (StreetWear.set_wake), which prints them
## as dry-brushed pale lines on the wet road, under everything. A point is laid every STEP_M the
## axle travels above MIN_SPEED and lives LIFE frames (ages count drawn frames, as the vehicles
## lane's tyre smoke does: nothing here reads a frame delta). Dry sky or look off: not made.

const STEP_M: float = 0.7
const MIN_SPEED: float = 3.0
const LIFE: int = 110
## The rear axle behind the body's centre and the half track width (m).
const AXLE_M: float = 1.4
const HALF_TRACK_M: float = 0.75

var service: VehicleService = null
var left: PackedVector2Array = PackedVector2Array()
var right: PackedVector2Array = PackedVector2Array()
var born: PackedInt32Array = PackedInt32Array()
var frame: int = 0


## Made under `parent` for `svc`; null unless the look is on and it rains.
static func attach(parent: Node, svc: VehicleService) -> CarWake:
	if not LookN39.on() or not SkyN39.raining() or svc == null:
		return null
	var w: CarWake = CarWake.new()
	w.service = svc
	parent.add_child(w)
	return w


func _process(_delta: float) -> void:
	step(service.driving)
	if StreetWear.live != null:
		var rows: Array[PackedVector4Array] = rows_now()
		StreetWear.live.set_wake(rows[0], rows[1])


## One drawn frame: ages the track, lays a point when `car` (null = on foot) has moved on.
func step(car: VehicleBody) -> void:
	frame += 1
	while not born.is_empty() and frame - born[0] >= LIFE:
		left.remove_at(0)
		right.remove_at(0)
		born.remove_at(0)
	if car == null or car.vel.length() < MIN_SPEED:
		return
	var axle: Vector2 = car.pos - car.head * AXLE_M
	var side: Vector2 = car.head.orthogonal() * HALF_TRACK_M
	if not left.is_empty() and (axle + side).distance_to(left[left.size() - 1]) < STEP_M:
		return
	if left.size() >= StreetWear.WAKE_MAX:
		left.remove_at(0)
		right.remove_at(0)
		born.remove_at(0)
	@warning_ignore("return_value_discarded")
	left.append(axle + side)
	@warning_ignore("return_value_discarded")
	right.append(axle - side)
	@warning_ignore("return_value_discarded")
	born.append(frame)


## The two tracks as shader rows (x m, y m, fade, 0): fade runs 1 (just laid) to 0 (LIFE old).
func rows_now() -> Array[PackedVector4Array]:
	var l: PackedVector4Array = PackedVector4Array()
	var r: PackedVector4Array = PackedVector4Array()
	for i: int in left.size():
		var fade: float = 1.0 - float(frame - born[i]) / float(LIFE)
		@warning_ignore("return_value_discarded")
		l.append(Vector4(left[i].x, left[i].y, fade, 0.0))
		@warning_ignore("return_value_discarded")
		r.append(Vector4(right[i].x, right[i].y, fade, 0.0))
	return [l, r]
