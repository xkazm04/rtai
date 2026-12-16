extends Node2D
const Case = preload("res://dev/field/minutes/case.gd")
const ITEMS = preload("res://dev/field/minutes/items.png")
const OFFICE = preload("res://dev/field/minutes/claims.png")
const INK: Color = Color("10182f")
const SLATE: Color = Color("293554")
const BLUE: Color = Color("1764c4")
const SKY: Color = Color("58dcff")
const MINT: Color = Color("91ffdd")
const GOLD: Color = Color("ffc443")
const PAPER: Color = Color("fff4d6")
const RED: Color = Color("d03921")
const LINE: Color = Color("808cac")
var state: Case
var pos: Vector2
var hover: String
var step: int
var note_age: int
var impact: int
var flash: int
var age: int
var bold: FontVariation
var styles: Dictionary[String,StyleBoxFlat] = {}


func _ready() -> void:
	bold = FontVariation.new()
	bold.base_font = ThemeDB.fallback_font
	bold.variation_embolden = 1.15


func copy(key: String) -> String:
	return Loc.t(StringName("MINS__" + key.to_upper()))


func text(at: Vector2, value: String, px: int, ink: Color, width: float = -1.) -> void:
	var style: Font = bold if px >= 25 else ThemeDB.fallback_font
	var align: HorizontalAlignment = (
		HORIZONTAL_ALIGNMENT_CENTER if width > 0 else HORIZONTAL_ALIGNMENT_LEFT
	)
	if width > 0:
		var length: float = style.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		if length > width:
			px = maxi(15, floori(px * width / length))
	draw_string(style, at, value, align, width, px, ink)


func box(rect: Rect2, tone: Color, stroke: Color = Color.TRANSPARENT, roundness: int = 12) -> void:
	var id: String = tone.to_html() + stroke.to_html() + str(roundness)
	if not styles.has(id):
		var plate := StyleBoxFlat.new()
		plate.bg_color = tone
		plate.border_color = stroke
		plate.set_border_width_all(3 if stroke.a > 0 else 0)
		plate.set_corner_radius_all(roundness)
		styles[id] = plate
	draw_style_box(styles[id], rect)


func prop(id: String, at: Vector2, width: int, shine: bool = false) -> void:
	var i: int = Case.ITEMS.find(id)
	var source := Rect2((i % 3) * 512, floori(i / 3.) * 512, 512, 512)
	var rect := Rect2(at - Vector2.ONE * width * .5, Vector2.ONE * width)
	if shine:
		for j: int in 10:
			var edge: Rect2 = rect
			edge.position += Vector2.from_angle(j * TAU / 10) * 4
			draw_texture_rect_region(ITEMS, edge, source, Color(2, 5, 6))
	draw_texture_rect_region(ITEMS, rect, source)


func button(id: String, rect: Rect2, label: String, active: bool = false) -> void:
	var lit: bool = hover == id or active
	var tone: Color = GOLD if lit else SLATE
	box(rect.grow(3), INK)
	box(rect, tone, PAPER if lit else LINE)
	text(
		rect.position + Vector2(9, rect.size.y * .5 + 9),
		label,
		28,
		INK if lit else PAPER,
		rect.size.x - 18
	)


func clock(at: Vector2, minute: int, radius: float) -> void:
	for i: int in 60:
		var dir: Vector2 = Vector2.UP.rotated(i * TAU / 60.)
		var main: bool = i % 5 == 0
		var a: Vector2 = at + dir * radius * (.74 if main else .87)
		draw_line(a, at + dir * radius * .92, INK if main else LINE, 4. if main else 2., true)
	var hours: Vector2 = Vector2.UP.rotated(minute * TAU / 720.)
	var minutes: Vector2 = Vector2.UP.rotated(minute * TAU / 60.)
	draw_line(at, at + radius * hours * .49, INK, 10., true)
	draw_line(at, at + radius * minutes * .76, INK, 7., true)
	draw_line(at, at - radius * minutes * .17, INK, 5., true)
	draw_circle(at, 13., INK, true, -1., true)
	draw_circle(at, 8., GOLD, true, -1., true)
	draw_circle(at, 3., INK, true, -1., true)


func hand() -> void:
	var held: bool = impact > 9
	var tint: Color = GOLD if held else Color.WHITE
	var radius: float = 12. if held else 17.
	var stem: Vector2 = pos + Vector2(-30, 30)
	var start: Vector2 = pos + Vector2(-10, 10)
	draw_line(start, stem, INK, 14., true)
	draw_line(start, stem, tint, 7., true)
	draw_circle(pos, radius, INK, false, 10., true)
	draw_circle(pos, radius, tint, false, 4., true)
	draw_circle(pos, radius - 4, Color(SKY, .17), true, -1., true)
	if impact > 0:
		draw_arc(pos, 20 + (18 - impact) * 2.5, 0, TAU, 48, Color(GOLD, impact / 18.), 3., true)
