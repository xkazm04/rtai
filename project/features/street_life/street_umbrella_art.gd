class_name StreetUmbrellaArt
extends Node2D
## One walker's umbrella (n45 city-cost): open, it keeps its shape and is only carried along;
## before, every umbrella on the screen was cut and sent anew every tick. It is drawn again only
## while it opens or shuts.

var _slot: int = -1
var _open: float = 0.0


## Over the head at `at` (world px) of crowd slot `slot`, `k` open.
func carry(slot: int, at: Vector2, k: float) -> void:
	visible = true
	position = at
	if slot == _slot and k == _open:
		return
	if slot != _slot:  # the higher slot's umbrella lies on top
		RenderingServer.canvas_item_set_draw_index(get_canvas_item(), slot)
	_slot = slot
	_open = k
	queue_redraw()


func _draw() -> void:
	StreetPropArt.umbrella(self, Vector2.ZERO, _open, StreetEnv.unit(_slot, 81))
