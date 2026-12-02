extends SceneTree
## wk03 CB-01: the TTK bars from saved reports, no trial run. Prints the n36 S2 bars (with a base),
## the two report-only checks and the weapon niche table; `--out` also writes them as markdown.
## node tools/dev/run.mjs type_ttk_print --ttk=<abs ttk.json> [--base=<abs base-ttk.json>]
##   [--out=<abs .md>]
## Exit 0 when every bar passes, 1 on a MISS, 2 on unreadable input.

const KNOWN_FLAGS: PackedStringArray = ["--ttk", "--base", "--out"]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var report: Dictionary = _read(args.text("--ttk"))
	var base_path: String = args.text("--base")
	var base: Dictionary = _read(base_path) if base_path != "" else {}
	if report.is_empty() or (base_path != "" and base.is_empty()):
		printerr("type_ttk_print needs --ttk=<absolute ttk.json> (and a readable --base)")
		quit(2)
		return
	# Loaded at run time, as type_ttk.gd does: a -s script that names a class reaching an autoload
	# does not compile.
	var script: GDScript = load("res://dev/enemy_ai/type_ttk_s2.gd")
	var page: Array = script.call("page", report, base) if script != null else []
	var lines: Array[String] = []
	lines.assign(page)
	var text: String = "\n".join(lines) + "\n"
	printraw(text)
	var out: String = args.text("--out")
	if out != "":
		var file: FileAccess = FileAccess.open(out, FileAccess.WRITE)
		if file == null or not file.store_string(text):
			quit(2)
			return
	quit(1 if lines.any(func(l: String) -> bool: return l.begins_with("- MISS")) else 0)


func _read(path: String) -> Dictionary:
	if not path.is_absolute_path() or not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	var d: Dictionary = parsed if parsed is Dictionary else {}
	return d if d.get("schema", "") == "gtai.ttk/1" else {}
