class_name DuelLegend3D
extends Control
## Show the controls for one rotation, on device changes and while paused.
const HINTS: Dictionary[StringName, StringName] = {
	&"shear": &"SERVO__SHEAR",
	&"mailshot": &"SERVO__RETURN",
	&"salvo": &"SERVO__SALVO",
	&"sweep": &"DELIVERY__SWEEP",
	&"sort": &"DELIVERY__SORT",
	&"clamp": &"DELIVERY__CLAMP",
	&"vent": &"DELIVERY__VENT",
	&"pulse": &"DELIVERY__PULSE"
}
var kit: StringName
var _font: FontVariation = FontVariation.new()
var _pad: bool = false
var _help: String = ""
var _hide_at: int = 700


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font.base_font = ThemeDB.fallback_font
	_font.variation_embolden = .72


func sync(d: DuelState3D, pad: bool) -> void:
	if _pad != pad:
		_hide_at = maxi(_hide_at, d.tick + 360)
	visible = d.tick >= d.INTRO and d.tick < _hide_at and not d.ended()
	var current: StringName = d.gear.id if d.gear else &""
	if _help.is_empty() or _pad != pad or current != kit:
		kit = current
		device(pad)


func device(pad: bool) -> void:
	_pad = pad
	var text: String = tr(&"DELIVERY__PAD") if _pad else tr(&"DELIVERY__KEYS")
	if not kit.is_empty():
		var action: String = tr(&"SERVO__SLASH" if kit == &"sword" else &"SERVO__FIRE")
		text = tr(&"SERVO__PAD" if pad else &"SERVO__KEYS").format({"action": action})
	_help = ActionLabels.with_keys(text, _pad)
	queue_redraw()


func hint(d: DuelState3D, eta: int) -> String:
	var id: StringName = d.move.id
	if eta > 0:
		if covered(d, eta):
			return ""
		if DuelThreat3D.can_guard(id) and eta < d.score.guard_ticks:
			return _key(&"guard", &"DELIVERY__COUNTER")
		if DuelThreat3D.can_jump(id) and eta <= 25 and eta >= 7:
			return _key(&"sprint", &"DELIVERY__JUMP")
		if not DuelThreat3D.can_guard(id) and eta <= 12:
			var prompt: StringName = &"DELIVERY__DODGE" if id == &"pulse" else &"DELIVERY__EVADE"
			return _key(&"roll" if _pad else &"dash", prompt)
	if eta < 0 and (d.left <= 0 or id == &"drop") and id not in [&"vent", &"sort"]:
		return ""
	var name_key: StringName = d.score.label(&"RUSH" if id == &"rush" else &"DROP")
	var key: StringName = HINTS.get(id, name_key)
	return tr(key)


static func covered(d: DuelState3D, eta: int) -> bool:
	if d.dodge > eta or d.burst > eta or d.hurt > eta:
		return true
	if DuelThreat3D.can_guard(d.move.id) and d.parry > eta:
		return true
	if DuelThreat3D.can_jump(d.move.id) and d.air > eta:
		return d.height(eta) > DuelThreat3D.CLEAR
	return false


func _key(action: StringName, copy: StringName) -> String:
	return "[%s]  %s" % [ActionLabels.name_of(action, _pad), tr(copy)]


func _draw() -> void:
	if _help.is_empty():
		return
	var px: int = 16
	var words: String = _help.replace("[", "").replace("]", "")
	var w: float = _font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	if w > size.x - 100:
		px = maxi(10, floori((size.x - 100) * px / w))
		w = _font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var at: Vector2 = Vector2((size.x - w) * .5, size.y - 28)
	var a: Vector2 = at - Vector2(17, 21)
	var b: Vector2 = Vector2(w + 41, 0)
	var c: Vector2 = Vector2(-7, 32)
	draw_colored_polygon([a, a + b, a + b + c, a + c], Color(DuelHud3D.INK, .87))
	for part: String in _help.split("[", false):
		var key: String = part.get_slice("]", 0)
		var description: String = part.get_slice("]", 1)
		draw_string(_font, at, key, HORIZONTAL_ALIGNMENT_LEFT, -1, px, DuelHud3D.AMBER)
		at.x += _font.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		draw_string(_font, at, description, HORIZONTAL_ALIGNMENT_LEFT, -1, px, DuelHud3D.PAPER)
		at.x += _font.get_string_size(description, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
