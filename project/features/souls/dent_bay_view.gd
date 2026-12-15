class_name DentBayView
extends Node2D
## What the curb remembers after a throw. The fling retains the pickup point, heading
## and start tick after landing, so this also works if a drawn frame skipped the launch.
## The tyre rips and the cap are on the ground, below fighters and their reaction poses.

const PPM: float = SimConst.PX_PER_M
const INK: Color = Color(0.09, 0.08, 0.07)
const CHROME: Color = Color(0.83, 0.76, 0.61)
const HANG: int = 92
const FADE: int = 48
const BOUNCE: int = 44
const STOP: int = 72

var _age: int = 0
var _angle: float = 0.0
var _calm: bool = false


func _ready() -> void:
	z_as_relative = false
	z_index = RenderLayers.z(&"actors") - 2
	hide()


func follow(fling: DentCarFling, tick: int, calm: bool) -> void:
	_age = tick - fling.start_tick
	visible = fling.start_tick >= 0 and fling.from != fling.to and alpha_at(_age) > 0.0
	if not visible:
		return
	position = fling.from * PPM
	rotation = fling.head0.angle()
	_angle = fling.head0.angle_to(fling.to - fling.from)
	_calm = calm or MotionPolicy.reduced()
	modulate.a = alpha_at(_age)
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
	var k: float = clampf(float(age) / BOUNCE, 0.0, 1.0)
	return 1.28 * absf(sin(PI * (k + 2.0 * k * k))) * (1.0 - k)


func _draw() -> void:
	var dust: float = 1.0 - smoothstep(5.0, 30.0, float(_age))
	var v: Vector2 = Vector2.from_angle(_angle)
	for side: float in [-1.0, 1.0]:
		var axle: Vector2 = Vector2(side * 1.35, 0.0) * PPM
		var grow: float = 1.0 if _calm else smoothstep(0.0, 9.0, float(_age))
		# Two short scores per axle, running along the actual direction of departure.
		for tyre: float in [-1.0, 1.0]:
			var p: Vector2 = axle + Vector2(0, tyre * 0.69) * PPM
			draw_set_transform(p, _angle)
			var mark: Rect2 = Rect2(-0.3, -0.21, 0.36 + grow * 1.4, 0.42)
			draw_texture_rect(
				DentDropMarks.SCUFF, Rect2(mark.position * PPM, mark.size * PPM), false
			)
		if dust > 0.0 and not _calm:
			draw_set_transform(axle - v * (1.0 - dust) * PPM, _angle)
			var width: float = (2.1 - dust) * PPM
			var rect: Rect2 = Rect2(-Vector2.ONE * width, Vector2.ONE * 2.0 * width)
			draw_texture_rect(DentDropMarks.PUFF, rect, false, Color(1, 1, 1, dust * 0.85))
	if not _calm:
		_hubcap()


func _hubcap() -> void:
	var at: Vector2 = roll(_age, _angle) * PPM
	var lift: float = bounce(_age)
	var k: float = clampf(float(_age) / STOP, 0.0, 1.0)
	var r: float = PPM * 0.31
	var up: Vector2 = Vector2.UP.rotated(-rotation)
	draw_set_transform(at, -rotation, Vector2(1.0, 0.5))
	draw_circle(Vector2.ZERO, r, Color(INK, 0.65 - lift * 0.4), true, -1.0, true)
	var spin: float = (1.0 - k) * (1.0 - k) * 5.0 * TAU
	var wobble: float = (1.0 - k) * sin(18.0 * PI * k * k + k * 5.0)
	var squash: float = lerpf(0.38, 0.94, k) + wobble * 0.18
	draw_set_transform(at + up * (0.11 + lift) * PPM, wobble, Vector2(squash, 1.0))
	draw_circle(Vector2.ZERO, r, INK, true, -1.0, true)
	draw_circle(Vector2.ZERO, r * 0.82, CHROME, true, -1.0, true)
	draw_circle(Vector2.ZERO, r * 0.49, INK, true, -1.0, true)
	draw_arc(Vector2.ZERO, r * 0.62, spin, spin + 1.9, 8, Color.WHITE, 2.0, true)
	for i: int in 3:
		var spoke: Vector2 = Vector2.from_angle(spin + i * TAU / 3.0) * r * 0.48
		draw_line(Vector2.ZERO, spoke, CHROME, 1.5, true)
