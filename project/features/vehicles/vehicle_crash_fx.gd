class_name VehicleCrashFx
extends Node2D
## Night n39 crash cues on the service cars (render only, VehicleView's child, only under
## CarsN39.on()): a hard hit (HARD_HP lost between two drawn frames) throws a fan of glass off
## the end that hit, which skids to a stop and lies on the street; a hull dragged along a wall
## above SCRAPE_V throws amber sparks back off the contact point (a round on a car standing still
## pings a few off its mark); a car at its second damage
## state trails dark engine smoke off the nose (the warning before the wreck). Every particle is
## placed by a hash of its index: no RNG, no frame delta, no clock, nothing goes back to the sim.

enum Kind { GLASS, SPARK, SOOT }

const CAP: int = 192
const HARD_HP: float = 12.0
const GLASS_N: int = 11
const GLASS_LIFE: int = 300
const GLASS_FADE: int = 80
## Frames a shard skids and turns before it lies.
const FLIGHT: int = 24
const GROUND_Z: int = -3
const SPARK_LIFE: int = 12
const SMOKE_LIFE: int = 46
const SMOKE_EVERY: int = 5
const SCRAPE_V: float = 6.0
## Round 4: a small hp loss on a car standing still (a police round, VehicleRoundHits) pings
## PING_N sparks off the mark.
const PING_V: float = 2.5
const PING_N: int = 4
const NOSE_M: float = 2.0
## palette.json `paper` (#F2E8D5): glass prints as paper chips.
const GLASS: Color = Color(0.949, 0.91, 0.835, 0.95)
## palette.json `charcoal`-dark tinted glass and the `ink` edge every shard carries.
const GLASS_DARK: Color = Color(0.318, 0.278, 0.282, 0.95)
const GLASS_INK: Color = Color(0.106, 0.082, 0.09, 1.0)
## palette.json `amber` (fire and sparks).
const SPARK: Color = Color(0.953, 0.659, 0.196, 1.0)
## The shadow ink, thinned: engine smoke.
const SOOT: Color = Color(0.09, 0.075, 0.106, 0.34)

var service: VehicleService = null
var _ground: Node2D = Node2D.new()
var _at: PackedVector2Array = PackedVector2Array()
var _vel: PackedVector2Array = PackedVector2Array()
var _born: PackedInt32Array = PackedInt32Array()
var _kind: PackedInt32Array = PackedInt32Array()
var _head: int = 0
var _frame: int = 0
var _lost: Dictionary[int, float] = {}
var _was_vel: Dictionary[int, Vector2] = {}
var _taken: bool = false  # n45: a new particle took a living one's slot, so both layers changed


func _init() -> void:
	@warning_ignore("return_value_discarded")
	_at.resize(CAP)
	@warning_ignore("return_value_discarded")
	_vel.resize(CAP)
	@warning_ignore("return_value_discarded")
	_born.resize(CAP)
	@warning_ignore("return_value_discarded")
	_kind.resize(CAP)
	_born.fill(-GLASS_LIFE)


## Particles of `kind` alive this frame (evidence and tests).
func live(kind: Kind) -> int:
	var n: int = 0
	for k: int in CAP:
		n += 1 if _kind[k] == kind and _frame - _born[k] < _life(kind) else 0
	return n


## A VehicleCrashFx for `svc` under `host` at z index `z`.
static func attach(host: Node, svc: VehicleService, z: int) -> VehicleCrashFx:
	var node: VehicleCrashFx = VehicleCrashFx.new()
	node.service = svc
	node.z_index = z
	host.add_child(node)
	node._ground.z_index = GROUND_Z  # the glass lies on the road: under the cars and shadows
	@warning_ignore("return_value_discarded")
	node._ground.draw.connect(node._draw_glass)
	node.add_child(node._ground)
	return node


func _notification(what: int) -> void:
	if (
		what == NOTIFICATION_PREDELETE
		and is_instance_valid(_ground)
		and not _ground.is_inside_tree()
	):
		_ground.free()  # never attached (a test's bare node): no orphan


func _process(_delta: float) -> void:
	if service == null:
		return
	advance(service.cars)
	_redraw()


## n45: only what moved is drawn again. Sparks and soot move while they live; glass lies still
## between its flight and its fading.
func _redraw() -> void:
	var air: bool = _taken
	var ground: bool = _taken
	_taken = false
	for k: int in CAP:
		var age: int = _frame - _born[k]
		if _kind[k] == Kind.GLASS:
			ground = ground or age <= FLIGHT or age >= GLASS_LIFE - GLASS_FADE and age <= GLASS_LIFE
		else:
			air = air or age <= _life(_kind[k])
	if air:
		queue_redraw()
	if ground:
		_ground.queue_redraw()


