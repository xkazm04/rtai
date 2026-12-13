class_name DentFuseView
extends Node2D
## n39 ghosts, round 2: the fuse on the seized car's own body (DentFuse). A faint amber ring
## stands at the size a full fuse would blow (the live ring of DentOverload grows toward it),
## the car rattles harder as the fuse grows (ink shake marks at its four corners), its bonnet
## pulses amber and cream faster and faster, the tick it arms flashes once ("the command blows
## it now"), and through the last ticks before it goes by itself the whole ring flashes.
## Amber is fire, cream its core; no teal here. View only; a child of GhostDeployView.

const AMBER: Color = DentStrap.AMBER
const HOT: Color = Color(1.0, 0.97, 0.86)
const INK: Color = Color(0.09, 0.08, 0.07)
const ARM_FLASH_TICKS: int = 10
const LAST_K: float = 0.85
const CAR_HALF: Vector2 = Vector2(2.3, 0.95)

## The deploy view this draws under (its stage is the one drawn).
var host: GhostDeployView
var _armed_at: int = -1
var _was_armed: bool = false


func _process(_delta: float) -> void:
	var dent: DentStage = host.stage.pilot.ghosts.dent
	var held: bool = dent != null and dent.fuse.enabled and dent.car != null
	var armed: bool = held and dent.heat >= dent.num(&"arm_k")
	if armed and not _was_armed:
		_armed_at = host.stage.tick
	_was_armed = armed
	visible = held
	if held:
		queue_redraw()


## Ticks between two bonnet pulses at fuse growth `k` (slow when it arms, a flutter when full).
static func pulse_ticks(k: float) -> int:
	return roundi(lerpf(26.0, 5.0, clampf(k, 0.0, 1.0)))


## The corner marks' swing (m) at heat 0..1: a tremble that becomes a rattle.
static func rattle_m(heat: float) -> float:
	return lerpf(0.02, 0.14, clampf(heat, 0.0, 1.0))


func _draw() -> void:
	var dent: DentStage = host.stage.pilot.ghosts.dent
	if dent == null or dent.car == null:
		return
	var ppm: float = SimConst.PX_PER_M
	var tick: int = host.stage.tick
	var c: Vector2 = dent.car.pos * ppm
	var k: float = dent.fuse.grown(dent)
	var most: float = dent.num(&"blast_radius_m") * dent.fuse.tuning.fuse_max_k * ppm
	_ring(c, most, Color(AMBER, 0.3), 2.0, 48)
	if k >= LAST_K and (tick / 3) % 2 == 0:
		_ring(c, dent.fuse.radius_m(dent) * ppm, Color(HOT, 0.9), 5.0, 1)
	var age: int = tick - _armed_at
	if _armed_at >= 0 and age < ARM_FLASH_TICKS:
		var fade: float = 1.0 - float(age) / ARM_FLASH_TICKS
		var r: float = dent.fuse.radius_m(dent) * ppm * (1.0 + 0.25 * (1.0 - fade))
		_ring(c, r, Color(INK, 0.6 * fade), 9.0 * fade + 2.0, 1)
		_ring(c, r, Color(HOT, fade), 5.0 * fade + 1.0, 1)
	if dent.heat >= dent.num(&"arm_k"):
		_bonnet(c, dent.car.head, k, tick)
	_rattle(c, dent.car.head.angle(), dent.heat, tick, ppm)


## `dashes` arcs round `c` (1 = a whole circle).
func _ring(c: Vector2, r: float, col: Color, width: float, dashes: int) -> void:
	if dashes <= 1:
		draw_arc(c, r, 0.0, TAU, 64, col, width, true)
		return
	var span: float = TAU / dashes
	for i: int in dashes:
		draw_arc(c, r, span * i, span * (i + 0.45), 4, col, width, true)


func _bonnet(c: Vector2, head: Vector2, k: float, tick: int) -> void:
	var ppm: float = SimConst.PX_PER_M
	var every: int = pulse_ticks(k)
	var beat: float = 1.0 - float(tick % every) / every
	var at: Vector2 = c + head.normalized() * 1.4 * ppm
	var r: float = (0.3 + 0.55 * k) * ppm * (0.7 + 0.3 * beat)
	draw_circle(at, r + 3.0, Color(INK, 0.35 * beat))
	draw_circle(at, r, Color(AMBER, 0.35 + 0.5 * beat))
	draw_circle(at, r * 0.5, Color(HOT, 0.4 + 0.6 * beat))


## Two short ink marks off each corner of the car, swinging with the tick.
func _rattle(c: Vector2, turn: float, heat: float, tick: int, ppm: float) -> void:
	if host.reduced_motion:
		return
	var swing: float = rattle_m(heat) * ppm
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var corner: Vector2 = Vector2(CAR_HALF.x * sx, CAR_HALF.y * sy) * ppm
			var out: Vector2 = Vector2(sx, sy).normalized()
			var phase: float = sin(tick * 1.3 + sx * 1.7 + sy * 0.9)
			for n: int in 2:
				var off: float = (0.18 + 0.16 * n) * ppm + swing * (1.0 + phase)
				var mid: Vector2 = corner + out * off
				var side: Vector2 = out.orthogonal() * (0.16 + 2.0 * rattle_m(heat)) * ppm
				var a: Vector2 = c + (mid - side).rotated(turn)
				var b: Vector2 = c + (mid + side).rotated(turn)
				draw_line(a, b, Color(INK, 0.35 + 0.5 * heat), 2.0 + 2.0 * heat, true)
