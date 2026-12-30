class_name GauntletBlockAhead
extends RefCounted
## n45 late-waves: a street block that comes into the window a whole block ahead of Rivet is not
## in the picture yet, but the frame it came in paid for all of it: some six hundred pen strokes
## cut to its shadows, and its furniture's art read back from the graphics card the first time a
## kind is seen (5 to 16 ms, two ticks into every wave). Such a block's hatching and furniture wait,
## hidden, while that is worked out a piece a frame; then they are drawn as they always were. A
## block in the picture or near it is drawn at once.

## Nearer than this to the right edge of the picture nothing waits (m).
const NEAR_M: float = 6.0

## How far right the picture reaches (m); INF: not known, so nothing waits.
var seen_to_m: float = INF
var _jobs: Dictionary[GauntletSegment, Array] = {}
var _items: Dictionary[GauntletSegment, Array] = {}


## The block's hatching and furniture wait, if it is far enough out.
func hold(block: GauntletSegment, items: Array[Node2D]) -> void:
	if _near(block):
		return
	var jobs: Array[Callable] = []
	var boxes: Array[PackedVector2Array] = []
	var offs: PackedVector2Array = GauntletPropShadows.casts(boxes, block)
	for i: int in boxes.size():
		jobs.append(PropShadowInk.inked.bind(boxes[i], offs[i]))
	var arts: Dictionary[String, bool] = GauntletLandmarks.arts(block)
	for art: String in arts:
		jobs.append(GauntletPropArt.read_in.bind(art, arts[art]))
	_jobs[block] = jobs
	_items[block] = items
	for n: Node2D in items:
		n.hide()


## Once a frame: one piece of each waiting block, or the block itself when all is done.
func step() -> void:
	for block: GauntletSegment in _jobs.keys():
		if _jobs[block].is_empty() or _near(block):
			var items: Array[Node2D] = []
			items.assign(_items[block])
			drop(block)
			for n: Node2D in items:
				n.show()
		else:
			var job: Callable = _jobs[block].pop_front()
			job.call()


func drop(block: GauntletSegment) -> void:
	@warning_ignore("return_value_discarded")
	_jobs.erase(block)
	@warning_ignore("return_value_discarded")
	_items.erase(block)


func waits(block: GauntletSegment) -> bool:
	return _jobs.has(block)


func _near(block: GauntletSegment) -> bool:
	return block.start_x <= seen_to_m + NEAR_M
