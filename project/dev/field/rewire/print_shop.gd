class_name RewirePrint09
extends Node2D
## Flat inks, die cuts and a compressed italic display face for the whole table.
const BLACK := Color("100e1d")
const INK := Color("1b213d")
const SLATE := Color("313a62")
const DARK := Color("191932")
const PALE := Color("ffefc9")
const PAPER := Color("fff6df")
const MINT := Color("67ffd8")
const TURQ := Color("23daba")
const TEAL := Color("0fae9e")
const GOLD := Color("ffba25")
const HEAT := Color("fa721e")
const RED := Color("ec3d18")
const SKY := Color("68d2ff")
const GRAY := Color("abbbda")
const SHADOW := Color(.028, .016, .085, .37)
const STAGE = RewireClock09.Stage
const CARD = RewireShoe09.Card
static var _bold: FontVariation
static var _caps: FontVariation
static var _body: FontVariation


func _init() -> void:
	if not _caps:
		_bold = _typeface(1.11, 0., .951)
		_caps = _typeface(1.418, 0., .896)
		_body = _typeface(.723, 0., .965)


static func _typeface(weight: float, tilt: float, squeeze: float) -> FontVariation:
	var face := FontVariation.new()
	face.base_font = ThemeDB.fallback_font
	face.variation_embolden = weight
	face.variation_transform = Transform2D(Vector2(squeeze, 0.), Vector2(tilt, 1.), Vector2.ZERO)
	return face


func title(copy: String, p: Vector2, px: int, col: Color = PAPER, limit: float = 0.) -> void:
	var size: int = _size(_caps, copy, px, limit)
	draw_string(
		_caps, _origin(_caps, copy, p, size), copy, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col
	)


func label(copy: String, p: Vector2, px: int, col: Color = PAPER, limit: float = 0.) -> void:
	var size: int = _size(_body, copy, px, limit)
	draw_string(
		_body, _origin(_body, copy, p, size), copy, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col
	)


func number(value: int, p: Vector2, px: int, col: Color = PAPER, stroke: int = 0) -> void:
	var copy: String = str(value)
	var start: Vector2 = _origin(_bold, copy, p, px)
	if stroke > 0:
		draw_string_outline(_bold, start, copy, HORIZONTAL_ALIGNMENT_LEFT, -1, px, stroke, BLACK)
	draw_string(_bold, start, copy, HORIZONTAL_ALIGNMENT_LEFT, -1, px, col)


static func _origin(face: Font, copy: String, p: Vector2, px: int) -> Vector2:
	var s: Vector2 = face.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, px)
	return (p + Vector2(-s.x * .5, px * .357)).round()


static func _size(face: Font, copy: String, px: int, limit: float) -> int:
	if limit <= 0.:
		return px
	var w: float = face.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	return maxi(9, floori(px * minf(1., limit / maxf(w, .01))))


static func cut(r: Rect2, s: float) -> PackedVector2Array:
	var a: Vector2 = r.position
	var b: Vector2 = r.end
	return PackedVector2Array(
		[
			a + Vector2(s, 0),
			Vector2(b.x - s, a.y),
			Vector2(b.x, a.y + s),
			b - Vector2(0, s),
			b - Vector2(s, 0),
			Vector2(a.x + s, b.y),
			Vector2(a.x, b.y - s),
			a + Vector2(0, s)
		]
	)


func panel(r: Rect2, col: Color, s: float = 9., border: Color = BLACK, weight: float = 0.) -> void:
	var shape: PackedVector2Array = cut(r, s)
	draw_colored_polygon(shape, col)
	if weight > 0.:
		shape.append_array(PackedVector2Array([shape[0]]))
		draw_polyline(shape, border, weight, true)


func halo(r: Rect2, col: Color, s: float, weight: float) -> void:
	var shape: PackedVector2Array = cut(r, s)
	shape.append_array(PackedVector2Array([shape[0]]))
	for j: int in 5:
		draw_polyline(shape, Color(col, .068 * col.a), weight * (1. + j * 1.67), true)
	draw_polyline(shape, Color(col, .7 * col.a), weight, true)


func disc(p: Vector2, r: float, col: Color) -> void:
	draw_circle(p, r, col, true, -1., true)


func stamp(p: Vector2, s: float, points: PackedVector2Array, col: Color) -> void:
	for i: int in points.size():
		points[i] = p + s * points[i]
	draw_colored_polygon(points, col)
	points.append_array(PackedVector2Array([points[0]]))
	draw_polyline(points, col, .96, true)


func bolt(p: Vector2, s: float, col: Color) -> void:
	stamp(
		p,
		s,
		PackedVector2Array(
			[
				Vector2(-.52, .118),
				Vector2(.341, -.947),
				Vector2(.125, -.163),
				Vector2(.567, -.163),
				Vector2(-.391, .936),
				Vector2(-.145, .118)
			]
		),
		col
	)


func shield(p: Vector2, s: float, col: Color, inside: Color = INK) -> void:
	for i: int in 2:
		var factor: float = 1. - i * .332
		stamp(
			p,
			s * factor,
			PackedVector2Array(
				[
					Vector2(-.733, -.642),
					Vector2(0, -.882),
					Vector2(.733, -.642),
					Vector2(.642, .323),
					Vector2(0, .896),
					Vector2(-.642, .323)
				]
			),
			col if i == 0 else inside
		)
	stamp(
		p,
		s,
		PackedVector2Array(
			[
				Vector2.ZERO,
				Vector2(0, -.812),
				Vector2(.668, -.573),
				Vector2(.565, .282),
				Vector2(0, .806)
			]
		),
		col
	)


func chevrons(p: Vector2, s: float, col: Color) -> void:
	for side: float in [-1., 1.]:
		stamp(
			p + Vector2(.535 * s * side, 0),
			s,
			PackedVector2Array(
				[
					Vector2(-.522, -.706),
					Vector2(.058, -.706),
					Vector2(.602, 0),
					Vector2(.058, .706),
					Vector2(-.522, .706),
					Vector2(.03, 0)
				]
			),
			col
		)


func plus(p: Vector2, s: float, col: Color) -> void:
	draw_line(p - Vector2.UP * s, p + Vector2.UP * s, col, s * .59, true)
	draw_line(p - Vector2.RIGHT * s, p + Vector2.RIGHT * s, col, s * .59, true)
