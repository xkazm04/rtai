class_name DentBowlView
extends Node2D
## n39 ghosts: the bowl seen. Where a body Dent threw hit a standing man: an ink impact burst,
## a cream ring and a tan dust kick along the knock for a few ticks, in Dent's own ground
## palette (dust, soot and ink, never teal). It is the frame that says "that one was hit by a
## thrown cop".
## View only; a child of GhostDeployView.

const TICKS: int = 20
const DUST: Color = Color(0.72, 0.62, 0.45)
const CREAM: Color = Color(0.96, 0.93, 0.85)
const RAYS: int = 9
const RAY_M: float = 0.9
const FLASH_TICKS: int = 5

## The deploy view this draws under (its stage is the one drawn).
var host: GhostDeployView


func _process(_delta: float) -> void:
	var bowl: DentBowl = host.stage.pilot.ghosts.deploy.dump.bowl
	visible = not bowl.last_at.is_empty() and burst_k(host.stage.tick - bowl.last_tick) > 0.0
	if visible:
		queue_redraw()


## 1 on the bowl's tick, 0 after TICKS.
static func burst_k(age: int) -> float:
	return clampf(1.0 - float(age) / TICKS, 0.0, 1.0) if age >= 0 else 0.0


func _draw() -> void:
	var ppm: float = SimConst.PX_PER_M
	var bowl: DentBowl = host.stage.pilot.ghosts.deploy.dump.bowl
	var k: float = burst_k(host.stage.tick - bowl.last_tick)
	for i: int in bowl.last_at.size():
		var at: Vector2 = bowl.last_at[i] * ppm
		var dir: Vector2 = bowl.last_dir[i]
		var grow: float = 1.0 - k * k
		for r: int in RAYS:
			var ray: Vector2 = dir.rotated((r - (RAYS - 1) * 0.5) * 0.42)
			var from: Vector2 = at + ray * (0.15 + 0.25 * grow) * ppm
			var to: Vector2 = at + ray * (0.15 + RAY_M * grow + 0.2) * ppm
			draw_line(from, to, Color(KerfView.INK, 0.9 * k), 4.5, true)
		draw_circle(at + dir * 0.5 * grow * ppm, (0.25 + 0.45 * grow) * ppm, Color(DUST, 0.5 * k))
		draw_circle(at + dir * 0.9 * grow * ppm, (0.18 + 0.3 * grow) * ppm, Color(DUST, 0.35 * k))
		if host.stage.tick - bowl.last_tick < FLASH_TICKS:
			var ring: float = (0.3 + 0.6 * grow) * ppm
			draw_arc(at, ring, 0.0, TAU, 24, Color(KerfView.INK, 0.8), 6.0, true)
			draw_arc(at, ring, 0.0, TAU, 24, CREAM, 3.0, true)
