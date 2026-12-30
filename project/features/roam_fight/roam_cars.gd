class_name RoamCars
extends RefCounted
## Night n40 roam: the city sim's cars are solid to the fight on foot. Before, Rivet was the city's
## focus and its traffic drove through him; as the stage's fighter he and the pocket's officers
## stood inside the cruisers that parked on the last-seen point (filmed: Rivet hidden under a
## parked van and three cruisers for the whole of a fight). Each tick the stage takes the sim's
## cars near him (`near`), and a body is pushed out of each car's drawn box
## (VehicleBody.PARKED_HALF, turned to its heading), as ArenaCars does for the service's cars.
## That box is longer than the sim's hull, so a driving car never touched the man it pushed: it
## carried him along the road before its nose, unhurt. n43 (--hunt-n43): the box stops Rivet's own
## steps and never moves him (`block`), so a car that reaches him is the sim's: it brakes, or it
## knocks him down. Officers have no body in the sim: they step out of its way (`aside`).

const NEAR_M: float = 30.0
const ANY_MPS: Vector2 = Vector2(0.0, INF)
## Slower than this a car stands.
const REST_MPS: float = 0.1
const TOUCH_M: float = 0.05


## The sim's cars (traffic and police) within `r` of `at`: (x, y, heading x, heading y); only those
## at `mps.x` or faster and slower than `mps.y`.
static func near(
	snap: PackedFloat64Array, at: Vector2, r: float = NEAR_M, mps: Vector2 = ANY_MPS
) -> Array[Vector4]:
	var out: Array[Vector4] = []
	var i: int = 0
	while i + SimConst.SNAP_STRIDE <= snap.size() and snap[i] < SimConst.SNAP_PROJ_BASE:
		var kind: int = int(snap[i + 1])
		var p: Vector2 = Vector2(snap[i + 4], snap[i + 5])
		var asked: bool = snap[i + 8] >= mps.x and snap[i + 8] < mps.y
		if asked and kind in [SimConst.K_CAR, SimConst.K_PCAR] and p.distance_to(at) <= r:
			out.append(Vector4(p.x, p.y, snap[i + 6], snap[i + 7]))
		i += SimConst.SNAP_STRIDE
	return out


## `p` (a circle of radius `r`) pushed out of every car box in `cars`.
static func push_out(cars: Array[Vector4], p: Vector2, r: float) -> Vector2:
	var half: Vector2 = VehicleBody.PARKED_HALF
	var out: Vector2 = p
	for c: Vector4 in cars:
		var x: Vector2 = Vector2(c.z, c.w).normalized()
		if x == Vector2.ZERO:
			x = Vector2.RIGHT
		var at: Vector2 = Vector2(c.x, c.y)
		var d: Vector2 = out - at
		var local: Vector2 = Vector2(d.dot(x), d.dot(x.orthogonal()))
		var nearest: Vector2 = local.clamp(-half, half)
		var gap: Vector2 = local - nearest
		if gap.length() >= r:
			continue
		if gap.length() > 1e-6:
			local = nearest + gap.normalized() * r
		elif half.x - absf(local.x) < half.y - absf(local.y):
			local.x = signf(local.x if local.x != 0.0 else 1.0) * (half.x + r)
		else:
			local.y = signf(local.y if local.y != 0.0 else 1.0) * (half.y + r)
		out = at + x * local.x + x.orthogonal() * local.y
	return out


## `p` out of the way of every car in `cars`, by its side: never carried along before its nose.
static func aside(cars: Array[Vector4], p: Vector2, r: float) -> Vector2:
	var half: Vector2 = VehicleBody.PARKED_HALF + Vector2(r, r)
	var out: Vector2 = p
	for c: Vector4 in cars:
		if out.distance_to(push_out([c] as Array[Vector4], out, r)) < TOUCH_M:
			continue  # beside it, or leaning on it
		var x: Vector2 = Vector2(c.z, c.w).normalized()
		var across: float = (out - Vector2(c.x, c.y)).dot(x.orthogonal())
		if absf(across) < half.y:
			out += x.orthogonal() * ((half.y if across >= 0.0 else -half.y) - across)
	return out


## Where Rivet's own step `from` - `to` ends: against the drawn cars. One that has come over him
## does not hold him, but he gets no deeper into it.
static func block(cars: Array[Vector4], from: Vector2, to: Vector2, r: float) -> Vector2:
	var out: Vector2 = to
	for c: Vector4 in cars:
		var one: Array[Vector4] = [c]
		var was: float = from.distance_to(push_out(one, from, r))
		var free: Vector2 = push_out(one, out, r)
		if was < 0.001:
			out = free
		elif out.distance_to(free) > was:
			out = from
	return out


## n45: the service's cars within NEAR_M of `at` that stand on the street (not the one he drives).
static func left(service: VehicleService, at: Vector2) -> Array[VehicleBody]:
	var out: Array[VehicleBody] = []
	for b: VehicleBody in service.cars:
		if b != service.driving and b.speed() < REST_MPS and b.pos.distance_to(at) <= NEAR_M:
			out.append(b)
	return out


## n45: where Rivet's step `from` - `to` ends against the cars somebody left. As block(): one that
## he is in already (he has just got out, or it was pushed over him) never holds him, he only gets
## no deeper into it, so he can always walk away from his own car.
static func past(cars: Array[VehicleBody], from: Vector2, to: Vector2, r: float) -> Vector2:
	var out: Vector2 = to
	for b: VehicleBody in cars:
		var one: Array[VehicleBody] = [b]
		var was: float = from.distance_to(ArenaCars.push_out(one, from, r))
		var free: Vector2 = ArenaCars.push_out(one, out, r)
		if was < 0.001:
			out = free
		elif out.distance_to(free) > was:
			out = from
	return out
