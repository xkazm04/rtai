class_name VehicleMotion
extends Node2D
## Night n39 motion cues on the service cars (render only, VehicleView's child, only under
## CarsN39.on()): tyre smoke off both rear wheels while a car slides or pulls away hard,
## and brake lamps at the tail while it brakes. Smoke is a ring of flat paper puffs that grow
## and thin over PUFF_LIFE frames and drift with a share of the car's speed; a puff is stamped
## every STEP_M the wheel travels, so a faster slide smokes thicker. Ages count drawn frames:
## no frame delta, no clock, no RNG, nothing goes back to the sim.

const CAP: int = 160
const MIN_V: float = 5.0
const STEP_M: float = 0.9
const REAR_M: float = 1.45
const TRACK_M: float = 0.8
const PUFF_LIFE: int = 38
const PUFF_R0_M: float = 0.28
const PUFF_R1_M: float = 1.05
## How much of the car's velocity a puff keeps (m per frame per m/s).
const DRIFT: float = 0.0022
## Pulling away: under LAUNCH_V and gaining more than LAUNCH_GAIN m/s a frame (6 m/s2), a pair
## of puffs every LAUNCH_EVERY frames, left behind at LAUNCH_DRIFT m a frame.
const LAUNCH_V: float = 7.0
const LAUNCH_GAIN: float = 0.1
const LAUNCH_EVERY: int = 4
const LAUNCH_DRIFT: float = 0.012
## palette.json `paper` (#F2E8D5), thinned: smoke prints as paper over the charcoal street.
const SMOKE: Color = Color(0.949, 0.91, 0.835, 0.5)
## palette.json `vermilion` (#E8502A): a braking car is a hazard (red is blood only).
const LAMP: Color = Color(0.91, 0.314, 0.165, 1.0)
const LAMP_GLOW: Color = Color(0.91, 0.314, 0.165, 0.3)
## The lamp's glow prints as two flat discs behind it (inner, outer radius in m; no gradient).
const GLOW_R_M: Vector2 = Vector2(0.3, 0.62)
const GLOW_BACK_M: float = 0.26
## A stalled cruiser steams off its bonnet: a pair of puffs every STEAM_EVERY frames.
const STEAM_EVERY: int = 5
## The tail lamps in the car frame (m, nose along +x) and their size.
const LAMP_AT: Vector2 = Vector2(-2.22, 0.62)
const LAMP_SIZE_M: Vector2 = Vector2(0.16, 0.42)
## n45 (--cruiser-loose-n45): a hunting cruiser that backs out lights its reversing lamps, paper
## white, inside the brake lamps.
const BACK_AT_M: float = 0.5
const BACK_SIZE_M: Vector2 = Vector2(0.2, 0.36)
const BACK_GLOW_R_M: Vector2 = Vector2(0.24, 0.34)
const BACK_LAMP: Color = Color(0.949, 0.91, 0.835, 1.0)
const BACK_GLOW: Color = Color(0.949, 0.91, 0.835, 0.3)

var service: VehicleService = null
## What the cars cast on the light layer (headlights, sirens, the fuse's flicker).
var lamps: VehicleLamps = VehicleLamps.new()
var _at: PackedVector2Array = PackedVector2Array()
var _vel: PackedVector2Array = PackedVector2Array()
var _born: PackedInt32Array = PackedInt32Array()
var _head: int = 0
var _frame: int = 0
## Per car id: where its rear axle last stamped a puff (world m).
var _last: Dictionary[int, Vector2] = {}
var _was_v: Dictionary[int, float] = {}
var _shown: bool = false  # n45: something was drawn last time, so it must be cleared


func _init() -> void:
	@warning_ignore("return_value_discarded")
	_at.resize(CAP)
	@warning_ignore("return_value_discarded")
	_vel.resize(CAP)
	@warning_ignore("return_value_discarded")
	_born.resize(CAP)
	_born.fill(-PUFF_LIFE)


## Puffs alive this frame (evidence and tests).
func live_puffs() -> int:
	var n: int = 0
	for k: int in CAP:
		n += 1 if _frame - _born[k] < PUFF_LIFE else 0
	return n


## A VehicleMotion for `svc` under `host` at z index `z`.
static func attach(host: Node, svc: VehicleService, z: int) -> VehicleMotion:
	var node: VehicleMotion = VehicleMotion.new()
	node.service = svc
	node.z_index = z
	host.add_child(node)
	return node


