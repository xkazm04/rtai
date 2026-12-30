class_name VehicleHull
extends RefCounted
## n45 (--car-loose-n45): the driven car against the 1 m cells that are solid (houses, props, the
## kerb's parked cars), as a whole box. The six points of VehicleContacts.hull each took the
## shortest way out of their own cell, also into the cell behind it, and saw nothing between them:
## a nose went in between two parked cars and no gas or reverse brought it back. Here only a side
## with open ground before it pushes, and a step that would end inside something is not made: the
## way he came stays open. Also the hunting cruisers' under --cruiser-loose-n45.

const HALF: Vector2 = Vector2(VehicleContacts.HALF_L, VehicleContacts.HALF_W)
const SIDE: int = 9
const MID: Vector2 = Vector2(0.5, 0.5)
const TRIES: int = 6
const SKIN_M: float = 0.005
## A car that starts a tick inside something is moved out by no more than this a tick.
const OUT_M: float = 0.06

var worst: float = 0.0  ## the hardest normal speed (m/s) of the last settle(): what hurts
## Where each car that has this hull stood before the cars stepped, by its id.
var _from: Dictionary[int, Transform2D] = {}
var _solid: PackedByteArray = PackedByteArray()
var _corner: Vector2i = Vector2i.ZERO
var _n: Vector2 = Vector2.ZERO
var _depth: float = 0.0
var _at: Vector2 = Vector2.ZERO


static func on() -> bool:
	return LaunchArgs.on("--car-loose-n45")


static func fitted() -> VehicleHull:
	return VehicleHull.new() if on() else null


## Before the cars step: who has this hull (Rivet's car or null, the hunters), and where it is.
func hold(driven: VehicleBody, hunters: Array[VehicleBody]) -> void:
	_from.clear()
	if driven != null:
		_from[driven.id] = pose(driven)
	for b: VehicleBody in hunters:
		_from[b.id] = pose(b)


## Settles `b` and hurts it if it is held; else false.
func took(b: VehicleBody, world: VehicleWorld, rules: VehicleDamage) -> bool:
	if not _from.has(b.id):
		return false
	settle(b, _from[b.id], world)
	@warning_ignore("return_value_discarded")
	rules.hurt(b, worst)
	return true


## After `b` stepped from the pose `from` (its frame: heading, right, place): out of what it hit.
func settle(b: VehicleBody, from: Transform2D, world: VehicleWorld) -> void:
	worst = 0.0
	_read(b.pos, world)
	if not _hit(b.pos, b.head):
		return
	var step: Transform2D = pose(b)
	var held: float = _inside(from)
	for i: int in TRIES:
		if _n == Vector2.ZERO:
			break
		b.pos += _n * (_depth + SKIN_M)
		_bounce(b)
		if not _hit(b.pos, b.head):
			_place(b, from, step, held)
			return
	if held > 0.0 and _inside(step) <= held:
		b.pos = step.origin  # it works its way out
		return
	_stop(b, from)


## Out at b.pos: at once when the way there is no longer than the step, else a little a tick.
func _place(b: VehicleBody, from: Transform2D, step: Transform2D, held: float) -> void:
	var swing: float = (step.x - from.x).length() * HALF.x
	var reach: float = step.origin.distance_to(from.origin) + swing + OUT_M
	if held > 0.0:
		b.pos = step.origin.move_toward(b.pos, reach)
	elif b.pos.distance_to(step.origin) > reach:
		_stop(b, from)


func _stop(b: VehicleBody, from: Transform2D) -> void:
	worst = maxf(worst, b.speed())
	b.pos = from.origin
	b.head = from.x
	b.vel = Vector2.ZERO
	b.spin = 0.0


func _bounce(b: VehicleBody) -> void:
	b.mark_scrape(_at)
	var vn: float = b.vel.dot(_n)
	if vn >= 0.0:
		return
	b.vel -= _n * vn * (1.0 + VehicleContacts.WALL_E)
	worst = maxf(worst, -vn)
	if CarsN39.on():
		var lever: float = (_at - b.pos).dot(b.head)
		b.kick(lever, -_n, -vn * (1.0 + VehicleContacts.WALL_E) * VehicleContacts.WALL_SPIN)


