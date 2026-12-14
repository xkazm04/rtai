class_name NewFoeMarks
extends Node2D
## The code-drawn marks under and beside a new kind's card: its contact shadow (which stays on
## the ground while a pouncer is in the air), the winch's cable and hook and the lobber's canister
## with its own shadow. Drawn in the card's
## parent space (the card hands it the inverse of its own transform).

const SHADOW: Color = Color(0.05, 0.05, 0.06, 0.28)
const CABLE_INK: Color = Color("#17171a")
const CABLE_STEEL: Color = Color("#8f9197")
## Height (m) the cable leaves the arm and meets Rivet's chest at.
const ARM_LIFT_M: float = 0.85
const CATCH_LIFT_M: float = 0.7
## Slack of a flying or returning cable, as a share of its length.
const SAG: float = 0.08
## n40 foes: a broken winch lets its cable go: the hook drops to the ground, the line hangs.
const DROP_SAG: float = 0.3
const SEGMENTS: int = 10
const GLINT: Color = Color("#f4ecd2")
const GLINT_R: float = 11.0
const SHELL_CREAM: Color = Color("#e4d8b4")
const SHELL_R: float = 10.0
## The top of the canister's arc over the ground.
const SHELL_LIFT_M: float = 3.2

var shadow_r: float = 0.0
var _line: PackedVector2Array = PackedVector2Array()
var _taut: bool = false
var _glint_r: float = 0.0
var _glint_at: Vector2 = Vector2.ZERO
## The lobber's canister in the air: its ground point (px), its height (px), z < 0 = none.
var _shell: Vector3 = Vector3(0.0, 0.0, -1.0)


## Reads the winch's hook this frame (no cable for any other kind, or with the hook home);
## `dropped`: the winch is broken and the cable lies slack on the ground.
func cable(card: Sprite2D, h: Fighter, brain: WinchBrain, dropped: bool = false) -> void:
	var had: bool = not _line.is_empty()
	_line.clear()
	if brain != null and brain.hook_out and h.alive():
		var ppm: float = SimConst.PX_PER_M
		var from: Vector2 = (
			(h.pos + brain.aim * WinchBrain.HAND_M) * ppm - Vector2(0.0, ARM_LIFT_M * ppm)
		)
		var lift: float = CATCH_LIFT_M if brain.latched else ARM_LIFT_M
		lift = 0.0 if dropped else lift
		var to: Vector2 = brain.hook_at * ppm - Vector2(0.0, lift * ppm)
		_taut = brain.latched and not dropped
		var sag: float = 0.0 if _taut else from.distance_to(to) * (DROP_SAG if dropped else SAG)
		@warning_ignore("return_value_discarded")
		_line.resize(SEGMENTS + 1)
		for i: int in SEGMENTS + 1:
			var t: float = float(i) / SEGMENTS
			_line[i] = from.lerp(to, t) + Vector2(0.0, sin(PI * t) * sag)
	visible = card.visible
	if had or not _line.is_empty():
		queue_redraw()


## Reads the lobber's canister this frame: a point on the ground and how high over it;
## `held` (n40 foes): its lobber is stunned or broken, so a canister that has arrived lies on the
## street (it bursts when its lobber is stepped again) instead of hanging in the air.
func shell(card: Sprite2D, brain: LobberBrain, tick: int, held: bool = false) -> void:
	var had: bool = _shell.z >= 0.0
	_shell.z = -1.0
	if brain != null and card.visible:
		var at: Vector3 = brain.shell_at(tick)
		if at.z >= 0.0:
			var ppm: float = SimConst.PX_PER_M
			var rest_m: float = 0.15 if held and at.z >= 1.0 else 0.6
			_shell = Vector3(
				at.x * ppm, at.y * ppm, sin(PI * at.z) * SHELL_LIFT_M * ppm + rest_m * ppm
			)
	if had or _shell.z >= 0.0:
		queue_redraw()


func _draw_shell() -> void:
	var ground: Vector2 = Vector2(_shell.x, _shell.y)
	var at: Vector2 = ground - Vector2(0.0, _shell.z)
	draw_set_transform(ground, 0.0, Vector2(1.0, 0.5))
	draw_circle(Vector2.ZERO, SHELL_R * 1.3, SHADOW)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_circle(at, SHELL_R + 2.0, CABLE_INK)
	draw_circle(at, SHELL_R, SHELL_CREAM)
	draw_line(at - Vector2(SHELL_R, 0.0), at + Vector2(SHELL_R, 0.0), CABLE_INK, 3.0)


## The lock glint: a cream four-point star on the body (never on the floor) for the ticks the aim
## is locked, as the guns' muzzle glint does; `at` is the head in the card's parent space.
func glint(at: Vector2, on: bool, tick: int) -> void:
	var had: bool = _glint_r > 0.0
	_glint_r = (GLINT_R + 2.5 * sin(tick * 0.9)) if on else 0.0
	_glint_at = at
	if had or on:
		queue_redraw()


func _draw_glint() -> void:
	var star: PackedVector2Array = PackedVector2Array()
	@warning_ignore("return_value_discarded")
	star.resize(9)
	for i: int in 9:
		var r: float = _glint_r if i % 2 == 0 else _glint_r * 0.3
		star[i] = _glint_at + Vector2.UP.rotated(i * PI / 4.0) * r
	draw_colored_polygon(star.slice(0, 8), GLINT)
	draw_polyline(star, CABLE_INK, 1.5)


func _draw() -> void:
	if _glint_r > 0.0:
		_draw_glint()
	if _shell.z >= 0.0:
		_draw_shell()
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
