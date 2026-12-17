extends RefCounted
## The silhouettes frame the command area. Only objects in the shared lanes
## block movement. The mortar crews and the radio are one focus-fire target.
const CITY: Texture2D = preload("res://dev/field/dock/outskirts.png")
const REGIONS: Array[Rect2] = [
	Rect2(2, 39, 421, 369),
	Rect2(512, 0, 226, 426),
	Rect2(850, 14, 404, 398),
	Rect2(0, 432, 418, 390),
	Rect2(420, 487, 415, 307),
	Rect2(837, 432, 417, 394),
	Rect2(0, 849, 414, 405),
	Rect2(425, 835, 400, 418),
	Rect2(836, 855, 418, 391)
]


func frame(h: DockCanvas08) -> void:
	var t: int = h.s.tick
	_place(h, 6, Vector2(231, 153), 89.)
	_place(h, 7, Vector2(118, 144), 85.)
	_place(h, 3, Vector2(393, 147), 82.)
	_place(h, 1, Vector2(544, 152), 121.)
	_place(h, 2, Vector2(482, 156), 94.)
	_place(h, 6, Vector2(766, 154), 86.)
	_place(h, 0, Vector2(884, 158), 85.)
	_place(h, 2, Vector2(1142, 158), 119.)
	_place(h, 3, Vector2(1056, 148), 82.)
	_smolder(h, Vector2(901, 104), t)
	_place(h, 2, Vector2(287, 663), 88.)
	_place(h, 4, Vector2(479, 641), 74.)
	_place(h, 7, Vector2(370, 663), 82.)
	_place(h, 8, Vector2(759, 657), 75.)
	_place(h, 6, Vector2(837, 663), 91.)
	_smolder(h, Vector2(491, 604), t + 77)
	_place(h, 1, Vector2(1007, 710), 128.)
	_place(h, 2, Vector2(957, 661), 98.)
	_flag(h, Vector2(134, 300), false)
	_flag(h, Vector2(1151, 299), true)


func _flag(h: DockCanvas08, p: Vector2, army: bool) -> void:
	var angle := sin(h.s.tick * .113 + p.x) * .052 if not h.calm else .0
	h.reset(p + Vector2(-23, 48), angle)
	h.sprites.decal(h, 14 if army else 15, Vector2(23, -48), 114.)
	h.reset()


func _place(
	h: DockCanvas08, id: int, p: Vector2, height: float, color: Color = Color.WHITE
) -> void:
	var source: Rect2 = REGIONS[id]
	var dims: Vector2 = source.size * (height / source.size.y)
	h.base_shadow(p + Vector2(9, -6), Vector2(dims.x * .58, 12.), .58)
	var dest := Rect2(p - dims * Vector2(.5, .91), dims)
	h.draw_texture_rect_region(CITY, dest, source, color)


func _smolder(h: DockCanvas08, base: Vector2, tick: int) -> void:
	var flicker := 1. if h.calm else .967 + .157 * sin(tick * .413)
	h.sprites.decal(h, 11, base, 54. * flicker)
	for i: int in 3:
		var t: float = fposmod(tick * .005 + i * .337, 1.)
		var point := base + Vector2(52. * t, -68. * t - 17.)
		h.sprites.decal(h, 3, point, 36. + 44. * t, Color("968787", sin(t * PI) * .57))


func mortar(h: DockCanvas08, i: int) -> void:
	var p: Vector2 = h.s.battery.post(h.s, i)
	var active: bool = h.s.battery.live(h.s, i)
	var tint := Color.WHITE if active else Color("8d8a98")
	_place(h, 5, p, 66., tint)
	if active:
		var muzzle: Vector2 = p - Vector2(17, 53)
		h.dot(muzzle, 8., Color(h.CHERRY, .57))
		h.dot(muzzle, 3., h.GOLD)
	elif h.s.units[1].stun <= h.s.tick:
		h.sprites.decal(h, 11, p - Vector2(4, 27), 38., Color(Color.WHITE, .74))