func _process(_delta: float) -> void:
	if service == null:
		return
	advance(service.cars)
	if lamps.lights == null and get_parent() is VehicleView:
		lamps.lights = (get_parent() as VehicleView).fire.lights
	lamps.observe(service)
	var shows: bool = _busy()
	if shows or _shown:
		queue_redraw()
	_shown = shows


## True when a puff lives or a car's brake lamps burn.
func _busy() -> bool:
	for born: int in _born:
		if _frame - born < PUFF_LIFE:
			return true
	for b: VehicleBody in service.cars:
		if (b.braking and b.state != VehicleBody.State.WRECK) or _backs(b):
			return true
	return false


## One drawn frame: ages the puffs and stamps new ones under every sliding car.
func advance(cars: Array[VehicleBody]) -> void:
	_frame += 1
	for b: VehicleBody in cars:
		var v: float = b.speed()
		var gain: float = v - _was_v.get(b.id, v)
		_was_v[b.id] = v
		var rear: Vector2 = b.pos - b.head * REAR_M
		if _stalled(b):
			if _frame % STEAM_EVERY == 0:
				_puffs(b, b.pos + b.head * 1.9, Vector2(0.0, -0.012))
			continue
		if b.state != VehicleBody.State.WRECK and v < LAUNCH_V and gain > LAUNCH_GAIN:
			if _frame % LAUNCH_EVERY == 0:  # pulling away hard: the rear tyres smoke
				_puffs(b, rear, -b.head * LAUNCH_DRIFT)
			continue
		if not b.sliding or v < MIN_V or b.state == VehicleBody.State.WRECK:
			@warning_ignore("return_value_discarded")
			_last.erase(b.id)
			continue
		if _last.has(b.id) and _last[b.id].distance_to(rear) < STEP_M:
			continue
		_last[b.id] = rear
		_puffs(b, rear, b.vel * DRIFT)


func _stalled(b: VehicleBody) -> bool:
	return service != null and service.night != null and service.night.pursuit.stalled(b.id)


## One puff off each rear wheel of `b`, drifting at `vel` metres a frame.
func _puffs(b: VehicleBody, rear: Vector2, vel: Vector2) -> void:
	var right: Vector2 = Vector2(-b.head.y, b.head.x)
	for side: float in [-1.0, 1.0]:
		_at[_head] = rear + right * TRACK_M * side
		_vel[_head] = vel
		_born[_head] = _frame
		_head = (_head + 1) % CAP


func _draw() -> void:
	var ppm: float = SimConst.PX_PER_M
	for k: int in CAP:
		var age: int = _frame - _born[k]
		if age >= PUFF_LIFE:
			continue
		var t: float = float(age) / float(PUFF_LIFE)
		var c: Color = SMOKE
		c.a *= (1.0 - t) * (1.0 - t)
		var at: Vector2 = _at[k] + _vel[k] * float(age) * (2.0 - t)
		draw_circle(at * ppm, lerpf(PUFF_R0_M, PUFF_R1_M, sqrt(t)) * ppm, c)
	if service == null:
		return
	for b: VehicleBody in service.cars:
		if b.braking and b.state != VehicleBody.State.WRECK:
			_lamps(b, LAMP_AT.y, LAMP_SIZE_M, GLOW_R_M, [LAMP, LAMP_GLOW])
		elif _backs(b):
			_lamps(b, BACK_AT_M, BACK_SIZE_M, BACK_GLOW_R_M, [BACK_LAMP, BACK_GLOW])


func _backs(b: VehicleBody) -> bool:
	return service.night != null and VehiclePursuitBack.reverses(service.night.pursuit, b)


## Two tail lamps `side_m` off the middle, `size` big, their glow `glow_m`, in `ink` (lamp, glow).
func _lamps(
	b: VehicleBody, side_m: float, size: Vector2, glow_m: Vector2, ink: Array[Color]
) -> void:
	var ppm: float = SimConst.PX_PER_M
	var right: Vector2 = Vector2(-b.head.y, b.head.x)
	draw_set_transform_matrix(Transform2D(b.head, right, b.pos * ppm))
	for side: float in [-1.0, 1.0]:
		var c: Vector2 = Vector2(LAMP_AT.x, side_m * side) * ppm
		var half: Vector2 = size * ppm * 0.5
		draw_circle(c - Vector2(GLOW_BACK_M, 0.0) * ppm, glow_m.y * ppm, ink[1])
		draw_circle(c - Vector2(GLOW_BACK_M * 0.5, 0.0) * ppm, glow_m.x * ppm, ink[1])
		draw_rect(Rect2(c - half, half * 2.0), ink[0])
	draw_set_transform_matrix(Transform2D.IDENTITY)
