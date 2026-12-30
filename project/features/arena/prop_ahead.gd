class_name PropAhead
extends Node
## n45 first-hitch: the standing props at every pitch this view shows, and the outlines the plan's
## tall ones cut a hidden body by (PropOutlines), made before they are needed. Each cost its frame:
## the boss pitch's cards 22-34 ms at the swap (tick 32), an outline 13-21 ms the first time a body
## went behind a crate row or a dumpster, a boss arena's dressing 8-9 ms at tick 33.
## The load only hands the work over: worker threads ask for the strips, decode them and trace. What
## has arrived is collected before the art turns to the boss pitch, a little a frame, and that
## pitch's set is put together from it.

const KEYS: PackedStringArray = ["art", "print_art"]

## Collecting may take this much of a frame: all 80 strips must be in before the turn at tick 32.
const COLLECT_US: int = 1500

var floor_view: ArenaFloorView = null
var _asked: PackedStringArray = PackedStringArray()
## Collected strips, held until the sets are made (a dressing's: until its own load finds them).
var _held: Array[Resource] = []
var _frames: int = 0
var _outlines: PropOutlines = null
## Worker tasks under way; -1: none.
var _asking: int = -1
var _tracing: int = -1
var _sets_made: bool = false


static func attach(host: Node, floor_now: ArenaFloorView) -> void:
	var ahead: PropAhead = PropAhead.new()
	ahead.floor_view = floor_now
	host.add_child(ahead)


func _ready() -> void:
	var arena: ArenaStage = floor_view.stage as ArenaStage
	if arena == null:
		queue_free()
		return
	if not TextureThreads.allowed():
		return
	var t0: int = Time.get_ticks_usec()
	_outlines = PropOutlines.of(tall(arena), WarmArts.arts())
	_tracing = WorkerThreadPool.add_task(_outlines.run, false, "prop outlines")
	_asking = WorkerThreadPool.add_task(_ask_all.bind(_paths()), false, "prop strips")
	Log.info("arena", "props ahead: %d us" % (Time.get_ticks_usec() - t0))


func _process(_delta: float) -> void:
	_frames += 1
	if _tracing >= 0 and WorkerThreadPool.is_task_completed(_tracing):
		_tracing = _done(_tracing)
		var kept: int = _outlines.keep()
		var n: Array[int] = [kept, _outlines.jobs.size(), _frames]
		Log.info("arena", "props ahead: %d of %d outlines at frame %d" % n)
	if not _sets_made and _collect():
		for art: String in WarmArts.arts():
			@warning_ignore("return_value_discarded")
			PropCards.of_art(art)
		_sets_made = true
		Log.info("arena", "props ahead: both pitches ready at frame %d" % _frames)
	if _sets_made and _tracing < 0:
		set_process(false)  # stays in the tree: it holds the dressing's strips


func _exit_tree() -> void:
	_asking = _done(_asking)
	_tracing = _done(_tracing)


## Takes what the loader's threads have ready, for COLLECT_US; true when all is in.
func _collect() -> bool:
	if _asking >= 0:
		if not WorkerThreadPool.is_task_completed(_asking):
			return false
		_asking = _done(_asking)
	var until: int = Time.get_ticks_usec() + COLLECT_US
	for i: int in range(_asked.size() - 1, -1, -1):
		var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(
			_asked[i]
		)
		if status != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_held.append(ResourceLoader.load_threaded_get(_asked[i]))
			_asked.remove_at(i)
		if Time.get_ticks_usec() > until:
			return false
	return _asked.is_empty()


## Hands a worker task back to the pool (waits for one still running); always -1.
static func _done(task: int) -> int:
	if task >= 0:
		@warning_ignore("return_value_discarded")
		WorkerThreadPool.wait_for_task_completion(task)
	return -1


## The plan's props a body can hide behind.
static func tall(arena: ArenaStage) -> Array[ArenaStation.Prop]:
	var out: Array[ArenaStation.Prop] = []
	for s: ArenaStation in arena.stations.stations:
		for p: ArenaStation.Prop in s.props:
			if ArenaFloorView.PROP_H_M.get(p.kind, 0.0) >= PropOcclusion.MIN_H_M:
				out.append(p)
	return out


## Every prop's strips at each pitch, and the boss arena's dressing at the boss pitch.
func _paths() -> PackedStringArray:
	var out: Dictionary[String, bool] = {}
	var props: Dictionary = PropCards.table().get("props", {})
	for art: String in WarmArts.arts():
		for card: String in props:
			var row: Dictionary = props[card]
			for key: String in KEYS:
				out[str(row.get(key, "")).replace("<art>", art)] = true
	var world: Node = floor_view.get_parent()
	var boss: String = WarmArts.boss_art()
	for node: Node in world.get_children() if world != null and boss != "" else []:
		if node is BossDressing:
			var dressing: BossDressing = node
			for piece: String in dressing.ids:
				out[dressing._path.replace("<piece>", piece).replace("<art>", boss)] = true
	return PackedStringArray(out.keys())


## On a worker thread; `_asked` is the main thread's again once the task is done. A strip an art
## lacks is left to the cards' own fallback.
func _ask_all(paths: PackedStringArray) -> void:
	for path: String in paths:
		if ResourceLoader.has_cached(path) or not ResourceLoader.exists(path, "Texture2D"):
			continue
		if ResourceLoader.load_threaded_request(path, "Texture2D") == OK:
			@warning_ignore("return_value_discarded")
			_asked.append(path)
