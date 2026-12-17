class_name ExitHull04
extends RefCounted
## Oriented envelopes in a common X / -Z plane. Extents are half-sizes in metres,
## independent of the normalized eight-unit lane used by drivers on both roads.
const PLAYER := Vector2(1.75, 2.69)
const RIVAL := Vector2(1.65, 2.51)
const TUG := Vector2(1.611, 2.14)
const TUG_SCALE := .908
const GATE := Vector2(2.16, .86)
const RUNNER := Vector2(.275, .24)
const NO_CONTACT := 2.

var center: Vector2
var right: Vector2
var lateral: Vector2
var half: Vector2
var roof: float
var start: Vector2
var start_axis: Vector2
var origin_lift: float
var rise: float
var ready: bool


static func plan(world: Vector3) -> Vector2:
	return Vector2(world.x, -world.z)


static func driver_yaw(car: ExitChase04) -> float:
	return -car.grip.yaw - car.bend * .067


static func lateral_extent(size: Vector2, turn: float) -> float:
	return size.x * absf(cos(turn)) + size.y * absf(sin(turn))


static func player_pad(car: ExitChase04) -> Vector2:
	# Handbrake roll and exposed tyres lean beyond the shell under load.
	var load_ratio: float = minf(1., absf(car.grip.side_load))
	return PLAYER + Vector2(.102 + .102 * load_ratio + .19 * absf(car.grip.wheel), .113)


static func lane_scale(s: float, route: int) -> float:
	return ExitRoad04.width(s) / ExitRoad04.EDGE if route else 1.


static func limit(s: float, route: int, size: Vector2, tilt: float, x: float = 0.) -> float:
	# Leave room for the bank and for taper at the shoulders of the divided road.
	var taper: float = .0
	if route:
		taper = absf(ExitRoad04.width(s - 3.) - ExitRoad04.width(s + 3.)) * .96
	var bank: float = absf(ExitRoad04.bend(s, route))
	var clearance: float = lateral_extent(size, tilt) + .16 + .14 * bank + taper
	var guard: float = minf(6.14, ExitRoad04.EDGE - clearance / lane_scale(s, route))
	# The inner rail starts ten metres beyond the fork. Settle the car on its
	# new deck over the empty apron instead of jumping a lane at the seam.
	if route * x < 0.:
		var close: float = minf(s - ExitRoad04.FORK, ExitRoad04.JOIN - s)
		return lerpf(ExitRoad04.EDGE, guard, smoothstep(0., 6., close))
	return guard


func position(road: ExitRoad04, s: float, lane: Vector2, angle: float, size: Vector2) -> void:
	var route: int = roundi(lane.y)
	center = plan(road.point(s, route, lane.x))
	lateral = Vector2.from_angle(-ExitRoad04.heading(s))
	right = Vector2.from_angle(angle - ExitRoad04.angle(s, route))
	half = size


## Move the envelope to the real centre of rotation. The road normal carries
## the airborne car sideways over a bank. Roll projects body height into width.
func lift(axis: Transform3D, turn: float, y: float, depth: float, pitch: float = .0) -> void:
	var pose := axis.rotated_local(Vector3.UP, turn)
	pose = pose.rotated_local(Vector3.RIGHT, pitch)
	var lean := plan(pose.basis.y)
	var vector := plan(pose.basis.z)
	center += plan(axis.basis.y) * y + (lean - plan(axis.basis.y)) * depth
	right = plan(pose.basis.x).normalized()
	half.x += absf(right.dot(lean)) * depth + absf(right.dot(vector)) * half.y
	half.y += absf(right.cross(lean)) * depth
	roof = y + depth


func snapshot() -> void:
	start = center
	start_axis = right
	origin_lift = rise
	ready = true


func radius(axis: Vector2) -> float:
	return absf(right.dot(axis)) * half.x + absf(right.cross(axis)) * half.y


## Minimum separation along one of the four face normals. In a corner where the
## shoulder blocks that response, the solver can request fore/aft clearance.
func push(other: ExitHull04, along: Vector2 = Vector2.ZERO) -> Vector2:
	var delta: Vector2 = other.center - center
	if delta.length_squared() > 64.:
		return Vector2.ZERO
	var best: float = INF
	var result := Vector2.ZERO
	for axis: Vector2 in [right, right.orthogonal(), other.right, other.right.orthogonal()]:
		var projection: float = axis.dot(delta)
		var extent: float = radius(axis) + other.radius(axis)
		var penetration: float = extent - absf(projection)
		if penetration <= 0.:
			return Vector2.ZERO
		var normal: Vector2 = axis if projection >= 0. else -axis
		if along != Vector2.ZERO:
			# If the chosen escape points against the nearer face, the far
			# face is the first separating plane along this direction.
			var response: float = along.dot(axis)
			if absf(response) <= .001:
				continue
			penetration = (extent - signf(response) * projection) / absf(response)
			normal = along
		if penetration < best:
			result = normal * (penetration + .017)
			best = penetration
	return result


static func _project(v: Vector2, axis: Vector2) -> Vector2:
	return Vector2(v.dot(axis), axis.cross(v))


## Segment vs expanded footprint over the entire tick. The second component
## preserves the signed position on the bumper for the launch animation.
func person(a: Vector2, b: Vector2) -> Vector2:
	var p := _project(a - start, start_axis)
	var q := _project(b - center, right)
	var size: Vector2 = half + RUNNER
	var t: float = slab(p, q, size)
	if t > 1.:
		return Vector2(NO_CONTACT, 0.)
	if lerpf(origin_lift, rise, t) > 1.76:
		if rise > 1.76:
			return Vector2(NO_CONTACT, 0.)
		t = inverse_lerp(origin_lift, rise, 1.76)
		var drop := p.lerp(q, t).abs()
		if drop.x > size.x or drop.y > size.y:
			return Vector2(NO_CONTACT, 0.)
	return Vector2(t, lerpf(p.x, q.x, t))


static func slab(p: Vector2, q: Vector2, size: Vector2) -> float:
	var enter: float = 0.
	var leave: float = 1.
	for index: int in 2:
		var travel: float = q[index] - p[index]
		if absf(travel) < .000001:
			if absf(p[index]) > size[index]:
				return NO_CONTACT
			continue
		var a: float = (-size[index] - p[index]) / travel
		var b: float = (size[index] - p[index]) / travel
		enter = maxf(enter, minf(a, b))
		leave = minf(leave, maxf(a, b))
		if leave < enter:
			return NO_CONTACT
	return enter
