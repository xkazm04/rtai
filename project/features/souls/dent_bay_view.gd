class_name DentBayView
extends Node2D
## What the curb remembers after a throw. The fling retains the pickup point, heading
## and start tick after landing, so this also works if a drawn frame skipped the launch.
## The tyre rips and the cap are on the ground, below fighters and their reaction poses.

const PPM: float = SimConst.PX_PER_M
const INK: Color = DentTyrePrint.INK
const CHROME: Color = Color(0.83, 0.76, 0.61)
const HANG: int = 92
const FADE: int = 48
const BOUNCE: int = 44
const STOP: int = 72
const TYRES: Array[Vector2] = [
	Vector2(-1.35, -0.69), Vector2(-1.35, 0.69), Vector2(1.35, -0.69), Vector2(1.35, 0.69)
]

var _start: int = -1
var _age: int = 0
var _angle: float = 0.0
var _calm: bool = false
var _travel: Vector2
var _swing: float
var _settled: DentTyrePrint


func _ready() -> void:
	z_as_relative = false
	z_index = RenderLayers.z(&"actors") - 2
	hide()


func follow(fling: DentCarFling, tick: int, calm: bool) -> void:
	var changed: bool = _start != fling.start_tick
	_start = fling.start_tick
	if changed:
		_settled = null
	var last: int = _age
	var was_visible: bool = visible
	_age = tick - fling.start_tick
	visible = fling.start_tick >= 0 and fling.from != fling.to and alpha_at(_age) > 0.0
	if not visible:
		return
	position = fling.from * PPM
	rotation = fling.head0.angle()
	var dir: Vector2 = fling.from.direction_to(fling.to)
	_angle = fling.head0.angle_to(dir)
	var travel: Vector2 = (fling.to - fling.from).rotated(-rotation)
	if _travel != travel:
		changed = true
		_settled = null
	_travel = travel
	_swing = fling.head0.angle_to(DentCarFling.heading(fling.head0, dir, 1.0))
	var still: bool = _calm
	_calm = calm or MotionPolicy.reduced()
	modulate.a = alpha_at(_age)
	var moving: bool = not _calm and last < STOP and _age != last
	if changed or not was_visible or _calm != still or _age < last or moving:
		queue_redraw()


static func alpha_at(age: int) -> float:
	if age < 0:
		return 0.0
	return 1.0 - smoothstep(HANG, HANG + FADE, float(age))


## Start on the wheel facing the throw. Roll back across the empty bay as the cap wobbles.
static func roll(age: int, turn: float) -> Vector2:
	var k: float = clampf(float(age) / STOP, 0.0, 1.0)
	var side: float = -1.0 if sin(turn) < 0.0 else 1.0
	var x: float = -1.37 + 3.1 * (1.0 - pow(1.0 - k, 2.0))
	return Vector2(x, side * (0.75 - 1.25 * k + 0.22 * sin(k * TAU)))


static func bounce(age: int) -> float:
	# Equal downward acceleration. Each impact returns less energy.
	if age <= 0 or age >= BOUNCE:
		return 0.0
	var from: int = 0 if age < 22 else (22 if age < 36 else 36)
	var to: int = 22 if age < 22 else (36 if age < 36 else BOUNCE)
	return 0.0067 * (age - from) * (to - age)


## Follow all four tyres through the first third of the actual k-squared
## throw, including the body's turn toward the nearer end. In the air the
## tracks stop and the speed lines take over.
static func tyre_at(start: Vector2, travel: Vector2, turn: float, k: float) -> Vector2:
	return start.rotated(turn * clampf(2.0 * k, 0.0, 1.0)) + travel * k * k


func _draw() -> void:
	var release: float = 1.0 if _calm else smoothstep(0.0, 6.0, float(_age))
	var dust: float = 0.0 if _calm else 1.0 - smoothstep(7.0, 25.0, float(_age))
	_tracks(release).draw(self)
	if dust > 0.0:
		for wheel: Vector2 in TYRES:
			_kick(wheel, dust)
	if not _calm:
		_hubcap()


