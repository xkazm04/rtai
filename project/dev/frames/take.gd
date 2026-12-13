extends Node
## The cheap standard take (n39 tooling; tools/film/take.mjs): any scene filmed WITHOUT Movie
## Maker. Movie Maker writes every frame from the first (70 ms a frame at 1280x800 on a busy
## night, more at 1080p), so a take of wave 6 pays for 80 s of film nobody keeps. Here the scene
## plays with the render loop OFF until just before the window (the sim and every _process run,
## nothing is drawn: a few ms a frame), then each drawn frame of the window is read back and
## saved as a JPEG on a worker thread; ffmpeg makes the clip. The scene is a child of this node.
## Environment (a wrapped entry refuses flags it does not know, so nothing here is a flag):
##   GTAI_TAKE_SCENE  res:// path of the scene to film
##   GTAI_TAKE_OUT    absolute folder for f000000.jpg ... and take.json
##   GTAI_TAKE_FROM   the first kept position (default 0)    GTAI_TAKE_COUNT  frames kept
##   GTAI_TAKE_UNIT   frame (default) | tick: FROM counts drawn frames of this run, or ticks of
##                    the first World in the tree (what the game's own logs say)
##   GTAI_TAKE_SETTLE frames drawn before the first kept one (default 30: particles, trails)

const WORLD_WAIT_FRAMES: int = 600
const JPEG_QUALITY: float = 0.93

var _out: String = ""
var _from: int = 0
var _count: int = 0
var _by_tick: bool = false
var _settle: int = 30
var _frame: int = 0
var _kept: int = 0
var _keep: bool = false
var _done: bool = false
var _world: World = null
var _tasks: PackedInt64Array = []
var _first: int = -1
var _last: int = -1
var _size: Vector2i = Vector2i.ZERO
var _preroll_us: int = 0
var _start_us: int = 0


func _ready() -> void:
	var scene: String = OS.get_environment("GTAI_TAKE_SCENE")
	_out = OS.get_environment("GTAI_TAKE_OUT")
	_from = maxi(OS.get_environment("GTAI_TAKE_FROM").to_int(), 0)
	_count = OS.get_environment("GTAI_TAKE_COUNT").to_int()
	_by_tick = OS.get_environment("GTAI_TAKE_UNIT") == "tick"
	if OS.has_environment("GTAI_TAKE_SETTLE"):
		_settle = maxi(OS.get_environment("GTAI_TAKE_SETTLE").to_int(), 0)
	var packed: PackedScene = load(scene) as PackedScene if ResourceLoader.exists(scene) else null
	if packed == null or _count < 1 or not _out.is_absolute_path():
		Log.error(
			"take", "needs GTAI_TAKE_SCENE (a scene), GTAI_TAKE_OUT (abs dir), GTAI_TAKE_COUNT"
		)
		get_tree().quit(2)
		return
	if DirAccess.make_dir_recursive_absolute(_out) != OK:
		Log.error("take", "cannot make %s" % _out)
		get_tree().quit(2)
		return
	process_priority = 1000  # after the scene: its frame is decided when this one looks
	_start_us = Time.get_ticks_usec()
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_post_draw.connect(_drawn)
	add_child(packed.instantiate())


func _process(_delta: float) -> void:
	if _done:
		return
	_frame += 1
	var at: int = _position()
	if _by_tick and at < 0 and _frame > WORLD_WAIT_FRAMES:
		Log.error("take", "no World in the tree after %d frames: use GTAI_TAKE_UNIT=frame" % _frame)
		_finish(1)
		return
	_keep = at >= _from and _kept < _count
	var draw: bool = at >= _from - _settle
	if draw and not RenderingServer.render_loop_enabled:
		_preroll_us = Time.get_ticks_usec() - _start_us
	RenderingServer.render_loop_enabled = draw


## The run's position in the chosen unit: this run's frame, or the World's tick (-1: no World yet).
func _position() -> int:
	if not _by_tick:
		return _frame - 1
	if _world == null or not is_instance_valid(_world):
		_world = _find_world(get_tree().root)
	return _world.context().clock.tick() if _world != null and _world.context() != null else -1


func _find_world(node: Node) -> World:
	if node is World:
		return node
	for child: Node in node.get_children():
		var found: World = _find_world(child)
		if found != null:
			return found
	return null


## After each drawn frame: the window's frames are read back here and saved off the main thread.
func _drawn() -> void:
	if not _keep or _done:
		return
	var image: Image = get_viewport().get_texture().get_image()
	var path: String = _out.path_join("f%06d.jpg" % _kept)
	_size = image.get_size()
	if _first < 0:
		_first = _position()
	_last = _position()
	_kept += 1
	@warning_ignore("return_value_discarded")
	_tasks.append(WorkerThreadPool.add_task(_save.bind(image, path)))
	if _kept >= _count:
		_finish(0)


static func _save(image: Image, path: String) -> void:
	@warning_ignore("return_value_discarded")
	image.save_jpg(path, JPEG_QUALITY)


## The scene ended by itself before the window was full: what was kept is still a take.
func _exit_tree() -> void:
	if not _done and _kept > 0:
		_write()


func _finish(code: int) -> void:
	_done = true
	RenderingServer.render_loop_enabled = true
	_write()
	get_tree().quit(code)


func _write() -> void:
	for id: int in _tasks:
		@warning_ignore("return_value_discarded")
		WorkerThreadPool.wait_for_task_completion(id)
	_tasks.clear()
	var info: Dictionary = {
		"schema": "gtai.take/1",
		"frames": _kept,
		"unit": "tick" if _by_tick else "frame",
		"first": _first,
		"last": _last,
		"run_frames": _frame,
		"width": _size.x,
		"height": _size.y,
		"preroll_ms": _preroll_us / 1000,
		"total_ms": (Time.get_ticks_usec() - _start_us) / 1000,
	}
	var file: FileAccess = FileAccess.open(_out.path_join("take.json"), FileAccess.WRITE)
	if file != null:
		@warning_ignore("return_value_discarded")
		file.store_string(JSON.stringify(info, "  ", true) + "\n")
		file.close()
