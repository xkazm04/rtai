class_name DockCanvas08
extends Control
## Artwork and selection share a logical viewport. No hit tests use animation offsets.
const PLAZA: Texture2D = preload("res://dev/field/dock/quay.png")
const INK := Color("10141c")
const NAVY := Color("1b2635")
const SKY := Color("91d6f1")
const TEAL := Color("2bf6cc")
const CHERRY := Color("ff5444")
const GOLD := Color("ffc469")
const CREAM := Color("fff7dd")
const SAND := Color("f5c08b")
const STEEL := Color("9bafc3")
const R = DockPiece08.Role
var s: DockFront08
var input := preload("res://dev/field/dock/input.gd").new()
var sprites := preload("res://dev/field/dock/atlas.gd").new()
var art := preload("res://dev/field/dock/world.gd").new()
var signs := preload("res://dev/field/dock/signals.gd").new()
var desk := preload("res://dev/field/dock/desk.gd").new()
var fx := preload("res://dev/field/dock/shells.gd").new()
var type := FontVariation.new()
var heavy := FontVariation.new()
var calm: bool = false
var pilot: bool
var _unit: float
var _offset: Vector2
var _orb := GradientTexture2D.new()
var _dark := GradientTexture2D.new()
var _shake: Vector2


func _ready() -> void:
	_prepare_shadow()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	type.base_font = ThemeDB.fallback_font
	type.variation_embolden = .53
	heavy.base_font = ThemeDB.fallback_font
	heavy.variation_embolden = .98
	heavy.variation_transform = Transform2D(Vector2(.91, 0), Vector2(-.087, 1), Vector2.ZERO)
	calm = PlayerSettings.shared().reduced_motion


func _draw() -> void:
	if not s or size.x < 1:
		return
	_unit = minf(size.x / 1280., size.y / 800.)
	_offset = (size - Vector2(1280, 800) * _unit) * .5
	draw_rect(Rect2(Vector2.ZERO, size), INK)
	var base_scale: float = _unit
	var origin: Vector2 = _offset
	_offset += input.scope.project(Vector2.ZERO) * _unit
	_unit *= input.scope.zoom
	_shake = Vector2.ZERO if calm else fx.kick(s)
	reset()
	draw_texture_rect(PLAZA, Rect2(-7, 45, 1294, 649), false)
	art.floor_marks(self)
	fx.stains(self)
	art.paint(self)
	fx.barrage(self)
	signs.flags(self)
	signs.target(self)
	_shake = Vector2.ZERO
	_offset = origin
	_unit = base_scale
	reset()
	desk.paint(self)


func reset(base: Vector2 = Vector2.ZERO, rotation: float = 0., mirror: float = 1.) -> void:
	draw_set_transform(_offset + _unit * (base + _shake), rotation, Vector2(mirror, 1.) * _unit)


func stamp(words: String, r: Rect2, px: int, tint: Color, bold: bool = false) -> void:
	var font: Font = heavy if bold else type
	var width: float = font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	if width > r.size.x:
		px = maxi(11, floori(px * r.size.x / width))
	var base := (r.position + Vector2(0, r.size.y * .5 + px * .345)).round()
	if tint != INK:
		draw_string(
			font, base + Vector2(1, 1.5), words, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, px, INK
		)
	draw_string(font, base, words, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, px, tint)


func slab(r: Rect2, fill: Color, edge: Color, cut: float = 7.) -> void:
	var a: Vector2 = r.position
	var b: Vector2 = r.end
	var points := PackedVector2Array(
		[
			a + Vector2(cut, 0),
			Vector2(b.x, a.y),
			b - Vector2(0, cut),
			b - Vector2(cut, 0),
			Vector2(a.x, b.y),
			a + Vector2(0, cut),
			a + Vector2(cut, 0)
		]
	)
	draw_colored_polygon(points, fill)
	draw_polyline(points, edge, 1.6, true)


func ring(at: Vector2, width: float, color: Color, thick: float, scale_y: float = .47) -> void:
	draw_set_transform(_offset + _unit * (at + _shake), 0., Vector2(1, scale_y) * _unit)
	draw_arc(Vector2.ZERO, width, 0, TAU, 48, color, thick, true)
	reset()


func _prepare_shadow() -> void:
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color.WHITE, Color(1., 1., 1., .72), Color(1., 1., 1., .0)])
	gradient.offsets = PackedFloat32Array([0., .55, 1.])
	_dark.gradient = gradient
	_dark.width = 96
	_dark.height = 96
	_dark.fill = GradientTexture2D.FILL_RADIAL
	_dark.fill_from = Vector2(.5, .5)
	_dark.fill_to = Vector2(.5, 0.)
	_orb.fill = GradientTexture2D.FILL_RADIAL
	_orb.fill_from = _dark.fill_from
	_orb.fill_to = _dark.fill_to
	var sharp := Gradient.new()
	sharp.colors = PackedColorArray([Color.WHITE, Color(1., 1., 1., 0.)])
	sharp.offsets = PackedFloat32Array([.93, 1.])
	_orb.gradient = sharp
	_orb.width = 96
	_orb.height = 96


func dot(center: Vector2, width: float, color: Color) -> void:
	draw_texture_rect(
		_orb, Rect2(center - Vector2.ONE * width, Vector2.ONE * width * 2.), false, color
	)


func base_shadow(at: Vector2, rad: Vector2, opacity: float) -> void:
	var extent: Vector2 = rad * 1.24
	draw_texture_rect(_dark, Rect2(at - extent, extent * 2), false, Color("221c35", opacity))


func meter(r: Rect2, amount: float, tint: Color) -> void:
	draw_rect(r.grow(2.), INK)
	draw_rect(r, Color("48516a"))
	draw_rect(Rect2(r.position, Vector2(r.size.x * amount, r.size.y)), tint)
	draw_rect(Rect2(r.position, Vector2(r.size.x * amount, 1)), Color(1, 1, 1, .6))
