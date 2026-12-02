class_name RunLoadout
extends RefCounted
## wk 02 CL-04: grant weapon and ghost rows before wave 1 (`--start-loadout=<id[,id]>`, a dev
## flag; CL-13's loadout slot reuses it). An id is a gauntlet_bonuses row id or the ref of a
## weapon or ghost row (`chainsaw` = `weapon_chainsaw`). Grants go through GauntletBonusApply, as a
## taken card does, and are listed in the run's result as `loadout`.

const TABLE: String = "res://data/tables/gauntlet_bonuses.json"
const SCHEMA: String = "gtai.gauntlet_bonuses/1"
const KINDS: Array[String] = ["weapon", "ghost"]


## Parse "a,b" into ids (blank entries dropped).
static func parse(text: String) -> Array[StringName]:
	var out: Array[StringName] = []
	for part: String in text.split(",", false):
		if not part.strip_edges().is_empty():
			out.append(StringName(part.strip_edges()))
	return out


## The weapon or ghost row for `id` (row id first, then ref); {} when none.
static func row_for(id: StringName, rows: Array) -> Dictionary:
	var by_ref: Dictionary = {}
	for raw: Variant in rows:
		var row: Dictionary = raw if raw is Dictionary else {}
		var kind: String = row.get("kind", "")
		if not KINDS.has(kind):
			continue
		var row_id: String = row.get("id", "")
		if StringName(row_id) == id:
			return row
		var ref: String = row.get("ref", "")
		if StringName(ref) == id and by_ref.is_empty():
			by_ref = row
	return by_ref


## Grant every id; returns the row ids granted, in order, and records them on `run.loadout`.
## An unknown id or a refused grant is logged and skipped.
static func apply(
	bonuses: GauntletBonusApply, run: GauntletRun, ids: Array[StringName]
) -> Array[StringName]:
	var table: DataTable = DataTable.open(TABLE, SCHEMA)
	var rows: Array = table.array(table.raw, "rows")
	var granted: Array[StringName] = []
	for id: StringName in ids:
		var row: Dictionary = row_for(id, rows)
		if row.is_empty() or not bonuses.apply(row):
			Log.warn("gauntlet", "start loadout: cannot grant %s" % id)
			continue
		var row_id: String = row["id"]
		granted.append(StringName(row_id))
	run.loadout = granted
	return granted
