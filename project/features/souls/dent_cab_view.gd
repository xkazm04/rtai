class_name DentCabView
extends Node2D
## The driver in the brackets. Dent's spectral rig leans forward to catch the wheel.
## On the press the car loads its springs, then pulls away from its own ink shadow.
## Only the drawing moves. DentCarFling owns the body's true position and the ram tick.

const FLAG: String = "--dent-n41"
const PPM: float = SimConst.PX_PER_M
const INK: Color = Color(0.09, 0.08, 0.07)
const GLOW: Color = Color(0.33, 1.0, 0.87)
const ARRIVE: int = 12

## Where the card of his car is put (m), up in the air with it.
var at_m: Vector2 = Vector2.ZERO
var _driver: DentCabPilot = DentCabPilot.new()
var _target: VehicleBody = null
var _since: int = -1
var _charge: float = 0.0
var _glint: float = 0.0


func _init() -> void:
	add_child(_driver)
	hide()


## Offset from the ground point in metres, first down onto the wheels, then up into the throw.
static func suspension(k: float) -> float:
	var squat: float = smoothstep(0.0, 0.14, k) * (1.0 - smoothstep(0.17, 0.30, k))
	var air: float = clampf((k - 0.20) / 0.80, 0.0, 1.0)
	var parabola: float = 4.0 * air * (1.0 - air)
	return 0.22 * squat - 0.58 * parabola


static func body_at(car: VehicleBody, fling: DentCarFling, tick: int) -> Vector2:
	if fling.car != car or MotionPolicy.reduced():
		return car.pos
	var k: float = DentCarFling.progress(tick, fling.start_tick, fling.land_tick)
	return car.pos + Vector2.DOWN * suspension(k)


## Hand off to the full-sized apparition at Rivet over its actual fade-in.
static func driver_alpha(since_press: int) -> float:
	return 1.0 - smoothstep(0.0, GhostDeployBody.APPEAR_TICKS, float(since_press))


## The driver's sheet is decoded (GhostDeployWarm waits for it).
func ready_to_show() -> bool:
	return _driver.ready_to_show()


## A nearest-car change can precede commitment by only two ticks. Keep
## the existing reach and accelerate it into the wheel on the press.
static func buckle(age: int, pressing: int) -> float:
	var reach: float = smoothstep(0.0, ARRIVE, float(age))
	return lerpf(reach, 1.0, smoothstep(0.0, 4.0, float(pressing)))


## One actor for both preview and commitment. No hold on losing a target, even mid-fade.
func follow(car: VehicleBody, ghost: GhostDeploy, tick: int, calm: bool) -> void:
	if car != _target or tick < _since:
		_target = car
		_since = tick
	visible = car != null and car.state != VehicleBody.State.WRECK and not car.seated
	if not visible:
		return
	var fling: DentCarFling = ghost.dump.fling
	calm = calm or MotionPolicy.reduced()
	at_m = body_at(car, fling, tick) if car.soul_hijacked else car.pos
	var age: int = tick - _since
	var committed: bool = ghost.form == DentStage.GHOST and ghost.dump.pending()
	var pressing: int = tick - ghost.start_tick if committed else 0
	var seat: float = 1.0 if calm else buckle(age, pressing)
	_charge = 1.0 if committed else 0.0
	var wave: float = 0.0 if calm else sin(float(age) * TAU / 84.0)
	_glint = 0.68 + wave * 0.18 + _charge * 0.3
	position = body_at(car, fling, tick) * PPM
	rotation = car.head.angle()
	# The tilted card shows its roof slightly north of the shadow.
	position += ViewMode.shared().lift_px(1.0)
	modulate.a = 0.78 + seat * (0.22 if committed else 0.19)
	_driver.modulate.a = driver_alpha(pressing)
	_driver.visible = _driver.modulate.a > 0.0
	if _driver.visible:
		_driver.drive(car, seat, wave)
	queue_redraw()


func _draw() -> void:
	if _driver.visible:
		_window(_driver.position, _driver.modulate.a)
	for side: float in [-1.0, 1.0]:
		var a: Vector2 = Vector2(1.91, 0.60 * side) * PPM
		var b: Vector2 = a + Vector2(0.25 + 0.67 * _charge, side * 0.07) * PPM
		draw_line(a, b, Color(INK, 0.8), 5.0, true)
		draw_line(a, b, Color(GLOW, _glint), 2.5, true)


func _window(wheel: Vector2, alpha: float) -> void:
	var lip: PackedVector2Array = [
		Vector2(-1.30, -0.32),
		Vector2(-1.12, -0.58),
		Vector2(-0.25, -0.58),
		Vector2(0.19, -0.47),
		Vector2(0.29, -0.22),
		Vector2(0.31, 0.14),
		Vector2(0.20, 0.44),
		Vector2(-0.28, 0.54),
		Vector2(-1.12, 0.54),
		Vector2(-1.30, 0.34),
		Vector2(-1.30, -0.32),
	]
	for i: int in lip.size():
		lip[i] = wheel + lip[i] * PPM
	draw_colored_polygon(lip, Color(0.01, 0.10, 0.09, alpha * 0.85))
	draw_polyline(lip, Color(INK, alpha), 3.0, true)
	draw_polyline(lip.slice(2, 8), Color(GLOW, alpha * 0.58), 1.5, true)
