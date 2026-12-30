class_name CruiserRoom
extends RefCounted
## n45 (--chase-clean-n45, sim): a police car that comes to a stop has room for itself. The city's
## sim lets a called car look 12 m ahead, and at 17 m/s it needs 16 to stop behind another one: it
## slid into the cruiser that stood there. Here every police car that could soon no longer stop
## short of what stands in its way, or will stand (another police car, braking), gets a point on
## its own line to brake for, as traffic does for the service's cars (set_obstacles). Nobody is
## moved, and a car with a clear road drives as before. Sums, products and a root.

const FLAG: String = "--chase-clean-n45"
## Half a cruiser as it is drawn, with a hand's breadth round it, and the air left between two.
const HALF: Vector2 = Vector2(2.5, 1.15)
const GAP_M: float = 0.8
const REACH_M: float = 26.0
## A called car brakes at 14 m/s2 (CitySimCars): it is asked for a little less.
const BRAKE: float = 11.0
const HARDEST: float = 14.0
## The sim's rule for a point `f` ahead of a car: no faster than (f - STOP_M) * PER_M, from 12 m on.
const STOP_M: float = 5.5
const PER_M: float = 1.4
const FAR_M: float = 11.9
const TICK_MPS: float = 0.1
const REST_MPS: float = 0.3


static func on() -> bool:
	return LaunchArgs.on(FLAG)


## The points (x, y pairs) police cars have to brake for now. `rows`: where the cars' records start
## in the sim's snapshot `snap`; `standing`: the cars outside it (x, y, heading).
static func points(
	snap: PackedFloat64Array, rows: PackedInt32Array, standing: Array[Vector4]
) -> PackedFloat64Array:
	var out: PackedFloat64Array = PackedFloat64Array()
	for r: int in rows:
		var v: float = snap[r + 8]
		if int(snap[r + 1]) != SimConst.K_PCAR or int(snap[r + 3]) != 0 or v <= 0.0:
			continue
		var room: float = REACH_M
		var car: Vector4 = _place(snap, r, 0.0)
		for o: int in rows:
			var police: bool = int(snap[o + 1]) == SimConst.K_PCAR
			if o != r and (police or snap[o + 8] < REST_MPS):
				room = minf(room, room_to(car, _place(snap, o, snap[o + 8])))
		for o: Vector4 in standing:
			room = minf(room, room_to(car, o))
		var most: float = sqrt(2.0 * BRAKE * maxf(room - GAP_M, 0.0))
		if v + TICK_MPS > most:
			var f: float = minf(STOP_M + most / PER_M, FAR_M)
			out.append_array([car.x + car.z * f, car.y + car.w * f])
	return out


## The metres between the nose of `car` (x, y, heading) and `other`, if it drives on as it heads;
## REACH_M when the other is not in its way.
static func room_to(car: Vector4, other: Vector4) -> float:
	var head: Vector2 = Vector2(car.z, car.w)
	var to: Vector2 = Vector2(other.x - car.x, other.y - car.y)
	var along: float = to.dot(head)
	if along <= 0.0 or along > REACH_M + HALF.x * 2.0:
		return REACH_M
	var cos_a: float = absf(head.x * other.z + head.y * other.w)
	var sin_a: float = absf(head.x * other.w - head.y * other.z)
	if absf(to.dot(head.orthogonal())) >= HALF.y + cos_a * HALF.y + sin_a * HALF.x:
		return REACH_M
	return along - HALF.x - cos_a * HALF.x - sin_a * HALF.y


## True when no car of the sim is within `gap` metres of `at` along either axis of the street and
## nearer than a lane across it.
static func is_open(snap: PackedFloat64Array, at: Vector2, gap: float) -> bool:
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] >= SimConst.SNAP_PROJ_BASE:
			break
		var kind: int = int(snap[r + 1])
		if kind != SimConst.K_CAR and kind != SimConst.K_PCAR:
			continue
		var d: Vector2 = (Vector2(snap[r + 4], snap[r + 5]) - at).abs()
		if maxf(d.x, d.y) < gap and minf(d.x, d.y) < 3.0:
			return false
	return true


## The car of record `r` where it stands once it has braked from `v`.
static func _place(snap: PackedFloat64Array, r: int, v: float) -> Vector4:
	var on_m: float = v * v / (2.0 * HARDEST)
	var hx: float = snap[r + 6]
	var hy: float = snap[r + 7]
	return Vector4(snap[r + 4] + hx * on_m, snap[r + 5] + hy * on_m, hx, hy)
