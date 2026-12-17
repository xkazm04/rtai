class_name DuelHud3D
extends Control

const INK: Color = Color("191622")
const PAPER: Color = Color("fff0d3")
const SOUL: Color = Color("42f4d0")
const AMBER: Color = Color("ffaf31")
const RED: Color = Color("ff592e")

var duel: DuelState3D
var drill: DuelDrill3D
var lettering: DuelPrint3D
var _bold: FontVariation = FontVariation.new()
var _gear := ServoPlate3D.new()
var _legend: DuelLegend3D = DuelLegend3D.new()
var _phase: int = 0
var _return: int = 0
var _result: int = 0
var _trail: float = 1.0
var _hp: float = 1.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bold.base_font = ThemeDB.fallback_font
	_bold.variation_embolden = 1.2
	if lettering:
		add_child(lettering)
		_bold.variation_transform = Transform2D(Vector2(1., 0), Vector2(-.18, 1.), Vector2.ZERO)
	add_child(_legend)


func update(d: DuelState3D) -> void:
	if duel and duel != d:
		_phase = 0
		_return = 0
		_trail = float(d.hull) / d.score.boss_hp
		_hp = float(d.hp) / d.score.player_hp
	duel = d
	_gear.observe(d)
	if lettering:
		lettering.mark(d)
	_legend.sync(d, InputDevice.shared().pad)
	_phase = 54 if &"phase" in d.cues else maxi(0, _phase - 1)
	_return = 51 if &"counter" in d.cues else maxi(0, _return - 1)
	_result = _result + 1 if d.ended() else 0
	_trail = move_toward(_trail, float(d.hull) / d.score.boss_hp, .005)
	_hp = move_toward(_hp, float(d.hp) / d.score.player_hp, .009)
	queue_redraw()


func _draw() -> void:
	if not duel:
		return
	var mid: float = size.x * .5
	if _result:
		if _result > 65:
			_result_card(mid)
		return
	if duel.tick < DuelIntro3D.CUT + 9:
		_approach(mid)
		return
	if duel.tick < duel.INTRO:
		return
	if drill and drill.current:
		var tint: Color = RED if drill.grade == &"DRILL__HIT" else SOUL
		_strip(Vector2(mid - 229, 20), Vector2(458, 67), INK)
		_center(drill.record(), Vector2(mid, 47), 19, PAPER)
		_center(drill.response(), Vector2(mid, 75), 18, AMBER if drill.grade.is_empty() else tint)
	else:
		_meters(mid)
	_gear.paint(self, _bold, duel)
	_window(mid)
	if duel.hurt > 20:
		draw_rect(Rect2(Vector2.ZERO, size), Color(RED, (duel.hurt - 20) * .012))