static func pose(b: VehicleBody) -> Transform2D:
	return Transform2D(b.head, b.head.orthogonal(), b.pos)


func _read(at: Vector2, world: VehicleWorld) -> void:
	_corner = Vector2i(at.floor()) - Vector2i.ONE * (SIDE / 2)
	@warning_ignore("return_value_discarded")
	_solid.resize(SIDE * SIDE)
	for i: int in SIDE * SIDE:
		var c: Vector2i = _corner + Vector2i(i % SIDE, i / SIDE)
		_solid[i] = int(world.solid(c.x + 0.5, c.y + 0.5))


func _is_solid(c: Vector2i) -> bool:
	var i: Vector2i = c - _corner
	return i.x >= 0 and i.y >= 0 and i.x < SIDE and i.y < SIDE and _solid[i.y * SIDE + i.x] == 1


## The deepest cell under the hull into _n (its shortest way out over open ground), _depth, and
## _at, the middle of all the ground the hull shares with solid cells. False: it stands free.
func _hit(at: Vector2, head: Vector2) -> bool:
	_n = Vector2.ZERO
	_depth = 0.0
	var any: bool = false
	var mid: Vector2 = Vector2.ZERO
	var weight: float = 0.0
	for i: int in SIDE * SIDE:
		if _solid[i] == 0:
			continue
		var cell: Vector2i = _corner + Vector2i(i % SIDE, i / SIDE)
		var deep: float = _overlap(at, head, cell)
		if deep <= 0.0:
			continue
		any = true
		mid += _nearest(at, head, Vector2(cell) + MID) * deep
		weight += deep
		_way_out(at, head, cell)
	_at = mid / weight if any else at
	return any


## How deep `cell` and the hull are in each other along the shortest of the four axes (0: apart).
static func _overlap(at: Vector2, head: Vector2, cell: Vector2i) -> float:
	var d: Vector2 = Vector2(cell) + MID - at
	var c: float = absf(head.x)
	var s: float = absf(head.y)
	var deep: float = HALF.x * c + HALF.y * s + 0.5 - absf(d.x)
	deep = minf(deep, HALF.x * s + HALF.y * c + 0.5 - absf(d.y))
	deep = minf(deep, HALF.x + 0.5 * (c + s) - absf(d.dot(head)))
	return minf(deep, HALF.y + 0.5 * (c + s) - absf(d.cross(head)))


## The shortest way of the hull out of `cell` that leads over open ground, if deeper than _depth.
func _way_out(at: Vector2, head: Vector2, cell: Vector2i) -> void:
	var d: Vector2 = Vector2(cell) + MID - at
	var right: Vector2 = head.orthogonal()
	var best: float = INF
	var n: Vector2 = Vector2.ZERO
	var ways: Array[Vector2] = [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]
	ways.append_array([head, -head, right, -right])
	for f: Vector2 in ways:
		var beside: Vector2i = Vector2i(roundi(f.x), 0)
		if absf(f.x) < absf(f.y):
			beside = Vector2i(0, roundi(f.y))
		if _is_solid(cell + beside):
			continue
		var car: float = HALF.x * absf(f.dot(head)) + HALF.y * absf(f.dot(right))
		var deep: float = car + 0.5 * (absf(f.x) + absf(f.y)) + d.dot(f)
		if deep < best:
			best = deep
			n = f
	if n != Vector2.ZERO and best > _depth:
		_depth = best
		_n = n


## The point of the hull nearest to `p`.
static func _nearest(at: Vector2, head: Vector2, p: Vector2) -> Vector2:
	var d: Vector2 = p - at
	var right: Vector2 = head.orthogonal()
	return (
		at
		+ head * clampf(d.dot(head), -HALF.x, HALF.x)
		+ right * clampf(d.dot(right), -HALF.y, HALF.y)
	)


## How deep a pose is in solid cells, summed (0: free).
func _inside(frame: Transform2D) -> float:
	var sum: float = 0.0
	for i: int in SIDE * SIDE:
		if _solid[i] == 1:
			var cell: Vector2i = _corner + Vector2i(i % SIDE, i / SIDE)
			sum += maxf(0.0, _overlap(frame.origin, frame.x, cell))
	return sum
