class_name GauntletBlockAhead
extends RefCounted
## n45 late-waves: a street block comes in at the very edge of the picture, on the frame Rivet
## passes a seam: two ticks into a wave. That frame paid for some six hundred pen strokes cut to
## the block's shadows and for its furniture's art read back from the graphics card the first time
## a kind is seen (4 to 6 ms). Here the block that will come next is read off the street's stream
## (put back as it was), and that same work is done for it a piece a frame in the quiet of the wave
## before. It only fills the keeps the drawing looks in anyway (PropShadowInk, GauntletPropArt): a
## block chosen on the route map instead is worked out as it comes in, as it always was.

## Frames after Rivet passed a seam before the next block is begun: the wave walks in first. At the
## start, and when a road is chosen between two waves, it is quiet already.
const QUIET_FRAMES: int = 300
const SOON_FRAMES: int = 10

var _last: GauntletSegment = null
var _index: int = 0
var _wait: int = 0
var _jobs: Array[Callable] = []


## Once a frame.
func step(street: GauntletStreet) -> void:
	if street.window[-1] != _last:
		_last = street.window[-1]
		_wait = SOON_FRAMES if street.index == _index else QUIET_FRAMES
		_index = street.index
		_jobs.clear()
	elif _wait > 0:
		_wait -= 1
		if _wait == 0:
			_jobs = _pieces(next_block(street))
	elif not _jobs.is_empty():
		var job: Callable = _jobs.pop_back()
		job.call()


## Pieces still to do for the next block.
func left() -> int:
	return _jobs.size()


## The block the seeded sequence will lay after the last one. The stream is put back as it was, so
## the sequence never knows it was looked at.
static func next_block(street: GauntletStreet) -> GauntletSegment:
	var state: int = street._rng.state
	var row: Dictionary = street._rows[street._rng.randi_range(0, street._rows.size() - 1)]
	street._rng.state = state
	return GauntletSegment.new(street._table, row, street.window[-1].end_x())


static func _pieces(block: GauntletSegment) -> Array[Callable]:
	var jobs: Array[Callable] = []
	var boxes: Array[PackedVector2Array] = []
	var offs: PackedVector2Array = GauntletPropShadows.casts(boxes, block)
	for i: int in boxes.size():
		jobs.append(PropShadowInk.inked.bind(boxes[i], offs[i]))
	var arts: Dictionary[String, bool] = GauntletLandmarks.arts(block)
	for art: String in arts:
		jobs.append(GauntletPropArt.read_in.bind(art, arts[art]))
	return jobs
