class_name StreetWallArt
extends Node2D
## One place's wall on the world canvas, under the page's print (n43 street): faces behind the
## glass, doors that stand open while somebody goes through, shutters, and its street furniture.
## Redrawn only when the place says so.

const CARD: String = "res://features/characters/art/view/p55/ped_%s_card.png"
const CARDS: Dictionary[String, String] = {"suit": "hair", "elder": "bald"}
const INK: Color = Color("#1B1517")
const SLAT: Color = Color("#8F867E")
const SLAT_LIT: Color = Color("#B9AEA0")
const SLAT_PX: float = 4.0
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
	for f: StreetFace in place.faces:
		if f.up > 0.0:
			_face(f)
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


## The head card cut by the sill it stands behind.
func _face(f: StreetFace) -> void:
	var tex: Texture2D = StreetStrips.get_tex(CARD % CARDS.get(f.who, f.who))
	var cell: Vector2 = Vector2(tex.get_width() / float(RigHeadCard.FRAMES), tex.get_height())
	var h: float = minf(f.rect.size.y * 0.92, 27.0)
	var w: float = h * cell.x / cell.y
	var shown: float = f.up * h
	var x: float = lerpf(f.rect.position.x + w * 0.5, f.rect.end.x - w * 0.5, f.salt)
	var src: Rect2 = Rect2(f.turn * cell.x, 0.0, cell.x, cell.y * f.up)
	draw_set_transform(Vector2(x, f.rect.end.y - shown), 0.0, Vector2(-1.0 if f.flip else 1.0, 1.0))
	draw_texture_rect_region(tex, Rect2(-w * 0.5, 0.0, w, shown), src)
	draw_set_transform(Vector2.ZERO)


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
		draw_rect(Rect2(top + Vector2(0.0, y - 1.6), Vector2(r.size.x, 1.4)), SLAT_LIT)
		draw_rect(Rect2(top + Vector2(0.0, y), Vector2(r.size.x, 1.0)), INK)
		y -= SLAT_PX
	draw_rect(Rect2(top + Vector2(0.0, drop - 2.5), Vector2(r.size.x, 2.5)), INK)
	draw_rect(Rect2(top, Vector2(r.size.x, drop)), INK, false, 1.6)
	var housing: Rect2 = Rect2(r.position - Vector2(2.0, HOUSING_PX), Vector2(r.size.x + 4.0, 5.0))
	draw_rect(housing, SLAT_LIT)
	draw_rect(housing, INK, false, 1.4)
