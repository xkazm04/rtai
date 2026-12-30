class_name GhostFormStrip
extends RefCounted
## n45: the soul strip's pictures (GhostFormHud) as layers in the order they were always drawn: the
## plate with the avatars, the cooldown arcs, the strip's own texts, the Madness bar. Each is drawn
## again only when what it shows changed: a cooldown moves its arcs every tick, not every rim, face
## and letter.


class Layer:
	extends Node2D
	var paint: Callable
	var _shown: Array = []

	func look(now: Array) -> void:
		if now != _shown:
			_shown = now
			queue_redraw()

	func _draw() -> void:
		paint.call(self)


var _hud: GhostFormHud
var _faces: Layer
var _arcs: Layer
var _bar: Layer


func _init(hud: GhostFormHud) -> void:
	_hud = hud
	_faces = _layer(_draw_faces, true)
	_arcs = _layer(_draw_arcs, true)
	_bar = _layer(_draw_bar, false)


func _layer(paint: Callable, under: bool) -> Layer:
	var layer: Layer = Layer.new()
	layer.paint = paint
	layer.show_behind_parent = under
	layer.use_parent_material = true
	_hud.add_child(layer)
	return layer


## `place`: the strip's own place and size (GhostFormHud._place).
func look(place: Array) -> void:
	var faces: Array = place.duplicate()
	var arcs: Array = place.duplicate()
	for id: StringName in _hud.shown_chips():
		var cool: float = _hud.cooling.get(id, 0.0)
		var shut: bool = _hud.locked.get(id, false)
		faces.append_array([id, shut, cool > 0.0, GhostLook.spectral(id)])
		arcs.append_array([id, shut, cool])
	_faces.look(faces)
	_arcs.look(arcs)
	_bar.look(place + [_hud.madness_k, _hud.cost_k, _hud.shown_chips().size()])


func _draw_faces(ci: CanvasItem) -> void:
	var l: GhostFormLayout = _hud.layout
	var shown: Array[StringName] = _hud.shown_chips()
	var card: Rect2 = Rect2(_hud.corner(), Vector2(l.card_w(shown.size()), l.card_h))
	ci.draw_style_box(_hud.plate, card.grow(GhostChipNumber.STRIP_GROW))
	for i: int in shown.size():
		_face(ci, shown[i], _hud.chip_at(i))


func _face(ci: CanvasItem, id: StringName, c: Vector2) -> void:
	var cue: GhostRefusalCue = _hud.cue
	if _hud.locked.get(id, false):
		_locked_chip(ci, id, c)
		return
	var on: bool = id == _hud.current
	var r: float = _hud.chip_r(id)
	var ink: float = GhostFormHud.RIM_PX + (GhostFormHud.CURRENT_RIM_PX if on else 0.0)
	GhostChipFace.rim(ci, id, c, r, [GhostFormHud.INK, ink])
	if on:
		GhostChipFace.rim(ci, id, c, r, [GhostFormHud.TEAL, GhostFormHud.CURRENT_RIM_PX])
	if cue.active(id):
		GhostChipFace.rim(ci, id, c, r, [cue.rim(id), GhostRefusalCue.RIM_PX])
	var cool: float = _hud.cooling.get(id, 0.0)
	var dim: Color = GhostFormHud.COOL_DIM if cool > 0.0 and not on else Color.WHITE
	if not GhostChipFace.draw(ci, id, c, r, dim):
		var col: Color = GhostFormHud.PAPER if on else GhostFormHud.INK
		GhostChipGlyph.draw(ci, id, c, r * 0.55, col)


## A locked ghost: an ink silhouette (no spoiler of its colours) under a padlock of paper and ink.
func _locked_chip(ci: CanvasItem, id: StringName, c: Vector2) -> void:
	const INK: Color = GhostFormHud.INK
	const PAPER: Color = GhostFormHud.PAPER
	var r: float = _hud.layout.chip_r
	if not GhostChipFace.draw(ci, id, c, r, GhostFormHud.LOCKED_INK):
		ci.draw_circle(c, r, GhostFormHud.LOCKED_INK)
	var s: float = r * 0.42
	var shackle: Vector2 = c + Vector2(0.0, -s * 0.2)
	ci.draw_arc(shackle, s * 0.62, PI, TAU, 12, INK, 6.0)
	ci.draw_arc(shackle, s * 0.62, PI, TAU, 12, PAPER, 3.0)
	var body: Rect2 = Rect2(c + Vector2(-s, -s * 0.2), Vector2(s * 2.0, s * 1.5))
	ci.draw_rect(body.grow(1.5), INK)
	ci.draw_rect(body, PAPER)
	ci.draw_circle(c + Vector2(0.0, s * 0.45), s * 0.22, INK)


## The time left to cool: a teal arc on an ink arc round the dimmed avatar, a share of the circle.
func _draw_arcs(ci: CanvasItem) -> void:
	var shown: Array[StringName] = _hud.shown_chips()
	for i: int in shown.size():
		var id: StringName = shown[i]
		var k: float = _hud.cooling.get(id, 0.0)
		if k <= 0.0 or _hud.locked.get(id, false):
			continue
		var c: Vector2 = _hud.chip_at(i)
		var ink: Color = _hud.cue.arc(id, GhostFormHud.TEAL)
		var at: float = _hud.chip_r(id) * GhostFormHud.COOL_ARC_K
		var steps: int = maxi(4, ceili(32.0 * k))
		var a: float = -PI * 0.5
		var wide: float = GhostFormHud.COOL_ARC_PX
		ci.draw_arc(c, at, a, a + TAU * k, steps, GhostFormHud.INK, wide + 3.0, true)
		ci.draw_arc(c, at, a, a + TAU * k, steps, ink, wide, true)


func _draw_bar(ci: CanvasItem) -> void:
	var l: GhostFormLayout = _hud.layout
	var wide: float = l.card_w(_hud.shown_chips().size()) - 12.0
	var bar: Rect2 = Rect2(_hud.corner() + Vector2(4.0, l.bar_y), Vector2(wide, l.bar_h))
	var full: float = bar.size.x * clampf(_hud.madness_k, 0.0, 1.0)
	ci.draw_rect(bar.grow(2.0), GhostFormHud.INK)
	ci.draw_rect(bar, GhostFormHud.PAPER)
	ci.draw_rect(Rect2(bar.position, Vector2(full, bar.size.y)), GhostFormHud.INK)
	var notch: float = bar.position.x
	notch += bar.size.x * clampf(_hud.madness_k + _hud.cost_k, 0.0, 1.0)
	var top: Vector2 = Vector2(notch, bar.position.y - 5.0)
	ci.draw_line(top, Vector2(notch, bar.end.y + 5.0), GhostFormHud.TEAL, 3.0)
