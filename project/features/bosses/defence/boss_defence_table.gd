class_name BossDefenceTable
extends RefCounted

const PATH: String = "res://data/tables/boss_defence.json"
const SCHEMA: String = "gtai.boss_defence/1"
const IDS: Array[StringName] = [&"king", &"kronk", &"krump", &"servo", &"torque"]

static var _shared: BossDefenceTable
var rows: Dictionary[StringName, Row] = {}
var errors: Array[String] = []


class Row:
	extends RefCounted
	var parry_ticks: int
	var dodge_ticks: int
	var opening_ticks: int
	var brace_hits: int
	var gap_ticks: int
	var wear: float


static func shipped() -> BossDefenceTable:
	if _shared == null:
		_shared = from_table(DataTable.open(PATH, SCHEMA))
		if not _shared.errors.is_empty():
			Log.error("bosses", ", ".join(_shared.errors))
	return _shared


static func from_table(t: DataTable) -> BossDefenceTable:
	var out: BossDefenceTable = BossDefenceTable.new()
	var bosses: Dictionary = t.object(t.raw, "bosses")
	for id: StringName in IDS:
		var data: Dictionary = t.object(bosses, String(id))
		if t.text(data, "id") != String(id):
			out.errors.append("boss_defence: wrong id for %s" % id)
		var row: Row = Row.new()
		row.parry_ticks = t.integer(data, "parry_ticks")
		row.dodge_ticks = t.integer(data, "dodge_ticks")
		row.opening_ticks = t.integer(data, "opening_ticks")
		row.brace_hits = t.integer(data, "brace_hits")
		row.gap_ticks = t.integer(data, "gap_ticks")
		row.wear = t.num(data, "wear")
		out.rows[id] = row
	out.errors.append_array(t.errors())
	if not out.errors.is_empty():
		out.rows.clear()
	return out
