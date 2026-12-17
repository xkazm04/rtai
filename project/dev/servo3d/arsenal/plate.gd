class_name ServoPlate3D
extends RefCounted
## Compact resource strips stay below the pilot meter. A guard badge means the
## physical front plate is already closed, never that a hit is due in N frames.
const NAME: Dictionary[StringName,StringName] = {
	&"fists": &"SERVO__FISTS",
	&"pistol": &"SERVO__PISTOL",
	&"machine_gun": &"SERVO__MG",
	&"sword": &"SERVO__SWORD"
}
const DETAIL: Dictionary[StringName,StringName] = {
	&"fists": &"DELIVERY__DETAIL",
	&"pistol": &"SERVO__AIM",
	&"machine_gun": &"SERVO__FAN",
	&"sword": &"SERVO__CUT"
}
const CYCLE: Dictionary[StringName,StringName] = {
	&"pistol": &"SERVO__LOAD", &"machine_gun": &"SERVO__VENT", &"sword": &"SERVO__REST"
}
var _clock: int
var _stamp: String
var _ink: Color
var _font: Font
var _view: Control


func observe(d: DuelState3D) -> void:
	if not d.gear:
		return
	_clock = maxi(0, _clock - 1)
	if &"pierce" in d.cues:
		_stamp = tr(&"SERVO__PIERCE")
		_ink = DuelHud3D.SOUL
		_clock = 21
	elif &"clang" in d.cues:
		_stamp = tr(&"SERVO__BLOCKED")
		_ink = DuelHud3D.AMBER
		_clock = 16


func paint(view: Control, font: Font, d: DuelState3D) -> void:
	if not d.gear:
		return
	_view = view
	var g: ServoArm3D = d.gear
	_font = font
	var title: String = tr(NAME[g.id])
	var ratio: float = 1. - float(g.reload) / g.spec.reload
	var tone: Color = DuelHud3D.SOUL
	var note: String = "%02d / %02d" % [g.units, g.spec.capacity]
	if g.reload:
		note = tr(CYCLE[g.id])
		tone = DuelHud3D.AMBER
	elif g.id == &"pistol" and g.focus >= ServoSpec3D.book().focus:
		note = tr(&"SERVO__FOCUSED").format({"n": g.units})
	elif g.id == &"machine_gun" and g.units < 4:
		tone = DuelHud3D.RED
	elif g.id == &"sword" and g.units == 1:
		note = tr(&"SERVO__FINISH")
		tone = DuelHud3D.AMBER
	_slab(view, Vector2(29, 98), 243, 44)
	_label(title, Vector2(40, 119), 131, HORIZONTAL_ALIGNMENT_LEFT, DuelHud3D.PAPER)
	_label(note, Vector2(168, 119), 86, HORIZONTAL_ALIGNMENT_RIGHT, tone)
	_pips(view, g, ratio, tone)
	if not d.broken and (_clock or ServoReply3D.closed(d)):
		var status: String = _stamp if _clock else tr(&"SERVO__PLATE")
		var x: float = view.size.x * .5
		_slab(view, Vector2(x - 91, 87), 182, 26)
		var tint: Color = _ink if _clock else DuelHud3D.AMBER
		_label(status, Vector2(x - 92, 106), 180, HORIZONTAL_ALIGNMENT_CENTER, tint)


func _pips(view: Control, g: ServoArm3D, ratio: float, tone: Color) -> void:
	var n: int = g.spec.capacity
	var w: float = 217. / n
	for i: int in n:
		var shade: Color = tone if i < g.units else Color("534352")
		view.draw_rect(Rect2(37. + w * i, 127, w - 2., 6), shade)
	if g.reload:
		view.draw_rect(Rect2(37., 127, 215. * ratio, 6.), tone)
	elif g.id == &"pistol" and g.focus < ServoSpec3D.book().focus:
		var fill: float = 215. * g.focus / ServoSpec3D.book().focus
		view.draw_rect(Rect2(37., 136, fill, 2), DuelHud3D.PAPER)


func _slab(view: Control, at: Vector2, width: float, height: float) -> void:
	var b := Vector2(width, 0.)
	var c := Vector2(-height * .2, height)
	view.draw_colored_polygon([at, at + b, at + b + c, at + c], DuelHud3D.INK)


func _label(word: String, at: Vector2, span: float, align: HorizontalAlignment, ink: Color) -> void:
	_view.draw_string(_font, at, word, align, span, 15, ink)
