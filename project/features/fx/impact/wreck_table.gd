class_name WreckTable
extends RefCounted
## n39 impact: fx_wreck_beats.json (gtai.fx_wreck_beats/1): what a robot's wreck does in the
## second after the kill, one row per robot kind. See the table's doc.

const PATH: String = "res://data/tables/fx_wreck_beats.json"
const SCHEMA: String = "gtai.fx_wreck_beats/1"
const DEFAULT: StringName = &"default"

static var _shared: WreckTable
var rows: Dictionary[StringName, Array] = {}
## Death kinds (CombatArena.kill_landed) whose wreck is thrown apart: nothing is left to short.
var skip_kinds: Array[StringName] = []
## Robot kinds with no beats at all (a boss's own finishes).
var skip: Array[StringName] = []
var max_due: int = 0
## Rubble a blast leaves: the fx_impact.json row, and the blast radii (m) it is for.
var rubble_row: StringName = &""
var rubble_min_m: float = 0.0
var rubble_max_m: float = 0.0
var rubble_delay: int = 0
var errors: Array[String] = []


class Beat:
	extends RefCounted
	var at_ticks: int
	var row: StringName
	## Where on the wreck, from its feet: along the killing blow and across it (m).
	var along_m: float
	var side_m: float


static func shipped() -> WreckTable:
	if _shared == null:
		_shared = from_table(DataTable.open(PATH, SCHEMA))
		if not _shared.errors.is_empty():
			Log.error("impact", ", ".join(_shared.errors))
	return _shared


static func from_table(t: DataTable) -> WreckTable:
	var out: WreckTable = WreckTable.new()
	out.max_due = t.integer(t.raw, "max_due")
	var rubble: Dictionary = t.object(t.raw, "rubble")
	out.rubble_row = StringName(t.text(rubble, "row"))
	out.rubble_min_m = t.num(rubble, "min_m")
	out.rubble_max_m = t.num(rubble, "max_m")
	out.rubble_delay = t.integer(rubble, "delay_ticks")
	for id: Variant in t.array(t.raw, "skip_kinds"):
		out.skip_kinds.append(StringName(str(id)))
	for id: Variant in t.array(t.raw, "skip"):
		out.skip.append(StringName(str(id)))
	var all: Dictionary = t.object(t.raw, "rows")
	for key: String in all:
		var data: Dictionary = t.object(all, key)
		if t.text(data, "id") != key:
			out.errors.append("fx_wreck_beats: wrong id for %s" % key)
		var beats: Array[Beat] = []
		for raw: Dictionary in t.array(data, "beats"):
			beats.append(_beat(t, raw))
		out.rows[StringName(key)] = beats
	out.errors.append_array(t.errors())
	if not out.rows.has(DEFAULT):
		out.errors.append("fx_wreck_beats: no default row")
	if not out.errors.is_empty():
		out.rows.clear()
	return out


## The beats of robot kind `archetype` (the default row for a kind without one; none when it is
## skipped or the table did not load).
func plan(archetype: StringName) -> Array[Beat]:
	var none: Array[Beat] = []
	if skip.has(archetype) or rows.is_empty():
		return none
	var list: Array = rows[archetype] if rows.has(archetype) else rows[DEFAULT]
	var found: Array[Beat] = []
	found.assign(list)
	return found


static func _beat(t: DataTable, data: Dictionary) -> Beat:
	var b: Beat = Beat.new()
	b.at_ticks = t.integer(data, "at_ticks")
	b.row = StringName(t.text(data, "row"))
	b.along_m = t.num(data, "along_m")
	b.side_m = t.num(data, "side_m")
	return b