## One drawn frame: reads every car for a hard hit, a scrape and a smoking engine.
func advance(cars: Array[VehicleBody]) -> void:
	_frame += 1
	for b: VehicleBody in cars:
		var lost: float = b.hp_lost - _lost.get(b.id, b.hp_lost)
		var was: Vector2 = _was_vel.get(b.id, b.vel)
		if lost >= HARD_HP and was.length() > 1.0:
			_glass(b, was)
		if b.scrape > SCRAPE_V and b.state != VehicleBody.State.WRECK:
			_emit(Kind.SPARK, b.scrape_at, -b.vel * 0.006 + _fan(_head, 0.09))
		elif lost > 0.0 and lost < HARD_HP and b.speed() < PING_V:  # a round on a still car
			for _k: int in PING_N:
				_emit(Kind.SPARK, b.scrape_at, _fan(_head, 0.07))
		if b.state == VehicleBody.State.D2 and (_frame + b.id) % SMOKE_EVERY == 0:
			_emit(Kind.SOOT, b.pos + b.head * NOSE_M, b.vel * 0.004 + _fan(_head, 0.012))
		_lost[b.id] = b.hp_lost
		_was_vel[b.id] = b.vel


## The glass leaves the end of the car that led into the hit, along the way it was going.
func _glass(b: VehicleBody, was: Vector2) -> void:
	var dir: Vector2 = was.normalized()
	var end: Vector2 = b.pos + b.head * (NOSE_M if was.dot(b.head) >= 0.0 else -NOSE_M)
	for _k: int in GLASS_N:
		var side: Vector2 = _fan(_head, 1.0)
		_emit(Kind.GLASS, end + side * 0.6, dir * (0.1 + 0.08 * absf(side.x)) + side * 0.13)


func _emit(kind: Kind, at: Vector2, vel: Vector2) -> void:
	_taken = _taken or _frame - _born[_head] <= _life(_kind[_head])
	_at[_head] = at
	_vel[_head] = vel
	_born[_head] = _frame
	_kind[_head] = kind
	_head = (_head + 1) % CAP


## A unit-ish offset from a hash of `i` (spread by `k`): the same particle index, the same fan.
static func _fan(i: int, k: float) -> Vector2:
	var h: int = (i * 2654435761 + 40503) & 0xFFFF
	return Vector2(float(h & 0xFF) / 127.5 - 1.0, float(h >> 8) / 127.5 - 1.0) * k


static func _life(kind: int) -> int:
	return GLASS_LIFE if kind == Kind.GLASS else (SPARK_LIFE if kind == Kind.SPARK else SMOKE_LIFE)


func _draw() -> void:
	var ppm: float = SimConst.PX_PER_M
	for k: int in CAP:
		var age: int = _frame - _born[k]
		var life: int = _life(_kind[k])
		if age >= life:
			continue
		var t: float = float(age) / float(life)
		match _kind[k]:
			Kind.GLASS:
				pass  # drawn by _draw_glass on the ground layer
			Kind.SPARK:
				var p: Vector2 = (_at[k] + _vel[k] * float(age)) * ppm
				var c: Color = SPARK
				c.a = 1.0 - t
				draw_line(p, p - _vel[k] * 2.5 * ppm, c, 2.0)
			_:
				var c: Color = SOOT
				c.a *= 1.0 - t
				var p: Vector2 = (_at[k] + _vel[k] * float(age)) * ppm
				draw_circle(p, lerpf(0.3, 1.0, sqrt(t)) * ppm, c)


func _draw_glass() -> void:
	for k: int in CAP:
		var age: int = _frame - _born[k]
		if _kind[k] == Kind.GLASS and age < GLASS_LIFE:
			_shard(k, age, GLASS_LIFE, SimConst.PX_PER_M)


## A glass shard: a paper triangle with an ink edge, 0.26 to 0.56 m across (7 to 20 px at the
## car camera's zoom), that skids out turning and then lies there; every third one is the dark
## tinted glass, and in flight a shard flashes white now and then (the glint). A triangle is
## drawn as a primitive: a polygon this far from the origin fails to triangulate.
func _shard(k: int, age: int, life: int, ppm: float) -> void:
	var flight: float = minf(age, FLIGHT)
	var slid: float = (1.0 - pow(0.86, flight)) / 0.14
	var h: int = (k * 2654435761) & 0xFFFF
	var size: float = (0.26 + 0.3 * float(h & 7) / 7.0) * ppm
	var turn: float = float(h) * 0.01 + flight * (0.12 if h & 8 else -0.12)
	var p: Vector2 = (_at[k] + _vel[k] * slid) * ppm
	var pts: PackedVector2Array = PackedVector2Array()
	for j: int in 3:
		var r: float = size * (0.3 if j == (h >> 4) % 3 else 0.55)
		@warning_ignore("return_value_discarded")
		pts.append(p + Vector2.from_angle(turn + TAU * float(j) / 3.0) * r)
	var fill: Color = GLASS_DARK if h % 3 == 0 else GLASS
	if age < FLIGHT and (age + h) % 6 == 0:
		fill = Color.WHITE
	fill.a *= clampf(float(life - age) / float(GLASS_FADE), 0.0, 1.0)
	_ground.draw_primitive(pts, PackedColorArray([fill, fill, fill]), PackedVector2Array())
	_ground.draw_polyline(pts + PackedVector2Array([pts[0]]), Color(GLASS_INK, fill.a), 1.0)
