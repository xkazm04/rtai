class_name VehicleCrashFx
extends Node2D
## Night n39 crash cues on the service cars (render only, VehicleView's child, only under
## CarsN39.on()): a hard hit (HARD_HP lost between two drawn frames) throws a fan of glass off
## the end that hit, which skids to a stop and lies on the street; a hull dragged along a wall
## above SCRAPE_V throws amber sparks back off the contact point; a car at its second damage
## state trails dark engine smoke off the nose (the warning before the wreck). Every particle is
## placed by a hash of its index: no RNG, no frame delta, no clock, nothing goes back to the sim.

enum Kind { GLASS, SPARK, SOOT }

const CAP: int = 192
const HARD_HP: float = 12.0
const GLASS_N: int = 14
const GLASS_LIFE: int = 300
const GLASS_FADE: int = 80
const SPARK_LIFE: int = 12
const SMOKE_LIFE: int = 46
const SMOKE_EVERY: int = 5
const SCRAPE_V: float = 6.0
const NOSE_M: float = 2.0
## palette.json `paper` (#F2E8D5): glass prints as paper chips.
const GLASS: Color = Color(0.949, 0.91, 0.835, 0.95)
## palette.json `amber` (fire and sparks).
const SPARK: Color = Color(0.953, 0.659, 0.196, 1.0)
## The shadow ink, thinned: engine smoke.
const SOOT: Color = Color(0.09, 0.075, 0.106, 0.34)

var service: VehicleService = null
var _at: PackedVector2Array = PackedVector2Array()
var _vel: PackedVector2Array = PackedVector2Array()
var _born: PackedInt32Array = PackedInt32Array()
var _kind: PackedInt32Array = PackedInt32Array()
var _head: int = 0
var _frame: int = 0
var _lost: Dictionary[int, float] = {}
var _was_vel: Dictionary[int, Vector2] = {}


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
	return node


func _process(_delta: float) -> void:
	if service == null:
		return
	advance(service.cars)
	queue_redraw()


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
		_emit(Kind.GLASS, end + side * 0.5, dir * (0.06 + 0.05 * absf(side.x)) + side * 0.07)


func _emit(kind: Kind, at: Vector2, vel: Vector2) -> void:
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
				# skids out over the first 24 frames (a geometric stop), then lies there
				var slid: float = (1.0 - pow(0.86, minf(age, 24.0))) / 0.14
				var c: Color = GLASS
				c.a *= clampf(float(life - age) / float(GLASS_FADE), 0.0, 1.0)
				var p: Vector2 = (_at[k] + _vel[k] * slid) * ppm
				var h: int = (k * 2654435761) & 0xFFFF
				var r: Vector2 = (
					Vector2.from_angle(float(h) * 0.01) * (0.07 + 0.05 * (h & 3) / 3.0) * ppm
				)
				# a chip is a short fat stroke: a polygon this far from the origin fails to
				# triangulate (the area sum loses a 4 px shape at 60 000 px)
				draw_line(p - r, p + r, c, r.length() * 0.9)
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
