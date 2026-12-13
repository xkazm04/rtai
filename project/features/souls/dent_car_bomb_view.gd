class_name DentCarBombView
extends Node2D
## n39 ghosts, round 2: the car Dent's drop sets off (DentCarBomb), as a blast. For BURST_TICKS
## a jagged fireball swells at the car (amber outside, cream inside, an ink rim) and burns
## down, and an ink ring runs out to the blast's reach. Amber is fire; no teal, no red. The
## wreck's own flame and the bodies are the vehicles and impact lanes'. View only; a child of
## GhostDeployView.

const AMBER: Color = DentStrap.AMBER
const HOT: Color = Color(1.0, 0.97, 0.86)
const INK: Color = Color(0.09, 0.08, 0.07)
const BURST_TICKS: int = 26
const POINTS: int = 11

## The deploy view this draws under (its stage is the one drawn).
var host: GhostDeployView


func _process(_delta: float) -> void:
	var bomb: DentCarBomb = host.stage.pilot.ghosts.deploy.dump.car_bomb
	visible = bomb.last_tick >= 0 and host.stage.tick - bomb.last_tick < BURST_TICKS
	if visible:
		queue_redraw()


## 0 on the blast's tick, 1 when the burst is over.
static func burst_k(age: int) -> float:
	return clampf(float(age) / BURST_TICKS, 0.0, 1.0)


func _draw() -> void:
	var bomb: DentCarBomb = host.stage.pilot.ghosts.deploy.dump.car_bomb
	var ppm: float = SimConst.PX_PER_M
	var k: float = burst_k(host.stage.tick - bomb.last_tick)
	var c: Vector2 = bomb.last_at * ppm
	var reach: float = bomb.last_m * ppm * (1.0 - pow(1.0 - k, 3.0))
	draw_arc(c, reach, 0.0, TAU, 56, Color(INK, 1.0 - k), lerpf(11.0, 2.0, k), true)
	draw_arc(c, reach, 0.0, TAU, 56, Color(AMBER, 0.8 * (1.0 - k)), lerpf(5.0, 1.0, k), true)
	if host.reduced_motion:
		return
	var body: float = bomb.last_m * ppm * 0.62 * sin(minf(k * 2.2, 1.0) * PI * 0.5)
	_star(c, body * 1.08, Color(INK, 0.9 * (1.0 - k)), 0.3)
	_star(c, body, Color(AMBER, 1.0 - k * k), 0.3)
	_star(c, body * 0.55, Color(HOT, 1.0 - k), 1.1)


## A jagged burst of POINTS spikes, `r` px to its tips, turned by `turn` radians.
func _star(c: Vector2, r: float, col: Color, turn: float) -> void:
	if r < 2.0:
		return
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in POINTS * 2:
		var reach: float = r if i % 2 == 0 else r * (0.55 + 0.12 * sin(i * 2.7))
		@warning_ignore("return_value_discarded")
		pts.append(c + Vector2.from_angle(turn + TAU * i / (POINTS * 2)) * reach)
	draw_colored_polygon(pts, col)
