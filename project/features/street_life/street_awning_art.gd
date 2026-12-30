class_name StreetAwningArt
extends Node2D
## One place's canvas awnings, over the people under them (n45: they were drawn anew every tick
## though they hardly ever move). Redrawn only while they roll in or out.

## How far an awning's paint reaches past its rect: the flare, the valance, the ink.
const MARGIN_PX: float = 24.0

var place: StreetPlace
## How far they were out when last drawn.
var drawn_k: float = INF
var _box: Rect2


## Null for a place that has none.
static func mount(parent: Node, of: StreetPlace) -> StreetAwningArt:
	if of.awnings.is_empty():
		return null
	var art: StreetAwningArt = StreetAwningArt.new()
	art.place = of
	art._box = of.awnings[0]
	for a: Rect2 in of.awnings:
		art._box = art._box.merge(a)
	art._box = art._box.grow(MARGIN_PX)
	parent.add_child(art)
	return art


## Out of `view` it is hidden; coming back into it the engine asks for its drawing again.
func refresh(view: Rect2) -> void:
	visible = view.intersects(_box)
	if visible and drawn_k != place.awning_k:
		queue_redraw()


func _draw() -> void:
	drawn_k = place.awning_k
	for a: Rect2 in place.awnings:
		# From its own corner: at city coordinates a stripe is too thin to triangulate.
		draw_set_transform(a.position)
		StreetPropArt.awning(self, Rect2(Vector2.ZERO, a.size), place.awning_k, place.key)
