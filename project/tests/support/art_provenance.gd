class_name ArtProvenance
extends RefCounted
## Shipped asset paths from the repository's monthly Steam provenance ledgers.


static func logged_files() -> Dictionary[String, bool]:
	var root: String = ProjectSettings.globalize_path("res://").path_join("..").simplify_path()
	var dir: String = root.path_join("steam/ai-provenance")
	var logged: Dictionary[String, bool] = {}
	for file: String in DirAccess.get_files_at(dir):
		if file.get_extension() != "jsonl":
			continue
		var text: String = FileAccess.get_file_as_string(dir.path_join(file))
		for line: String in text.split("\n", false):
			var row: Variant = JSON.parse_string(line)
			if row is Dictionary:
				var fields: Dictionary = row
				logged[str(fields.get("file", ""))] = true
	return logged
