class_name NewFoeTable
extends RefCounted
## new_foes.json (gtai.new_foes/1): the timings and distances of the n39 street kinds, read once.

const TABLE: String = "res://data/tables/new_foes.json"
const SCHEMA: String = "gtai.new_foes/1"

static var _shipped: NewFoeTable = null

var rows: Dictionary[StringName, Row] = {}
## What the kinds share: the gap between their blows and the pouncers' pair (NewFoePace).
var pace: Row = Row.new()
var errors: Array[String] = []


## One kind's numbers: seconds become ticks through ticks(), metres and hp through num().
class Row:
	extends RefCounted
	var values: Dictionary[String, float] = {}

	func num(key: String) -> float:
		return values.get(key, 0.0)

	func ticks(key: String) -> int:
		return CombatTuning.ticks(num(key))


static func shipped() -> NewFoeTable:
	if _shipped == null:
		_shipped = from_table(DataTable.open(TABLE, SCHEMA))
	return _shipped


static func from_table(t: DataTable) -> NewFoeTable:
	var out: NewFoeTable = NewFoeTable.new()
	for id: StringName in NewFoes.KINDS:
		var raw: Dictionary = t.object(t.raw, String(id))
		var kind: Row = Row.new()
		for key: String in raw:
			kind.values[key] = t.num(raw, key)
		out.rows[id] = kind
	var shared: Dictionary = t.object(t.raw, "pace")
	for key: String in shared:
		out.pace.values[key] = t.num(shared, key)
	out.errors = t.errors()
	if not out.errors.is_empty():
		Log.error("new_foes", str(out.errors))
	return out


func row(id: StringName) -> Row:
	return rows.get(id, null)
