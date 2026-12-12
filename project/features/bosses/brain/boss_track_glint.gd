class_name BossTrackGlint
extends Node2D
## Two short inked highlights against the shoulder that noticed the movement.
## Render only. The bearing was sampled on the cue tick. Never point a locked
## weapon at a new position, and never paint anything at the target.

const FRONT: int = 3

var fight: BossFight
var _ink: Color = PaletteTokens.shared().color(&"ink")
var _paper: Color = PaletteTokens.shared().color(&"paper")


static func of(f: BossFight) -> BossTrackGlint:
	var glint: BossTrackGlint = BossTrackGlint.new()
	glint.fight = f
	glint.z_index = FRONT
	return glint


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var a: BossTrackReflex = fight.track.reflex
	if not a.live(fight):
		return
	var k: float = float(fight.now() - a.at) / BossTrackReflex.SPAN
	var px: float = BossView.INK_PX_PER_M
	var radius: float = fight.body.radius_m
	var base: Vector2 = fight.body.pos * px
	var h: float = clampf(radius * 1.15, 1.0, 2.4)
	var world: Vector2 = to_global(base)
	var centre: Vector2 = to_local(world + ViewMode.shared().lift_at(world, h))
	var dir: Vector2 = a.bearing
	var at: Vector2 = centre + dir * px * (0.66 * radius + 0.30 * k)
	var size: float = px * (1.0 - k * k)
	_streak(at, dir.rotated(-0.25), size * 0.67)
	_streak(at - dir.orthogonal() * px * 0.23, dir.rotated(0.18), size * 0.41)


func _streak(at: Vector2, axis: Vector2, length_px: float) -> void:
	var tip: Vector2 = at + axis * length_px
	draw_line(at, tip, _ink, 0.29 * length_px + 2.0, true)
	draw_line(at + axis, tip - axis, _paper, 0.16 * length_px + 0.5, true)
