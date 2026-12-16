class_name DentFlingView
extends Node2D
## n40 souls: the throw seen (DentCarFling). While the curb car flies to the lane's end: a dust
## kick where it tore off the curb, and speed lines trailing it, ink with a teal core (the soul
## drags it), longer as it gathers speed. The blast on landing is DentCarBombView's.
## View only; a child of GhostDeployView.

const INK: Color = Color(0.09, 0.08, 0.07)
const TEAL: Color = HaulerLook.TEAL
const DUST: Color = Color(0.72, 0.62, 0.45)
const LINES: int = 3
## Across the car (m) between the outer speed lines, and the longest line (m).
const SPREAD_M: float = 1.5
const LINE_M: float = 5.0
const KICK_M: float = 1.6

## The deploy view this draws under (its stage is the one drawn).
var host: GhostDeployView
var _bay: DentBayView


func _ready() -> void:
	if LaunchArgs.on(DentCabView.FLAG):
		z_index = RenderLayers.z(&"actors") - 2  # the hands pass over the wake
		_bay = DentBayView.new()
		add_child(_bay)


func _process(_delta: float) -> void:
	var fling: DentCarFling = host.stage.pilot.ghosts.deploy.dump.fling
	if _bay != null:
		_bay.follow(fling, host.stage.tick, host.reduced_motion)
	visible = fling.car != null or (_bay != null and _bay.visible)
	if visible:
		queue_redraw()


## The speed line's length (m) at throw progress k: the car's speed on its k-squared ease.
static func line_m(k: float) -> float:
	return LINE_M * clampf(2.0 * k, 0.0, 1.0) * clampf(k * 4.0, 0.0, 1.0)


func _draw() -> void:
	var fling: DentCarFling = host.stage.pilot.ghosts.deploy.dump.fling
	if _bay != null and (host.reduced_motion or MotionPolicy.reduced()):
		return
	if fling.car == null or fling.from == fling.to:
		return
	var ppm: float = SimConst.PX_PER_M
	var k: float = DentCarFling.progress(host.stage.tick, fling.start_tick, fling.land_tick)
	var dir: Vector2 = fling.from.direction_to(fling.to)
	var tail: Vector2 = fling.car.pos - dir * VehicleContacts.HALF_L
	var axis: Vector2 = dir
	if _bay != null:
		axis = fling.car.head if dir.dot(fling.car.head) >= 0.0 else -fling.car.head
		var body: Vector2 = DentCabView.body_at(fling.car, fling, host.stage.tick)
		tail = body - axis * (VehicleContacts.HALF_L - 0.18)
	var reach: float = line_m(k)
	for i: int in LINES:
		var off: float = (float(i) / (LINES - 1) - 0.5) * SPREAD_M
		var a: Vector2 = (tail + axis.orthogonal() * off) * ppm
		var len_k: float = 1.0 if i == 1 else 0.7
		var b: Vector2 = a - dir * reach * len_k * ppm
		draw_line(a, b, Color(INK, 0.7), 5.0, true)
		draw_line(a, b, Color(TEAL, 0.85), 2.0, true)
	if _bay != null:
		return  # the tyre puffs replace the dust rings
	var kick: float = 1.0 - k
	if kick > 0.0:
		var r: float = KICK_M * (0.5 + k) * ppm
		draw_arc(fling.from * ppm, r, 0.0, TAU, 24, Color(DUST, 0.8 * kick), 4.0, true)
		draw_arc(fling.from * ppm, r * 0.6, 0.0, TAU, 18, Color(INK, 0.5 * kick), 2.0, true)
