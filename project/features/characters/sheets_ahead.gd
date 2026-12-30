class_name SheetsAhead
extends Node
## n45 first-poses: one place that asks for the sheets a scene can show before one of them is
## shown. Loaded in place, a sheet costs the frame a figure first takes that pose: 20-37 ms for an
## officer's walk or Torque's, 37-57 ms for Rivet's blows read from a cold disk. A worker asks the
## loader's threads; what has arrived is collected for COLLECT_US a frame and held, so the later
## `load()` finds it in the resource cache. It is a child of the view that needs the sheets and
## lets go of them with it. Only WHEN a sheet is read moves, never what is drawn. Which sheets:
## SceneSheets, TorqueActs.sheets.

const COLLECT_US: int = 1000


## One request: `paths` are read on the worker, which fills `asked`; the main thread reads that
## only once the task is done.
class Batch:
	extends RefCounted
	var paths: PackedStringArray
	var asked: PackedStringArray = PackedStringArray()
	var task: int = -1

	func run() -> void:
		for path: String in paths:
			if not ResourceLoader.exists(path, "Texture2D"):
				continue
			if ResourceLoader.load_threaded_request(path, "Texture2D") == OK:
				@warning_ignore("return_value_discarded")
				asked.append(path)

	## True once the worker is through (waits for it with `now`).
	func through(now: bool) -> bool:
		if task >= 0 and (now or WorkerThreadPool.is_task_completed(task)):
			@warning_ignore("return_value_discarded")
			WorkerThreadPool.wait_for_task_completion(task)
			task = -1
		return task < 0


## What this scene keeps loaded.
var held: Array[Resource] = []
var _batches: Array[Batch] = []


## Asks for `paths` for as long as `host` is in the tree. Nothing where no worker may decode
## (headless: TextureThreads); every sheet then loads on its first use, as before.
static func attach(host: Node, paths: PackedStringArray) -> void:
	if not TextureThreads.allowed() or not StreetStrips.enabled() or paths.is_empty():
		return
	var ahead: SheetsAhead = SheetsAhead.new()
	ahead.name = "SheetsAhead"
	ahead.ask(paths)
	host.add_child(ahead)


func ask(paths: PackedStringArray) -> void:
	var batch: Batch = Batch.new()
	batch.paths = paths
	batch.task = WorkerThreadPool.add_task(batch.run, false, "sheets ahead")
	_batches.append(batch)
	set_process(true)


func _process(_delta: float) -> void:
	if collect(COLLECT_US):
		set_process(false)
		Log.info("frames", "sheets ahead: %d for %s" % [held.size(), get_parent().name])


## Takes over what the loader's threads have ready, for `budget_us`; true when all is in.
func collect(budget_us: int) -> bool:
	var until: int = Time.get_ticks_usec() + budget_us
	for b: int in range(_batches.size() - 1, -1, -1):
		var batch: Batch = _batches[b]
		if not batch.through(false):
			continue
		for i: int in range(batch.asked.size() - 1, -1, -1):
			var status: int = ResourceLoader.load_threaded_get_status(batch.asked[i])
			if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				continue
			_take(batch, i)
			if Time.get_ticks_usec() > until:
				return false
		if batch.asked.is_empty():
			_batches.remove_at(b)
	return _batches.is_empty()


## The loader keeps a sheet that was asked for and never fetched: leaving early fetches the rest.
func _exit_tree() -> void:
	for batch: Batch in _batches:
		@warning_ignore("return_value_discarded")
		batch.through(true)
		while not batch.asked.is_empty():
			_take(batch, 0)
	_batches.clear()
	held.clear()


func _take(batch: Batch, i: int) -> void:
	var got: Resource = ResourceLoader.load_threaded_get(batch.asked[i])
	batch.asked.remove_at(i)
	if got != null:
		held.append(got)
