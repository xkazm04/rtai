class_name HitchSession
extends RefCounted
## TEL-03 v2 (PF-02): one hitch log per process, `user://logs/hitches/<utc>-<pid>.jsonl`, opened by
## a session header line (what ran, where, how) so a record can be read without guessing the build.
## The folder keeps the newest KEEP_FILES files and at most KEEP_BYTES in all: one session stops
## writing at SESSION_BYTES, and the older files are cut to the rest when a session starts. The old
## shared `user://logs/hitches.jsonl` is left alone (older builds append to it).

const DIR: String = "user://logs/hitches"
const KEEP_FILES: int = 20
const KEEP_BYTES: int = 8 * 1024 * 1024
const SESSION_BYTES: int = 2 * 1024 * 1024

static var _id: String = ""
static var _rotated: bool = false


## This process's session id: the UTC start time and the pid (sorts by start time).
static func id() -> String:
	if _id == "":
		var utc: String = Time.get_datetime_string_from_system(true).replace(":", "")
		_id = "%s-%d" % [utc, OS.get_process_id()]
	return _id


static func default_path() -> String:
	return DIR.path_join(id() + ".jsonl")


## The header line's fields. `main_scene` is the scene running now when there is one.
static func header() -> Dictionary:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var scene: String = str(ProjectSettings.get_setting("application/run/main_scene", ""))
	if tree != null and tree.current_scene != null and tree.current_scene.scene_file_path != "":
		scene = tree.current_scene.scene_file_path
	var headless: bool = DisplayServer.get_name() == "headless"
	return {
		"kind": "session",
		"session": id(),
		"godot": str(Engine.get_version_info().get("string", "")),
		"exe": not OS.has_feature("editor"),
		"main_scene": scene,
		"device": String(DeviceProfile.shared().id),
		"driver": RenderingServer.get_current_rendering_driver_name(),
		"vsync": -1 if headless else DisplayServer.window_get_vsync_mode(),
		"window": str(DisplayServer.window_get_size()),
		"screen": DisplayServer.window_get_current_screen(),
		"args_hash": _args_hash(),
		"utc": Time.get_datetime_string_from_system(true),
		"pid": OS.get_process_id(),
	}


## A hash of the launch flags this run was given (through LaunchArgs: no second cmdline reader).
static func _args_hash() -> int:
	var parts: PackedStringArray = []
	for flag: String in LaunchArgs.KNOWN_FLAGS:
		if LaunchArgs.has(flag):
			@warning_ignore("return_value_discarded")
			parts.append("%s=%s" % [flag, LaunchArgs.value(flag)])
	return hash(" ".join(parts))


## Deletes the oldest session files in `dir` (never `spare`) until at most `keep_files` remain and
## they hold at most `keep_bytes`. Returns how many it deleted.
static func rotate(dir: String, keep_files: int, keep_bytes: int, spare: String = "") -> int:
	var names: Array[String] = []
	for n: String in DirAccess.get_files_at(dir):
		if n.ends_with(".jsonl") and dir.path_join(n) != spare:
			names.append(n)
	names.sort()
	var sizes: Array[int] = []
	var total: int = 0
	for n: String in names:
		var f: FileAccess = FileAccess.open(dir.path_join(n), FileAccess.READ)
		sizes.append(f.get_length() if f != null else 0)
		total += sizes[-1]
	var deleted: int = 0
	var i: int = 0
	while i < names.size() and (names.size() - i > keep_files or total > keep_bytes):
		if DirAccess.remove_absolute(dir.path_join(names[i])) == OK:
			deleted += 1
		total -= sizes[i]
		i += 1
	return deleted


## Rotates the default folder once per process, before this session's first write.
static func rotate_once() -> void:
	if _rotated:
		return
	_rotated = true
	if DirAccess.make_dir_recursive_absolute(DIR) == OK:
		@warning_ignore("return_value_discarded")
		rotate(DIR, KEEP_FILES - 1, KEEP_BYTES - SESSION_BYTES, default_path())
