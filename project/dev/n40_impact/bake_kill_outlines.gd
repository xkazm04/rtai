extends Node
## n40 impact (dev only): bakes res://data/generated/kill_outlines.json, the settled body's outline
## for every cell KillOutlineCensus names, traced by KillOutlines.measure from the strip's own
## pixels (the texture's image, as the game reads it back). Re-run after any kill strip changes:
## `node tools/dev/run.mjs bake_kill_outlines --windowed` (test_kill_outlines fails on a stale md5).
## Windowed only: the plan arts' dead strips are VRAM-compressed, and a headless run decodes another
## of the import's formats than the desktop GPU does, so its alpha (and outline) differs.

const GENERATED_BY: String = "project/dev/n40_impact/bake_kill_outlines.gd"
const RUN: String = "node tools/dev/run.mjs bake_kill_outlines"


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		Log.error("bake", "run windowed: %s --windowed" % RUN)
		get_tree().quit(1)
		return
	var t0: int = Time.get_ticks_msec()
	var strips: Dictionary = {}
	var sources: PackedStringArray = PackedStringArray()
	var cells: int = 0
	for entry: Dictionary in KillOutlineCensus.entries():
		var path: String = entry["path"]
		var image: Image = _image(path)
		if image == null:
			Log.warn("bake", "no pixels: %s" % path)
			continue
		var strip: Dictionary = strips.get(path, {})
		if strip.is_empty():
			var size: Array = [image.get_width(), image.get_height()]
			strip = {"cells": {}, "md5": FileAccess.get_md5(path), "size": size}
		var grid: Vector2i = entry["grid"]
		for frame: Vector2i in entry["frames"]:
			var poly: PackedVector2Array = KillOutlines.measure(image, grid, frame)
			strip["cells"][KillOutlines.cell_key(grid, frame)] = KillOutlines.encode(poly)
			cells += 1
		strips[path] = strip
		@warning_ignore("return_value_discarded")
		sources.append("%s %s" % [path, strip["md5"]])
	_write(strips, sources)
	var ms: int = Time.get_ticks_msec() - t0
	Log.info("bake", "kill outlines: %d strips, %d cells, %d ms" % [strips.size(), cells, ms])
	get_tree().quit()


func _image(path: String) -> Image:
	var tex: Texture2D = load(path) as Texture2D
	var image: Image = tex.get_image() if tex != null else null
	if image != null and image.is_compressed():
		@warning_ignore("return_value_discarded")
		image.decompress()
	return image


func _write(strips: Dictionary, sources: PackedStringArray) -> void:
	var data: Dictionary = {
		"generatedBy": GENERATED_BY,
		"note": "DO NOT EDIT: generated; re-bake with " + RUN + " --windowed",
		"schema": KillOutlines.SCHEMA,
		"sourceSha256": "\n".join(sources).sha256_text(),
		"strips": strips,
	}
	var out: String = ProjectSettings.globalize_path(KillOutlines.PATH)
	var f: FileAccess = FileAccess.open(out, FileAccess.WRITE)
	@warning_ignore("return_value_discarded")
	f.store_string(JSON.stringify(data, "  ", true) + "\n")
	f.close()
