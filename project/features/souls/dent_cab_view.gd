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

var _driver: DentSpectralTop = DentSpectralTop.new()
var _hover: GhostHover = GhostHover.new(GhostHoverRow.of(DentStage.GHOST))
var _target: VehicleBody = null
var _since: int = -1
var _charge: float = 0.0
var _glint: float = 0.0


func _init() -> void:
	_driver.steer = DentStringSteer.new()
	add_child(_driver)
	hide()


## Offset from the ground point in metres, first down onto the wheels, then up into the throw.
static func suspension(k: float) -> float:
	var squat: float = smoothstep(0.0, 0.16, k) * (1.0 - smoothstep(0.16, 0.34, k))
	var lift: float = smoothstep(0.2, 0.48, k) * (1.0 - smoothstep(0.54, 1.0, k))
	return 0.16 * squat - 0.40 * lift


static func body_at(car: VehicleBody, fling: DentCarFling, tick: int) -> Vector2:
	if fling.car != car or MotionPolicy.reduced():
		return car.pos
	var k: float = DentCarFling.progress(tick, fling.start_tick, fling.land_tick)
	return car.pos + Vector2.DOWN * suspension(k)


## Hand off to the full-sized apparition at Rivet over its actual fade-in.
static func driver_alpha(since_press: int) -> float:
	return 1.0 - smoothstep(0.0, GhostDeployBody.APPEAR_TICKS, float(since_press))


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
	var age: int = tick - _since
	var committed: bool = ghost.form == DentStage.GHOST and ghost.dump.pending()
	var seat: float = 1.0 if calm or committed else smoothstep(0.0, ARRIVE, float(age))
	_charge = 1.0 if committed else 0.0
	var wave: float = 0.0 if calm else sin(float(age) * TAU / 84.0)
	_glint = 0.68 + wave * 0.18 + _charge * 0.3
	position = body_at(car, fling, tick) * PPM
	rotation = car.head.angle()
	# The tilted card shows its roof slightly north of the shadow.
	position += Vector2.UP * (0.32 if not ViewMode.shared().is_flat() else 0.0) * PPM
	modulate.a = (0.40 + seat * 0.45) if not committed else 1.0
	_driver.modulate.a = driver_alpha(tick - ghost.start_tick) if committed else 1.0
	_driver.visible = _driver.modulate.a > 0.0
	_driver.position = Vector2(-0.88 * (1.0 - seat) + 0.07 * wave, 0.0) * PPM
	_driver.scale = Vector2.ONE * (1.36 - 0.15 * seat + 0.12 * _charge)
	_driver.steer.turn = 0.32 * wave
	_driver.pose(_hover, DentSpectralDrawn.Pose.STEER, -1, to_global(Vector2.RIGHT * PPM * 2.8), 1)
	queue_redraw()


func _draw() -> void:
	# Dark windshield behind the driver so pale roof paint never washes out the hands.
	var cab: Rect2 = Rect2(Vector2(-1.06, -0.57) * PPM, Vector2(2.28, 1.14) * PPM)
	if _driver.visible:
		draw_rect(cab, Color(0.01, 0.17, 0.16, _driver.modulate.a * 0.57))
	# Two raking sidelights, plus a short rim of glass around the hands.
	for side: float in [-1.0, 1.0]:
		var a: Vector2 = Vector2(1.91, 0.60 * side) * PPM
		var b: Vector2 = a + Vector2(0.42 + 0.48 * _charge, side * 0.07) * PPM
		draw_line(a, b, Color(INK, 0.8), 6.0, true)
		draw_line(a, b, Color(GLOW, _glint), 3.0, true)
		var rear: Vector2 = Vector2(-1.25, 0.59 * side) * PPM
		var front: Vector2 = Vector2(1.22, 0.59 * side) * PPM
		draw_line(rear, front, Color(GLOW, 0.38 + 0.2 * _charge), 1.5, true)
	if not _driver.visible:
		return
	draw_arc(Vector2(0.96, 0.0) * PPM, 0.43 * PPM, -PI, PI, 20, INK, 4.0, true)
	draw_arc(Vector2(0.96, 0.0) * PPM, 0.43 * PPM, -PI, PI, 20, GLOW, 1.5, true)
