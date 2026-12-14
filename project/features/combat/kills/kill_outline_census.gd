class_name KillOutlineCensus
extends RefCounted
## n40 impact: every strip cell whose outline GroundDropShowcase can ask for, from the data, so the
## bake (dev/n40_impact/bake_kill_outlines) and its staleness test walk the same list:
## - a death's own drawn grid (signature_kills.json `cells.grids`, variants too): RigHeadCard.FRAMES
##   across, one row per `cells.at`, the lying row asked;
## - every fall grid of a pitch art (`*_fall.png`, StreetFallBetween.rows_of rows), the lying row;
## - the plan arts' dead strips (StreetDeadPlan.POSES across, one row);
## - the floor pickup's showcase picture and the drawn ground rifle's headings.
## A cell missing here still works: KillOutlines.baked misses and the strip is read back as before.

const ARTS: PackedStringArray = ["p55", "p70"]
const PLAN: String = "plan"
const SHOWCASE: String = "res://features/combat/weapons/art/showcase/%s/assault_rifle.png"


## [{path, grid: Vector2i, frames: Array[Vector2i]}], sorted by path then grid, no duplicates.
static func entries() -> Array[Dictionary]:
	var seen: Dictionary[String, Dictionary] = {}
	for art: String in ARTS:
		for file: String in ResourceLoader.list_directory(StreetWalkerCards.DIR + art):
			if file.ends_with("_fall.png"):
				var path: String = StreetWalkerCards.DIR + art + "/" + file
				_add(seen, path, Vector2i(RigHeadCard.FRAMES, StreetFallBetween.rows_of(path)))
		_add(seen, SHOWCASE % art, Vector2i.ONE)
	for path: String in _death_grids():
		var rows: int = int(path.get_slice("|", 1))
		_add(seen, path.get_slice("|", 0), Vector2i(RigHeadCard.FRAMES, rows))
	for file: String in ResourceLoader.list_directory(StreetWalkerCards.DIR + PLAN):
		if file.begins_with("dead_") and file.ends_with(".png"):
			_add(seen, StreetWalkerCards.DIR + PLAN + "/" + file, Vector2i(StreetDeadPlan.POSES, 1))
	_add(seen, GroundRifle.SHEET, Vector2i(GroundRifle.HEADINGS, 1))
	var keys: Array[String] = seen.keys()
	keys.sort()
	var out: Array[Dictionary] = []
	for k: String in keys:
		out.append(seen[k])
	return out


## The lying row's cells of a grid (every column).
static func frames_of(grid: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for x: int in grid.x:
		out.append(Vector2i(x, grid.y - 1))
	return out


static func _add(seen: Dictionary[String, Dictionary], path: String, grid: Vector2i) -> void:
	if not ResourceLoader.exists(path):
		return
	seen["%s|%d|%d" % [path, grid.x, grid.y]] = {
		"path": path, "grid": grid, "frames": frames_of(grid)
	}


## "<res path>|<rows>" of every death's own grid file, under each art it names.
static func _death_grids() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var t: DataTable = DataTable.open(SignatureKillTable.PATH, SignatureKillTable.SCHEMA)
	for v: Variant in t.array(t.raw, "kills") if t.ok() else []:
		if not v is Dictionary:
			continue
		var d: Dictionary = v
		var rows: Array[Dictionary] = [d]
		var variants: Dictionary = d.get("variants", {})
		for victim: String in variants:
			var patch: Dictionary = variants[victim]
			rows.append(SignatureKillTable.variant_data(d, victim, patch))
		for row: Dictionary in rows:
			_grids_of(KillTrackRows.from_dict(row), out)
	return out


static func _grids_of(e: KillTrackRows.Extra, out: PackedStringArray) -> void:
	if e.cells_at.is_empty():
		return
	for art: Variant in e.grids:
		var by_row: Variant = e.grids[art]
		if not by_row is Dictionary:
			continue
		var files: Dictionary = by_row
		for file: Variant in files.values():
			var path: String = StreetWalkerCards.DIR + str(art) + "/" + str(file)
			@warning_ignore("return_value_discarded")
			out.append("%s|%d" % [path, e.cells_at.size()])
