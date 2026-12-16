extends Node
## Measure completed play from the first input to the live outcome. The same advance
## call drives a human, the accelerated check, key frames, normal clock and film.
signal result(outcome: StringName)

const FOLDER: String = "res://../build/field/"
const LIMIT: int = 10800
const EARLY: Array[int] = [30, 120, 300, 540, 780, 1050, 1440, 1800, 2160, 2580, 2940, 3240, 3550]
var _mode: String
var _dir: String
var _run: FieldSession
var _step: int = 0
var _outcome: StringName
var _previous: int = 0
var _intervals: Array[int] = []
var _frames: Array[int] = []
var _ticks: Array[int] = []
var _closed: bool = false
var _tail: int = 0


## Measure the first 270 board frames in the same process and put
## each cap in its own folder, separate from a direct launch.
func measure_board(id: String, high_rate: bool) -> bool:
	_dir = FOLDER + ("fast/" if high_rate else "warm/") + id + "/"
	var intervals: Array[int] = []
	var last: int = 0
	for frame: int in 270:
		await RenderingServer.frame_post_draw
		var now: int = Time.get_ticks_usec()
		if last:
			intervals.append(now - last)
		last = now
	var file: FileAccess = FileAccess.open(_dir + "board.json", FileAccess.WRITE)
	return file != null and file.store_string(JSON.stringify(intervals))


func begin(session: FieldSession, mode: String) -> void:
	_run = session
	var id: String = session.id
	_mode = mode
	if _dir.is_empty():
		_dir = FOLDER + id + "/"
	_ticks = EARLY.duplicate()
	for stamp: String in OS.get_environment("RTAI_FIELD_TICKS").split(",", false):
		if stamp.is_valid_int() and stamp.to_int() > 0 and not _ticks.has(stamp.to_int()):
			_ticks.append(stamp.to_int())
	if mode in ["bench", "film"]:
		@warning_ignore("return_value_discarded")
		RenderingServer.frame_post_draw.connect(_rendered)
	else:
		set_physics_process(false)
		_sample.call_deferred()


func _next() -> void:
	_outcome = _run.advance(true)
	_step = _run.ticks
	if _step >= LIMIT and _outcome.is_empty():
		_outcome = &"timeout"


func _sample() -> void:
	while _outcome.is_empty() and _step < LIMIT:
		_next()
		var save: bool = _mode == "review" and (_step in _ticks or not _outcome.is_empty())
		if save or (_mode == "review" and _step % 50 == 0):
			await RenderingServer.frame_post_draw
		if save:
			var dest: String = ProjectSettings.globalize_path(_dir + str(_step) + ".png")
			if get_viewport().get_texture().get_image().save_png(dest) != OK:
				_outcome = &"image_error"
				break
			_frames.append(_step)
	_finish()


func _physics_process(_dt: float) -> void:
	if _outcome.is_empty() and not _closed:
		_next()


func _rendered() -> void:
	if _closed:
		if _tail > 0:
			_tail -= 1
			if _tail == 0:
				_leave()
		return
	if _mode == "bench" and _step > 0:
		var now: int = Time.get_ticks_usec()
		if _previous:
			_intervals.append(now - _previous)
		_previous = now
	if not _outcome.is_empty():
		_finish()


func _finish() -> void:
	_closed = true
	var summary: Dictionary = {
		"schema": "gtai.field_run/1",
		"ticks": _step,
		"outcome": _outcome,
		"px": str(get_viewport().get_visible_rect().size),
		"intervals": _intervals,
		"frames": _frames,
	}
	if not _run.outcome.is_empty():
		summary["mission"] = _run.receipt()["mission"]
	var file: FileAccess = FileAccess.open(_dir + _mode + ".json", FileAccess.WRITE)
	if not file or not file.store_string(JSON.stringify(summary)):
		Log.warn("field", "Cannot save %s" % _dir)
		get_tree().quit(2)
		return
	if _mode == "film":
		# Let the movie mixer release streaming tracks while the result card is visible.
		for child: Node in _run.game.find_children("*", "", true, false):
			if (
				child is AudioService
				or child is AudioStreamPlayer
				or child is AudioStreamPlayer3D
				or child is AudioStreamPlayer2D
			):
				child.queue_free()
		_tail = 90
		result.emit(_outcome)
	else:
		_leave()


func _leave() -> void:
	get_tree().quit(0 if _outcome == &"win" and _step >= 3600 else 1)
