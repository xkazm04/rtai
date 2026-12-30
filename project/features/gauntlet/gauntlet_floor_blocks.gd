class_name GauntletFloorBlocks
extends RefCounted
## d40 frames: the gauntlet's street paint held per block. GauntletFloor drew every block of the
## street's window (three blocks: frontage, ground marks, the n39 prop shadows, the furniture) on
## one canvas item, so each step of the window (Rivet walking into the next block, as a wave
## starts) re-issued all three: a 29.6 ms draw on the frame a robot wave arrived (gauntlet seed 1,
## night on, `--spans`). Each block now owns one item per layer, under three layer items in the
## old order (frontage + ground of every block, then the shadows, then the furniture), so a window
## step draws only the block that came in; a view change or a perspective eye redraws them all as
## before. The same calls in the same order: the print is unchanged.

const LAYERS: int = 3
const CUT: StringName = &"cut"

## Block layer items drawn since the start (tests, the journal's count).
var drawn: int = 0
var lights: LightLayer
var ahead: GauntletBlockAhead = GauntletBlockAhead.new()
var _layers: Array[Node2D] = []
var _items: Dictionary[GauntletSegment, Array] = {}
var _rev: int = -1
var _of: Object = null


## Holds `window`'s blocks under `parent` (the floor's held child): new blocks get their items
## (drawn this frame), gone ones are freed, kept ones redraw only when the view or `of` (the
## stage) changed. Called from the held child's own draw.
func sync(parent: Node2D, window: Array[GauntletSegment], of: Object) -> void:
	if _layers.is_empty():
		for k: int in LAYERS:
			_layers.append(_item(parent))
	var all: bool = _rev != ViewMode.revision or _of != of or ViewMode.shared().eye_h_m > 0.0
	_rev = ViewMode.revision
	_of = of
	for block: GauntletSegment in _items.keys():
		if not window.has(block):
			var gone: Array[Node2D] = []
			gone.assign(_items[block])
			for n: Node2D in gone:
				n.queue_free()
			ahead.drop(block)
			@warning_ignore("return_value_discarded")
			_items.erase(block)
	for i: int in window.size():
		var block: GauntletSegment = window[i]
		if not _items.has(block):
			_items[block] = _make(block)
		var items: Array[Node2D] = []
		items.assign(_items[block])
		var cut: bool = RouteTail.is_rest(block) and not items[0].has_meta(CUT)
		if cut:  # n45 road-ahead: the block after it paints over its ground
			items[0].set_meta(CUT, true)
		for k: int in LAYERS:
			_layers[k].move_child(items[k], i)
			if all or cut:
				items[k].queue_redraw()


func blocks() -> int:
	return _items.size()


func _make(block: GauntletSegment) -> Array[Node2D]:
	var out: Array[Node2D] = []
	for k: int in LAYERS:
		var n: Node2D = _item(_layers[k])
		@warning_ignore("return_value_discarded")
		n.draw.connect(_paint.bind(n, block, k))
		out.append(n)
	GauntletPrintworks.attach(out[0], block, _of as ArenaStage, lights)
	ahead.hold(block, out.slice(1))
	return out


func _paint(ci: Node2D, block: GauntletSegment, layer: int) -> void:
	drawn += 1
	match layer:
		0:
			GauntletFrontage.draw(ci, block)
			GauntletLandmarks.ground(ci, block)
		1:
			GauntletPropShadows.draw(ci, block)  # n39 gfx: hatched cover shadows under --look-n39
		_:
			GauntletLandmarks.furniture(ci, block)


static func _item(parent: Node2D) -> Node2D:
	var n: Node2D = Node2D.new()
	n.use_parent_material = true
	parent.add_child(n)
	return n
