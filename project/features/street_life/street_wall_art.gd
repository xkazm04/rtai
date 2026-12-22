class_name StreetWallArt
extends Node2D
## One place's wall on the world canvas, under the page's print (n43 street): doors that stand
## open while somebody goes through, shutters, and its street furniture.
## Redrawn only when the place says so.

const INK: Color = Color("#1B1517")
## Pale enough to stay paper under the print: shut reads as a light plate, open as dark glass.
const SLAT: Color = Color("#E9DFCB")
const SLAT_LIT: Color = Color("#F6EEDC")
const SLAT_SHADE: Color = Color("#B9AEA0")
const SLAT_PX: float = 5.5
const HOUSING_PX: float = 4.0

var place: StreetPlace


static func mount(parent: Node, of: StreetPlace) -> StreetWallArt:
	var art: StreetWallArt = StreetWallArt.new()
	art.place = of
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	parent.add_child(art)
	return art


func refresh() -> void:
	if place.dirty:
		place.dirty = false
		queue_redraw()


func _draw() -> void:
	for d: Rect2 in place.doors:
		if place.open_at(d):
			draw_rect(d, INK)
	if place.alarm.shut > 0.0:
		for i: int in place.shutters.size():
			_shutter(place.shutters[i], i)
	var cards: PropCards = PropCards.named()
	for p: StreetPlace.Prop in place.props:
		if cards != null:
			@warning_ignore("return_value_discarded")
			cards.draw_named(self, p.art, p.foot, SimConst.PX_PER_M * p.scale)


## Rolling steel: a housing over the opening, slats, a heavy bottom bar.
func _shutter(r: Rect2, i: int) -> void:
	var own: float = clampf(place.alarm.shut * 1.25 - 0.25 * StreetEnv.unit(place.key + i, 8), 0, 1)
	var drop: float = r.size.y * own
	if drop < 1.0:
		return
	var shake: float = 0.0
	if place.alarm.rattle > 0:
		shake = 1.2 * (1.0 if (place.alarm.rattle + i) % 2 == 0 else -1.0)
	var top: Vector2 = r.position + Vector2(shake, 0.0)
	draw_rect(Rect2(top, Vector2(r.size.x, drop)), SLAT)
	var y: float = drop - SLAT_PX
	while y > 0.0:  # the slats hang from the bar: they travel with it
		draw_rect(Rect2(top + Vector2(0.0, y - 1.2), Vector2(r.size.x, 1.2)), SLAT_SHADE)
		draw_rect(Rect2(top + Vector2(0.0, y), Vector2(r.size.x, 0.8)), INK)
		y -= SLAT_PX
	draw_rect(Rect2(top + Vector2(0.0, drop - 2.5), Vector2(r.size.x, 2.5)), INK)
	draw_rect(Rect2(top, Vector2(r.size.x, drop)), INK, false, 1.6)
	var housing: Rect2 = Rect2(r.position - Vector2(2.0, HOUSING_PX), Vector2(r.size.x + 4.0, 5.0))
	draw_rect(housing, SLAT_LIT)
	draw_rect(housing, INK, false, 1.4)
