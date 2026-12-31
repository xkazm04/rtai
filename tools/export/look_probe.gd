extends Node
## n45 release-look: looks at a run from outside the game (tools/export/look.mjs). It is no part of
## the project: look.mjs names it as an autoload in an override.cfg beside the exe (or beside
## project.godot), so an exported release build runs it as the editor's build does.
## Environment: GTAI_LOOK = the absolute path of a plan (JSON): {"out": folder, "ms": end,
## "keys": [[ms, "1", held ms], ...], "shots": [ms, ...], "drive": [from ms, to ms], "crash": ms}; times count from the
## first frame. It writes look.json (milestones, frame times, the steps in each frame, cars) and shot_<ms>.png.

@warning_ignore_start("return_value_discarded", "unsafe_method_access", "unsafe_property_access")
@warning_ignore_start("unsafe_call_argument", "unsafe_cast", "integer_division")

## One leg of the drive, then the wheel is turned.
const LEG_MS: int = 600
const WHEEL: PackedFloat32Array = [-1, 0, 1, 0, 0, 0, 1, 0, -1, 0, 0, 1, 1, 0, 0, 0, 0]
const MOVES: PackedStringArray = ["move_left", "move_right", "move_up", "move_down"]

var _plan: Dictionary = {}
var _out: String = ""
var _marks: Array[Dictionary] = []
var _frames: PackedFloat32Array = []
## The steps the game made in each frame: 0 = the same picture again, 2 or more = one left out; -1 = no World yet.
var _steps: PackedInt32Array = []
var _tick: int = -1
var _start_us: int = 0
var _last_us: int = 0
var _scene: String = ""
var _world: Node = null
var _ticked: bool = false
var _drawn: bool = false
var _cars: Dictionary = {}
var _places: Array = []
var _back_until: int = 0
var _saves: PackedInt64Array = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 1000
	var read: Variant = JSON.parse_string(
		FileAccess.get_file_as_string(OS.get_environment("GTAI_LOOK"))
	)
	if not read is Dictionary:
		push_error("look: GTAI_LOOK names no plan")
		get_tree().quit(2)
		return
	_plan = read
	_out = str(_plan["out"])
	_mark("autoloads up")
	RenderingServer.frame_post_draw.connect(_on_drawn)


## A milestone with the wall clock too, so the time from the start of the process can be told.
func _mark(what: String) -> void:
	_marks.append({"what": what, "unix": Time.get_unix_time_from_system(), "ms": _ms()})


func _ms() -> int:
	return 0 if _start_us == 0 else (Time.get_ticks_usec() - _start_us) / 1000


func _on_drawn() -> void:
	if not _drawn:
		_drawn = true
		_mark("first frame drawn")


func _process(_delta: float) -> void:
	if _plan.is_empty():
		return
	var now: int = Time.get_ticks_usec()
	if _start_us == 0:
		_start_us = now
	else:
		_frames.append((now - _last_us) / 1000.0)
	_last_us = now
	_watch()
	_count_steps()
	_keys()
	_drive()
	var shots: Array = _plan.get("shots", [])
	while not shots.is_empty() and _ms() >= int(shots[0]):
		_shot(int(shots.pop_front()))
	if _plan.has("crash") and _ms() >= int(_plan["crash"]):  # what does a player get then?
		_mark("felled on purpose")
		_write()
		OS.crash("look.mjs --crash: felled on purpose")
	if _ms() >= int(_plan["ms"]):
		get_tree().quit(0)


## Also when the scene ends the run itself.
func _exit_tree() -> void:
	if not _plan.is_empty():
		_plan = {}
		_write()


func _watch() -> void:
	var scene: Node = get_tree().current_scene
	var path: String = scene.scene_file_path if scene != null else ""
	if path != "" and path != _scene:
		_scene = path
		_ticked = false
		_world = null
		_mark("scene %s" % path)
	if _ticked or scene == null:
		return
	if not is_instance_valid(_world):
		_world = _find_world(scene)
	if _world != null and _world.call(&"context") != null:
		if int(_world.call(&"context").clock.tick()) > 0:
			_ticked = true
			_mark("first step of the game in %s" % path)


func _count_steps() -> void:
	var tick: int = -1
	if _ticked and is_instance_valid(_world):
		tick = int(_world.call(&"context").clock.tick())
	_steps.append(tick - _tick if tick >= 0 and _tick >= 0 else -1)
	_tick = tick


func _find_world(node: Node) -> Node:
	var script: Script = node.get_script()
	if script != null and script.get_global_name() == &"World":
		return node
	for child: Node in node.get_children():
		var found: Node = _find_world(child)
		if found != null:
			return found
	return null


