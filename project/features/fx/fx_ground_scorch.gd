class_name FxGroundScorch
extends Node2D
## d40 frames: the fire scorch held, not re-issued. FxGround redraws every frame (its dropped
## rifles follow Rivet's place), and it drew every burnt patch (FightScorch: up to 24 marks, each
## a hashed ragged blotch of about 100 draw calls) in that same redraw: `draw: fx_ground.gd` p99
## 11.6 ms, max 14.4 ms through a flamethrower wave (gauntlet seed 1, night off, `--spans`). Each
## mark is now its own item, printed when it appears and re-printed only while it fades (its last
## FADE_TICKS); the layer sits first under FxGround, so the order is the old one: the rifles, the
## scorch oldest first, then the scuffs and the residue. The same calls with the same strength:
## the print is unchanged.

## Live items, keyed by the mark (x, y, radius, the tick the fire went out).
var _items: Dictionary[Vector4, FxGroundScorchMark] = {}


func _init() -> void:
	use_parent_material = true


## Matches the items to `scorch.marks` at `tick`: new ones printed, gone ones freed, order kept.
func sync(scorch: FightScorch, tick: int) -> void:
	var live: Dictionary[Vector4, bool] = {}
	for i: int in scorch.marks.size():
		var m: Vector4 = scorch.marks[i]
		live[m] = true
		var item: FxGroundScorchMark = _items.get(m)
		if item == null:
			item = FxGroundScorchMark.new(m)
			add_child(item)
			_items[m] = item
		if item.get_index() != i:
			move_child(item, i)
		item.at_tick(tick)
	for m: Vector4 in _items.keys():
		if not live.has(m):
			_items[m].hide()
			_items[m].queue_free()
			@warning_ignore("return_value_discarded")
			_items.erase(m)


func count() -> int:
	return _items.size()
