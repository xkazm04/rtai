class_name SettingsFile
extends RefCounted
## The disk side of SettingsStore (SAV-10): read one settings file with the JSON class only
## (SEC-02), move a file that does not parse aside as `<name>.corrupt-<unix>.json`, write with
## the SAV-03 protocol (SlotFile), and keep only well-formed binding rows (plain data: action,
## kind, physical_keycode / button_index / axis + axis_value; never InputEvents).

const BINDING_KINDS: Array[String] = ["key", "mouse", "pad_button", "pad_axis"]


## {"data": the parsed file or {} (absent, another schema), "corrupt": it did not parse and was
## moved aside}.
static func read(path: String, schema: String) -> Dictionary:
	if path == "" or not FileAccess.file_exists(path):
		return {"data": {}, "corrupt": false}
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK or not parser.data is Dictionary:
		quarantine(path)
		return {"data": {}, "corrupt": true}
	var d: Dictionary = parser.data
	return {"data": d if d.get("schema") == schema else {}, "corrupt": false}


## The Platform autoload's profile dir, looked up at run time (a -s script compiles this class
## before the autoloads exist).
static func profile_dir() -> String:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var platform: Node = tree.root.get_node_or_null(^"Platform") if tree != null else null
	return str(platform.call(&"profile_dir")) if platform != null else "user://profile/"


static func quarantine(path: String) -> void:
	var stamp: int = int(Time.get_unix_time_from_system())
	var aside: String = "%s.corrupt-%d.json" % [path.get_basename(), stamp]
	if DirAccess.rename_absolute(path, aside) != OK:
		push_warning("settings: could not move the corrupt %s aside" % path)


static func write(path: String, body: Dictionary) -> Error:
	return SlotFile.write(path, JSON.stringify(body, "  ", true).to_utf8_buffer())


static func clean_bindings(rows: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for raw: Variant in rows:
		if not raw is Dictionary:
			continue
		var row: Dictionary = raw
		if binding_ok(row):
			out.append(row.duplicate(true))
	return out


static func binding_ok(row: Dictionary) -> bool:
	var kind: String = str(row.get("kind", ""))
	if not row.get("action") is String or not BINDING_KINDS.has(kind):
		return false
	match kind:
		"key":
			return _number(row.get("physical_keycode"))
		"pad_axis":
			return _number(row.get("axis")) and _number(row.get("axis_value"))
	return _number(row.get("button_index"))


static func _number(v: Variant) -> bool:
	return v is float or v is int