func _approach(mid: float) -> void:
	var top: String = tr(duel.score.label(&"START"))
	var color: Color = PAPER
	if duel.caught:
		top = tr(duel.score.label(&"CATCH"))
		color = SOUL
	_strip(Vector2(mid - 190, 25), Vector2(380, 50), INK)
	_center(top, Vector2(mid, 57), 20, color)
	if not duel.approach or not (duel.show_timing or duel.show_areas):
		return
	var ready: bool = duel.show_timing and duel.approach <= duel.score.guard_ticks
	var prompt: String = tr(&"DELIVERY__FIRST") if duel.show_areas else tr(&"DELIVERY__WATCH")
	if ready:
		prompt = tr(&"DELIVERY__NOW")
	prompt = ActionLabels.with_keys(prompt, InputDevice.shared().pad)
	var area: float = _bold.get_string_size(prompt, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x + 62
	_strip(Vector2(mid - area * .5, size.y - 85), Vector2(area, 52), SOUL if ready else INK)
	_center(prompt, Vector2(mid, size.y - 51), 21, INK if ready else PAPER)


func _meters(mid: float) -> void:
	var x: float = mid - 235
	_strip(Vector2(x, 21), Vector2(470, 62), INK)
	_strip(Vector2(x, 21), Vector2(6, 62), AMBER)
	_text(tr(duel.score.label(&"BOSS")), Vector2(x + 18, 49), 24, AMBER if lettering else PAPER)
	var phase: String = (
		tr(duel.score.label(&"PHASE")) if duel.phase == 1 else tr(duel.score.label(&"EXPRESS"))
	)
	_text(phase, Vector2(x + 305, 47), 16, AMBER)
	_bar(Vector2(x + 13, 56), 441, float(duel.hull) / duel.score.boss_hp, _trail, AMBER)
	var stress: float = float(duel.strain) / duel.score.break_limit
	_strip(Vector2(x + 10, 73), Vector2(441 * stress, 4), SOUL)
	_strip(Vector2(32, 27), Vector2(252, 68), INK)
	_strip(Vector2(32, 27), Vector2(6, 68), SOUL)
	_text(tr(&"DELIVERY__PLAYER"), Vector2(51, 53), 21, PAPER)
	_bar(Vector2(47, 61), 216, float(duel.hp) / duel.score.player_hp, _hp, PAPER)
	_strip(Vector2(43, 80), Vector2(216 * duel.charge * .01, 6), SOUL)
	var ohm: String = tr(&"DELIVERY__READY") if duel.charge == 100 else tr(&"DELIVERY__OHM")
	if duel.can_slam():
		ohm = ActionLabels.with_keys(tr(&"DELIVERY__TONNAGE"), InputDevice.shared().pad)
	_text(ohm, Vector2(145, 52), 14, SOUL)


func _bar(at: Vector2, width: float, amount: float, trail: float, color: Color) -> void:
	_strip(at, Vector2(width, 12), Color("483747"))
	_strip(at, Vector2(width * trail, 12), RED)
	_strip(at, Vector2(width * amount, 12), color)
	for i: int in range(1, 10):
		_strip(at + Vector2(width * .1 * i, 0), Vector2(2, 12), INK)


func _window(mid: float) -> void:
	var d: DuelState3D = duel
	var eta: int = d.eta() if d.show_timing else -1
	var y: float = size.y - (114 if _legend.visible else 84)
	var label: String = ""
	var paper: Color = PAPER
	var fill: float = 0.
	if d.slam:
		label = Loc.t(&"DELIVERY__AIR")
		paper = SOUL
	elif _return > 0 and not d.broken:
		label = (
			Loc.t(duel.score.label(&"RETURN")) if d.move.id == &"drop" else tr(&"DELIVERY__GUARD")
		)
		paper = SOUL
	elif d.broken:
		label = tr(duel.score.label(&"PHASE2")) if _phase > 0 else Loc.t(duel.score.label(&"OPEN"))
		paper = SOUL
		fill = d.broken / 76. if d.show_timing else 0.
	elif d.riposte > 0 and (eta < 0 or eta > 24):
		label = tr(&"DELIVERY__SLIP") if d.show_timing else Loc.t(&"DELIVERY__EVADED")
		paper = SOUL
		fill = d.riposte / 52. if d.show_timing else 0.
	elif d.show_timing and d.left >= -DuelThreat3D.last(d.move.id):
		label = _legend.hint(d, eta)
		if eta > 0:
			fill = clampf(1. - float(eta) / d.duration, 0, 1)
			if label.begins_with("["):
				paper = AMBER
	if label.is_empty():
		return
	var w: float = maxf(204, _bold.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 52)
	_strip(Vector2(mid - w * .5, y), Vector2(w, 42), INK)
	_center(label, Vector2(mid, y + 26), 18, paper)
	_strip(Vector2(mid - w * .5 - 4, y + 37), Vector2(w * fill, 5), paper)


func _result_card(mid: float) -> void:
	var reveal: float = smoothstep(65., 86., _result)
	var y: float = size.y - 100 + 202 * (1. - reveal)
	var win: bool = duel.hull <= 0
	_strip(Vector2(mid - 312, y - 86), Vector2(654, 162), Color(INK, .95))
	_strip(Vector2(mid - 312, y - 86), Vector2(654, 4), SOUL if win else RED)
	var title: String = Loc.t(duel.score.label(&"WIN")) if win else tr(&"DELIVERY__LOSE")
	_center(title, Vector2(mid, y - 27), 41, SOUL if win else RED)
	var count: String = tr(duel.score.label(&"RETURNED")).format({"n": duel.returns})
	_center(count, Vector2(mid, y + 14), 20, PAPER)
	var retry: String = ActionLabels.with_keys(tr(&"DELIVERY__RETRY"), InputDevice.shared().pad)
	_center(retry, Vector2(mid, y + 52), 18, AMBER)


func _strip(at: Vector2, span: Vector2, color: Color) -> void:
	if span.x <= 0.01:
		return
	var a: Vector2 = Vector2(span.x, 0)
	var b: Vector2 = Vector2(-span.y * .2, span.y)
	var corners: PackedVector2Array = [at, at + a, at + a + b, at + b]
	if lettering and span.y >= 32 and span.x >= 40:
		lettering.border(self, corners)
	draw_colored_polygon(corners, Color("231d18") if lettering and color == INK else color)


func _text(value: String, at: Vector2, px: int, color: Color) -> void:
	draw_string(_bold, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, px, color)


func _center(value: String, at: Vector2, px: int, color: Color) -> void:
	draw_string(
		_bold, at - Vector2(size.x * .5, 0), value, HORIZONTAL_ALIGNMENT_CENTER, size.x, px, color
	)
