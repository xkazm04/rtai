class_name RingsideSheet
extends RefCounted
## A protocol v1 `character_sheet` body: the static part from data/tables/ringside_residents.json
## (gtai.ringside-residents/1: name, voice, language, persona, wants, lies_about, base facts) and
## the dynamic part from RingsideStore (facts from judged intents, call memory, promises). A sheet
## replaces the previous one whole on the bridge, so it always carries everything.

const TABLE: String = "res://data/tables/ringside_residents.json"
const SCHEMA: String = "gtai.ringside-residents/1"

## resident id -> its table row.
var residents: Dictionary[String, Dictionary] = {}


static func shipped() -> RingsideSheet:
	var sheet: RingsideSheet = RingsideSheet.new()
	var t: DataTable = DataTable.open(TABLE, SCHEMA)
	for raw: Variant in t.array(t.raw, "residents"):
		var row: Dictionary = raw if raw is Dictionary else {}
		sheet.residents[t.text(row, "id")] = row
	if not t.ok():
		Log.error("ringside", str(t.errors()))
	return sheet


## The sheet of `id` with `store`'s dynamic part ({} for an unknown resident).
func body(id: String, store: RingsideStore) -> Dictionary:
	if not residents.has(id):
		return {}
	var row: Dictionary = residents[id]
	var dynamic: Dictionary = store.character(id)
	var facts: Array = _list(row, "facts").duplicate(true)
	facts.append_array(_list(dynamic, "facts"))
	var out: Dictionary = {
		"id": id,
		"name": str(row.get("name", "")),
		"voice": str(row.get("voice", "")),
		"language": str(row.get("language", "en")),
		"persona": str(row.get("persona", "")),
		"wants": str(row.get("wants", "")),
		"facts": facts,
		"memory": _list(dynamic, "memory"),
		"promises": _list(dynamic, "promises"),
	}
	if row.has("lies_about"):
		out["lies_about"] = str(row["lies_about"])
	return out


static func _list(d: Dictionary, key: String) -> Array:
	var raw: Variant = d.get(key, [])
	return raw if raw is Array else []
