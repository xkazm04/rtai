class_name CloudInk03
extends RefCounted
## Cut paper panels and portrait stamps share one set of slopes.
const NAVY := Color("111d3a")
const INK := Color("0d1226")
const PAPER := Color("fff9ed")
const GREY := Color("95abce")
const BLUE := Color("1f305a")
const TEAL := Color("008d9f")
const CYAN := Color("40faff")
const MINT := Color("52ffd9")
const GOLD := Color("ffbf43")
const HOT := Color("ff7326")
const ROSE := Color("ff6851")
const ATLAS: Texture2D = preload("portraits.png")
const NAMES: Array[StringName] = [
	&"CLOUD__TAG", &"CLOUD__HALO", &"CLOUD__TORQUE", &"CLOUD__DAYSTAR"
]
const LINK: Array[StringName] = [&"CLOUD__TAG_LINK", &"CLOUD__HALO_LINK", &"CLOUD__TORQUE_LINK"]
const JABS: Array[StringName] = [&"CLOUD__TAG_HIT", &"CLOUD__HALO_HIT", &"CLOUD__TORQUE_HIT"]
const ATTACKS: Array[StringName] = [&"CLOUD__TELL_DIVE", &"CLOUD__TELL_TIDE", &"CLOUD__TELL_LANCE"]
const BAND: Array[StringName] = [&"CLOUD__HINT_TAG", &"CLOUD__HINT_HALO", &"CLOUD__HINT_TORQUE"]

var _canvas: CanvasItem
var _face := FontVariation.new()


func _init(canvas: CanvasItem) -> void:
	_canvas = canvas
	_face.base_font = ThemeDB.fallback_font
	_face.variation_embolden = 1.37
	_face.variation_transform = Transform2D(Vector2.RIGHT, Vector2(-.155, 1), Vector2.ZERO)


func text(value: String, p: Vector2, width: float, px: int, color: Color = PAPER) -> void:
	_canvas.draw_string(_face, p, value, HORIZONTAL_ALIGNMENT_CENTER, width, px, color)


func pop(value: String, p: Vector2, px: int, color: Color = PAPER) -> void:
	_canvas.draw_string_outline(
		_face, p - Vector2(103, 0), value, HORIZONTAL_ALIGNMENT_CENTER, 206, px, 8, INK
	)
	text(value, p - Vector2(103, 0), 206, px, color)


func label(d: CloudBattle03) -> String:
	if d.kind == d.Action.SCRAP:
		return tr(d.salvage.TITLES[d.actor])
	if d.kind == d.Action.LINK:
		return tr(LINK[d.actor])
	if d.kind == d.Action.COVER:
		return tr(&"CLOUD__COVER")
	if d.actor == d.FOE:
		return attack_name(d, d.kind)
	return tr(JABS[d.actor])


func attack_name(d: CloudBattle03, move: int) -> String:
	if d.flight.active and move == d.Action.LANCE:
		return tr(&"CLOUD__SIPHON")
	return tr(ATTACKS[move - d.Action.DIVE])


func avatar(id: int, p: Vector2, w: float, tint: Color = Color.WHITE) -> void:
	if id == 0:
		CloudRivet03.badge(_canvas, p, w, tint)
		return
	var size: Vector2 = ATLAS.get_size() * .5
	var base := Vector2(size.x * (id % 2), size.y * floori(id * .5))
	var crop := Rect2(base + size * .009, size * .969)
	_canvas.draw_texture_rect_region(ATLAS, Rect2(p, Vector2.ONE * w), crop, tint)


func slab(r: Rect2, tone: Color, slide: float = .46) -> void:
	var v := Vector2(r.size.y * slide, 0)
	var a: Vector2 = r.position + v
	var b := Vector2(r.end.x, r.position.y)
	var c: Vector2 = r.end - v
	var d := Vector2(r.position.x, r.end.y)
	_canvas.draw_colored_polygon(PackedVector2Array([a, b, c, d]), tone)