func _keys() -> void:
	var keys: Array = _plan.get("keys", [])
	while not keys.is_empty() and _ms() >= int(keys[0][0]):
		var row: Array = keys.pop_front()
		var code: Key = OS.find_keycode_from_string(str(row[1]))
		_key(code, true)
		get_tree().create_timer(int(row[2]) / 1000.0, true, false, true).timeout.connect(
			_key.bind(code, false)
		)
		_mark("key %s%s" % [OS.get_keycode_string(code), _nearest_car()])


## How far the player stands from the nearest car he can get into ("" without a World).
func _nearest_car() -> String:
	if _world == null or not is_instance_valid(_world):
		return ""
	var service: Object = _world.get(&"vehicles")
	var at: Vector2 = service.get(&"world").call(&"player_pos")
	var best: float = INF
	for body: Object in service.get(&"cars"):
		var pos: Vector2 = body.get(&"pos")
		best = minf(best, pos.distance_to(at))
	return " (he stands at %s, the nearest car is %.1f m off)" % [at.snapped(Vector2(0.1, 0.1)), best]


func _key(code: Key, down: bool) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = down
	Input.parse_input_event(event)


## Holds the gas and the wheel: lane changes, now and then a turn; backs out of whatever holds the
## car. So it goes through every heading.
func _drive() -> void:
	var span: Array = _plan.get("drive", [])
	if span.is_empty() or _ms() < int(span[0]):
		return
	if _ms() > int(span[1]):
		_plan["drive"] = []
		_stick(Vector2.ZERO)
		return
	if _frames.size() % 30 == 0:
		var had: int = _places.size()
		_count_cars(get_tree().root)
		if _places.size() == had and _frames.size() % 90 == 0:  # thrown out of a wreck: the next car
			_key(KEY_1, true)
			get_tree().create_timer(0.1, true, false, true).timeout.connect(_key.bind(KEY_1, false))
		if _held_fast():
			_back_until = _ms() + 3 * LEG_MS
	var wheel: float = WHEEL[_ms() / LEG_MS % WHEEL.size()]
	_stick(Vector2(-wheel, 1.0) if _ms() < _back_until else Vector2(wheel, -1.0))


## True when the car has not got a metre on in the last two seconds.
func _held_fast() -> bool:
	if _places.size() < 5 or _ms() < _back_until + 2000:
		return false
	var a: Array = _places[-5]
	var b: Array = _places[-1]
	return absf(a[1] - b[1]) + absf(a[2] - b[2]) < 1.0


func _stick(dir: Vector2) -> void:
	var want: PackedFloat32Array = [-dir.x, dir.x, -dir.y, dir.y]
	for i: int in MOVES.size():
		if want[i] > 0.0:
			Input.action_press(MOVES[i], want[i])
		else:
			Input.action_release(MOVES[i])


## Which rows of the car sheet have in-between drawings (VehicleCards), and where the player's car is.
func _count_cars(node: Node) -> void:
	var script: Script = node.get_script()
	if script != null and script.get_global_name() == &"VehicleCards":
		var fine: PackedInt32Array = node.get(&"_fine")
		var key: String = str(fine)
		_cars[key] = int(_cars.get(key, 0)) + 1
	if node == _world:
		var service: Object = node.get(&"vehicles")
		var body: Object = service.get(&"driving")
		if body != null:
			var at: Vector2 = body.get(&"pos")
			var nose: int = roundi(rad_to_deg((body.get(&"head") as Vector2).angle()))
			_places.append([_ms(), snappedf(at.x, 0.1), snappedf(at.y, 0.1), nose])
	for child: Node in node.get_children():
		_count_cars(child)


func _shot(ms: int) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	# on a worker thread: a png takes a quarter of a second, which would read as the game's own stall
	_saves.append(WorkerThreadPool.add_task(_save.bind(image, _out.path_join("shot_%06d.png" % ms))))


static func _save(image: Image, path: String) -> void:
	if image.save_png(path) != OK:
		push_error("look: cannot save %s" % path)


func _write() -> void:
	for id: int in _saves:
		WorkerThreadPool.wait_for_task_completion(id)
	var file: FileAccess = FileAccess.open(_out.path_join("look.json"), FileAccess.WRITE)
	var info: Dictionary = {
		"schema": "gtai.release-look/1",
		"debug_build": OS.is_debug_build(),
		"features": ["editor", "template", "release", "test"].filter(OS.has_feature),
		"marks": _marks,
		"frames_ms": Array(_frames).map(func(f: float) -> float: return snappedf(f, 0.01)),
		"steps": Array(_steps),
		"limiter": Engine.max_fps,
		"vsync": DisplayServer.window_get_vsync_mode(),
		"screen_hz": DisplayServer.screen_get_refresh_rate(),
		"car_rows": _cars,
		"places": _places,
		"ram_mb": OS.get_static_memory_usage() / 1048576,
		"video_mb": int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0),
	}
	if file == null or not file.store_string(JSON.stringify(info, "", true) + "\n"):
		push_error("look: cannot write look.json")
