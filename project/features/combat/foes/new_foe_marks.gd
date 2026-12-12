class_name NewFoeMarks
extends Node2D
## The code-drawn marks under and beside a new kind's card: its contact shadow (which stays on
## the ground while a pouncer is in the air) and the winch's cable and hook. Drawn in the card's
## parent space (the card hands it the inverse of its own transform).

const SHADOW: Color = Color(0.05, 0.05, 0.06, 0.28)
const CABLE_INK: Color = Color("#17171a")
const CABLE_STEEL: Color = Color("#8f9197")
## Height (m) the cable leaves the arm and meets Rivet's chest at.
const ARM_LIFT_M: float = 0.85
const CATCH_LIFT_M: float = 0.7
## Slack of a flying or returning cable, as a share of its length.
const SAG: float = 0.08
const SEGMENTS: int = 10

var shadow_r: float = 0.0
var _line: PackedVector2Array = PackedVector2Array()
var _taut: bool = false


## Reads the winch's hook this frame (no cable for any other kind, or with the hook home).
func cable(card: Sprite2D, h: Fighter, brain: WinchBrain) -> void:
	var had: bool = not _line.is_empty()
	_line.clear()
	if brain != null and brain.hook_out and h.alive():
		var ppm: float = SimConst.PX_PER_M
		var from: Vector2 = (
			(h.pos + brain.aim * WinchBrain.HAND_M) * ppm - Vector2(0.0, ARM_LIFT_M * ppm)
		)
		var lift: float = CATCH_LIFT_M if brain.latched else ARM_LIFT_M
		var to: Vector2 = brain.hook_at * ppm - Vector2(0.0, lift * ppm)
		_taut = brain.latched
		var sag: float = 0.0 if _taut else from.distance_to(to) * SAG
		@warning_ignore("return_value_discarded")
		_line.resize(SEGMENTS + 1)
		for i: int in SEGMENTS + 1:
			var t: float = float(i) / SEGMENTS
			_line[i] = from.lerp(to, t) + Vector2(0.0, sin(PI * t) * sag)
	visible = card.visible
	if had or not _line.is_empty():
		queue_redraw()


func _draw() -> void:
	if shadow_r > 0.0:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
		draw_circle(Vector2.ZERO, shadow_r, SHADOW)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _line.size() < 2:
		return
	draw_polyline(_line, CABLE_INK, 7.0 if _taut else 6.0)
	draw_polyline(_line, CABLE_STEEL, 2.6)
	var tip: Vector2 = _line[_line.size() - 1]
	var dir: Vector2 = (tip - _line[_line.size() - 2]).normalized()
	var side: Vector2 = dir.orthogonal()
	for spread: float in [-0.9, 0.0, 0.9]:
		var prong: Vector2 = tip + (dir * 13.0 + side * spread * 11.0)
		var back: Vector2 = prong - dir.rotated(spread * 0.8) * 8.0 + side * spread * 5.0
		draw_polyline(PackedVector2Array([tip, prong, back]), CABLE_INK, 7.0)
		draw_polyline(PackedVector2Array([tip, prong, back]), CABLE_STEEL, 3.0)