func plate(r: Rect2, tone: Color, edge: Color = PAPER, slide: float = .46) -> void:
	var back := Rect2(r.position + Vector2(-3, 4), r.size)
	slab(back.grow(2.), Color(INK, .724), slide)
	slab(r, edge, slide)
	slab(r.grow(-2.31), tone, slide)


func meter(p: Vector2, length: float, height: float, f: float, tint: Color) -> void:
	slab(Rect2(p, Vector2(length, height)), INK)
	var w: float = clampf(f, 0., 1.) * (length - 5.)
	if w > 0.1:
		slab(Rect2(p, Vector2(w + height * .46, height)), tint)


func diamond(p: Vector2, r: float, tone: Color) -> void:
	var x := Vector2(r, 0)
	var y := Vector2(0, r)
	_canvas.draw_colored_polygon(PackedVector2Array([p - x, p - y, p + x, p + y]), tone)


func arrow(p: Vector2, h: float, tone: Color) -> void:
	var x := Vector2(h * .607, 0)
	var y := Vector2(0, h)
	_canvas.draw_polyline(PackedVector2Array([p - y, p + x, p + y]), tone, h * .481, true)


func warning(p: Vector2, span: float, tone: Color) -> void:
	var v := Vector2(span, -span * .584)
	var u := Vector2(-v.x, v.y)
	for i: int in 2:
		var tip := p + Vector2.DOWN * 11 * i
		var line := PackedVector2Array([tip + u, tip, tip + v])
		_canvas.draw_polyline(line, INK, 8.5, true)
		_canvas.draw_polyline(line, tone if i == 0 else PAPER, 4.7, true)


func symbol(i: int, p: Vector2, tone: Color) -> void:
	match i:
		0:
			_strike(p, tone)
		1:
			var q := Vector2(7, -5)
			for s: float in [-1., 1.]:
				var c: Vector2 = p + q * s
				var spin: float = -.612 + PI * float(s < 0)
				_canvas.draw_arc(c, 9.3, spin - 2.347, spin + 2.347, 24, tone, 4.52, true)
			_canvas.draw_line(p - q, p + q, tone, 4., true)
		2:
			_shield(p, tone)

		3:
			var shape := PackedVector2Array(
				[
					Vector2(-13, -10),
					Vector2(-6, -13),
					Vector2(-6, -1),
					Vector2(7, -16),
					Vector2(12, -10),
					Vector2(4, 1),
					Vector2(10, 9),
					Vector2(6, 15),
					Vector2(-4, 7),
					Vector2(-11, 13),
					Vector2(-14, 9),
					Vector2(-9, 1)
				]
			)
			_canvas.draw_colored_polygon(Transform2D(0., p) * shape, tone)


func _shield(p: Vector2, tone: Color) -> void:
	var hull := PackedVector2Array(
		[
			p + Vector2(-13, -11),
			p + Vector2(0, -16),
			p + Vector2(13, -11),
			p + Vector2(11, 5),
			p + Vector2(0, 16),
			p + Vector2(-11, 5),
			p + Vector2(-13, -11)
		]
	)
	_canvas.draw_polyline(hull, tone, 3.8, true)
	_canvas.draw_colored_polygon(
		PackedVector2Array(
			[p + Vector2(-8, -8), p + Vector2(0, -11), p + Vector2(0, 9), p + Vector2(-7, 3)]
		),
		tone
	)


func _strike(p: Vector2, tone: Color) -> void:
	var burst := PackedVector2Array()
	for j: int in 18:
		var v := Vector2(16. if j % 2 == 0 else 6.7, 0)
		if j == 6 or j == 16:
			v.x *= 1.43
		@warning_ignore("return_value_discarded")
		burst.append(p + v.rotated(TAU * j / 18.))
	_canvas.draw_colored_polygon(burst, tone)