## Once the tyres leave the ground only the hubcap needs to move.
func _tracks(release: float) -> DentTyrePrint:
	if release >= 1.0 and _settled != null:
		return _settled
	var tracks: DentTyrePrint = DentTyrePrint.new()
	for wheel: Vector2 in TYRES:
		_track(wheel, release, tracks)
	if release >= 1.0:
		_settled = tracks
	return tracks


func _track(wheel: Vector2, release: float, tracks: DentTyrePrint) -> void:
	var pull: Vector2 = tyre_at(wheel, _travel, _swing, 0.07) - wheel
	var lead: Vector2 = pull.normalized() if pull.length() > 0.001 else Vector2.RIGHT
	var path: PackedVector2Array = [(wheel - lead * 0.28) * PPM]
	for i: int in 7:
		var ratio: float = float(i) * release * 0.055
		var point: Vector2 = tyre_at(wheel, _travel, _swing, ratio)
		if path[-1].distance_squared_to(point * PPM) > 0.5:
			@warning_ignore("return_value_discarded")
			path.append(point * PPM)
	tracks.paths.append(path)
	var count: float = float(path.size() - 1)
	for i: int in range(1, path.size()):
		tracks.scrape(path[i - 1], path[i], (i - 1.0) / count, i / count)


func _kick(wheel: Vector2, dust: float) -> void:
	var from: Vector2 = tyre_at(wheel, _travel, _swing, 0.11)
	var v: Vector2 = Vector2.from_angle(_angle)
	draw_set_transform((from - v * (1.0 - dust) * 0.74) * PPM, _angle)
	var width: float = (1.45 - dust * 0.62) * PPM
	var rect: Rect2 = Rect2(-Vector2.ONE * width, Vector2.ONE * 2.0 * width)
	draw_texture_rect(DentDropMarks.PUFF, rect, false, Color(1, 1, 1, dust * 0.73))


func _hubcap() -> void:
	var at: Vector2 = roll(_age, _angle) * PPM
	var lift: float = bounce(_age)
	var k: float = clampf(float(_age) / STOP, 0.0, 1.0)
	var r: float = PPM * 0.35
	var up: Vector2 = Vector2.UP.rotated(-rotation)
	draw_set_transform(at, -rotation, Vector2(1.0, 0.5))
	draw_circle(Vector2.ZERO, r, Color(INK, 0.65 - lift * 0.4), true, -1.0, true)
	# Roll forward with the horizontal run. The old five full turns made
	# five spokes travel backwards at street scale.
	var spin: float = (at.x + 1.37 * PPM) / r
	if cos(rotation) < -0.01:
		spin = -spin
	var wobble: float = 0.59 * (1.0 - k) * sin(18.0 * PI * k * k + k * 5.0)
	var squash: float = lerpf(0.57, 0.91, k) + wobble * 0.28
	var hub: float = 0.35 - 0.24 * smoothstep(0.67, 1.0, k)
	draw_set_transform(at + up * (hub + lift) * PPM, wobble, Vector2(squash, 1.0))
	draw_circle(Vector2.ZERO, r, INK, true, -1.0, true)
	draw_circle(Vector2.ZERO, r * 0.82, CHROME, true, -1.0, true)
	draw_circle(Vector2.ZERO, r * 0.55, INK, true, -1.0, true)
	draw_circle(Vector2.ZERO, r * 0.24, CHROME, true, -1.0, true)
	draw_arc(Vector2.ZERO, r * 0.69, spin, spin + 1.9, 8, Color.WHITE, 2.0, true)
	for i: int in 5:
		var spoke: Vector2 = Vector2.from_angle(spin + i * TAU / 5.0) * r * 0.59
		draw_line(Vector2.ZERO, spoke, CHROME, 1.65, true)
