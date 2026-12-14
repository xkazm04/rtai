class_name SnapperNeck
extends Node2D
## What the snapper's open jaw lets fly: a steel clamp on a lattice of crossed struts (lazy
## tongs), drawn from its mouth to the clamp, open in flight and shut on a catch. An effect of
## the strike, like the winch's cable; the body, its jaw and its poses are the generated card
## (the gaping pose while the clamp flies, the braced pose while it holds).

const INK: Color = Color("#17171a")
const STEEL: Color = Color("#8f9197")
## Where the mouth is on the card, ahead of the feet and above the ground (metres): while the
## clamp flies (the gaping pose) and while it holds (the braced pose, jaw low and forward).
const MOUTH_FLY: Vector2 = Vector2(0.55, 1.45)
const MOUTH_HOLD: Vector2 = Vector2(1.05, 0.45)
## n40 foes: the broken drawing's jaw rests on the street ahead of it.
const MOUTH_DOWN: Vector2 = Vector2(0.9, 0.25)
## The clamp flies this high and holds a caught Rivet this high (metres).
const LIFT_M: float = 1.0
const CATCH_LIFT_M: float = 0.7
const CELLS: int = 6
const HALF_W: float = 6.0
const CLAMP_PX: float = 18.0
const OPEN_RAD: float = 0.7
const SHUT_RAD: float = 0.14

var _from: Vector2 = Vector2.ZERO
var _to: Vector2 = Vector2.ZERO
var _out: bool = false
var _shut: bool = false


## Reads the snapper's clamp this frame (nothing to draw with it home); `dropped`: the snapper
## is broken and the tongs sag to the ground, the clamp lying open on it (n40 foes).
func read(card: Sprite2D, h: Fighter, brain: SnapperBrain, dropped: bool = false) -> void:
	var was: bool = _out
	_out = brain != null and brain.jaw_out and h.alive()
	if _out:
		var ppm: float = SimConst.PX_PER_M
		var mouth: Vector2 = MOUTH_HOLD if brain.holding else MOUTH_FLY
		mouth = MOUTH_DOWN if dropped else mouth
		var lift: float = CATCH_LIFT_M if brain.holding else LIFT_M
		lift = 0.0 if dropped else lift
		_from = (h.pos + brain.aim * mouth.x) * ppm - Vector2(0.0, mouth.y * ppm)
		_to = brain.jaw_at * ppm - Vector2(0.0, lift * ppm)
		_shut = brain.holding and not dropped
	visible = card.visible
	if was or _out:
		queue_redraw()


func _draw() -> void:
	var span: Vector2 = _to - _from
	if not _out or span.length() < 2.0:
		return
	var dir: Vector2 = span.normalized()
	var side: Vector2 = dir.orthogonal() * HALF_W
	var a: PackedVector2Array = PackedVector2Array()
	var b: PackedVector2Array = PackedVector2Array()
	@warning_ignore("return_value_discarded")
	a.resize(CELLS + 1)
	@warning_ignore("return_value_discarded")
	b.resize(CELLS + 1)
	for i: int in CELLS + 1:
		var at: Vector2 = _from + span * (float(i) / CELLS)
		var off: Vector2 = side if i % 2 == 0 else -side
		a[i] = at + off
		b[i] = at - off
	for strut: PackedVector2Array in [a, b]:
		draw_polyline(strut, INK, 5.5)
		draw_polyline(strut, STEEL, 2.2)
	var gape: float = SHUT_RAD if _shut else OPEN_RAD
	for turn: float in [-gape, gape]:
		var tip: Vector2 = _to + dir.rotated(turn) * CLAMP_PX
		var hook: Vector2 = tip + dir.rotated(-signf(turn) * 1.2) * 7.0
		draw_polyline(PackedVector2Array([_to, tip, hook]), INK, 8.0)
		draw_polyline(PackedVector2Array([_to, tip, hook]), STEEL, 3.5)
	draw_circle(_to, 5.5, INK)
	draw_circle(_to, 3.0, STEEL)
