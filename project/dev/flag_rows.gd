class_name DevFlagRows
extends RefCounted
## The flag registry for an `-s` main script (`extends SceneTree`). Godot compiles such a script
## before it registers the autoloads, so it can name neither LaunchArgs nor FlagRegistry (which
## logs through Log): "Identifier not found", and the tool that launches it dies on line one
## (lint: main-script-autoload). This reads the table itself, by FlagRegistry.is_known's rule:
## a live exact row, else the longest family prefix the flag extends, when that one is live.

const TABLE: String = "res://data/tables/launch_flags.json"


## True when `flag` (no value, e.g. "--n39") is a live row of the registry.
static func is_known(flag: String, path: String = TABLE) -> bool:
	var best: Dictionary = {}
	for row: Dictionary in rows(path):
		var name: String = str(row.get("flag", ""))
		if row.get("family", false) != true:
			if name == flag:
				return row.get("status", "live") != "retired"
			continue
		var longer: bool = name.length() > str(best.get("flag", "")).length()
		if flag.length() > name.length() and flag.begins_with(name) and (best.is_empty() or longer):
			best = row
	return not best.is_empty() and best.get("status", "live") != "retired"


## Every row of the table, live and retired ([] when the file cannot be read).
static func rows(path: String = TABLE) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		return out
	var table: Dictionary = parsed
	var flags: Variant = table.get("flags", {})
	if not flags is Dictionary:
		return out
	var by_id: Dictionary = flags
	for row: Variant in by_id.values():
		if row is Dictionary:
			var d: Dictionary = row
			out.append(d)
	return out
