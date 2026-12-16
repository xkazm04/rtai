class_name EditionLettering
extends DuelPrint3D
## Animate a cached word at the page margin without tessellating pen strokes during combat.
const Sheet = preload("res://dev/servo3d/edition/sheet.gd")
const INK: Color = Sheet.INK
const STOCK: Color = Sheet.STOCK
const LIFE: int = 32
var _age: int = LIFE
var _left: bool
var _sheet: SubViewport
var _region: Rect2


func _prepare() -> void:
	_sheet = SubViewport.new()
	_sheet.disable_3d = true
	_sheet.size = Vector2i(Sheet.SLOT) * Vector2i(2, 2 * Sheet.WORDS.size())
	_sheet.transparent_bg = true
	_sheet.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(_sheet)
	_sheet.add_child(Sheet.new())


func border(canvas: Control, corners: PackedVector2Array) -> void:
	var shadow := Vector2(5, 6)
	var rim: PackedVector2Array = corners + PackedVector2Array([corners[0]])
	canvas.draw_colored_polygon(Transform2D(0., shadow) * corners, INK)
	canvas.draw_polyline(rim, INK, 8., true)
	canvas.draw_polyline(rim, STOCK, 3., true)
	var tail: Vector2 = corners[3] + Vector2(-9, 6)
	var end: Vector2 = corners[2] + Vector2(16, 5)
	canvas.draw_colored_polygon([tail, tail + Vector2(64, 4), end], INK)
	for i: int in 5:
		var nick := end - Vector2(14 + i * 6, 8)
		canvas.draw_line(nick, nick + Vector2(-8, 12 - i), INK, 1.5, true)


func mark(d: DuelState3D) -> void:
	if not _sheet:
		_prepare()
	if d.tick < d.INTRO:
		return
	if _age <= LIFE:
		_age += 1
		queue_redraw()
	if &"win" in d.cues:
		_stamp(&"DELIVERY__CRASH", false)
	elif &"phase" in d.cues:
		_stamp(&"DELIVERY__CLACK", true)
	elif &"break" in d.cues:
		_stamp(&"DELIVERY__CRACK", false)
	elif &"slam" in d.cues:
		_stamp(&"DELIVERY__BOOM", true)
	elif &"counter" in d.cues:
		_stamp(&"DELIVERY__CLANG", false)


func _stamp(key: StringName, left: bool) -> void:
	_age = 0
	_region = Rect2(Vector2(0, 2. * Sheet.SLOT.y * Sheet.WORDS.find(key)), Sheet.SLOT * 2.)
	_left = left
	queue_redraw()


func _draw() -> void:
	if _age >= LIFE:
		return
	var zoom: float = .81 + .31 * smoothstep(0., 3., _age) - .12 * smoothstep(3., 7., _age)
	zoom *= (1. - smoothstep(27., 32., _age)) * minf(size.x / 1130., size.y / 720.)
	var tilt: float = -.23 + .035 * sin(minf(PI, _age * .48))
	var at: Vector2 = size * Vector2(.153 if _left else .839, .33)
	at.y -= _age * .76
	draw_set_transform(at, tilt, Vector2.ONE * zoom)
	var area := Rect2(-Sheet.SLOT * .5, Sheet.SLOT)
	draw_texture_rect_region(_sheet.get_texture(), area, _region)
