class_name RoamCars
extends RefCounted
## Night n40 roam: the city sim's cars are solid to the fight on foot. Before, Rivet was the city's
## focus and its traffic drove through him; as the stage's fighter he and the pocket's officers
## stood inside the cruisers that parked on the last-seen point (filmed: Rivet hidden under a
## parked van and three cruisers for the whole of a fight). Each tick the stage takes the sim's
## cars near him (`near`), and a body is pushed out of each car's drawn box
## (VehicleBody.PARKED_HALF, turned to its heading), as ArenaCars does for the service's cars.

const NEAR_M: float = 30.0


## The sim's cars (traffic and police) within `r` of `at`: (x, y, heading x, heading y).
static func near(snap: PackedFloat64Array, at: Vector2, r: float = NEAR_M) -> Array[Vector4]:
	var out: Array[Vector4] = []
	var i: int = 0
	while i + SimConst.SNAP_STRIDE <= snap.size() and snap[i] < SimConst.SNAP_PROJ_BASE:
		var kind: int = int(snap[i + 1])
		var p: Vector2 = Vector2(snap[i + 4], snap[i + 5])
		if (kind == SimConst.K_CAR or kind == SimConst.K_PCAR) and p.distance_to(at) <= r:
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
