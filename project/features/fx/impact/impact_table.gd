class_name ImpactTable
extends RefCounted
## n39 impact: fx_impact.json (gtai.fx_impact/1), one row per earned contact. See the table's doc.

const PATH: String = "res://data/tables/fx_impact.json"
const SCHEMA: String = "gtai.fx_impact/1"

static var _shared: ImpactTable
var rows: Dictionary[StringName, Row] = {}
var chip_cap: int = 0
var errors: Array[String] = []


class Row:
	extends RefCounted
	var id: StringName
	var feel_class: StringName
	var stop_ticks: int
	var stop_gap: int
	var flash_m: float
	var flash_ticks: int
	var lift_m: float
	var far_m: float
	var sparks: int
	var spark_cone: float  # radians
	var spark_reach_m: float
	var spark_ticks: int
	var ring_m: float
	var ring_ticks: int
	var ring_arc: float  # radians; TAU = a whole ring
	var lines: int
	var lines_ticks: int
	var chips: int
	var chip_reach_m: float
	var chip_stay_ticks: int
	var chip_size_k: float
	var cues: Array[StringName] = []
	## Sim ticks after the contact each cue plays (one per cue).
	var cue_delays: Array[int] = []
	## The cues the game already plays on this contact (declared; ImpactSound.stack counts them).
	var base_cues: Array[StringName] = []

	## The ticks after which nothing of this contact moves (the chips rest until chip_stay_ticks).
	func live_ticks() -> int:
		return maxi(maxi(flash_ticks, spark_ticks), maxi(ring_ticks, lines_ticks))


static func shipped() -> ImpactTable:
	if _shared == null:
		_shared = from_table(DataTable.open(PATH, SCHEMA))
		if not _shared.errors.is_empty():
			Log.error("impact", ", ".join(_shared.errors))
	return _shared


static func from_table(t: DataTable) -> ImpactTable:
	var out: ImpactTable = ImpactTable.new()
	out.chip_cap = t.integer(t.raw, "chip_cap")
	var all: Dictionary = t.object(t.raw, "rows")
	for key: String in all:
		var data: Dictionary = t.object(all, key)
		var row: Row = _row(t, data)
		if String(row.id) != key:
			out.errors.append("fx_impact: wrong id for %s" % key)
		if row.cue_delays.size() != row.cues.size():
			out.errors.append("fx_impact: %s needs one cue_delay_ticks per cue" % key)
		out.rows[row.id] = row
	out.errors.append_array(t.errors())
	if not out.errors.is_empty():
		out.rows.clear()
	return out


static func _row(t: DataTable, data: Dictionary) -> Row:
	var row: Row = Row.new()
	row.id = StringName(t.text(data, "id"))
	row.feel_class = StringName(t.text(data, "feel_class"))
	row.stop_ticks = t.integer(data, "stop_ticks")
	row.stop_gap = t.integer(data, "stop_gap_ticks")
	row.flash_m = t.num(data, "flash_m")
	row.flash_ticks = t.integer(data, "flash_ticks")
	row.lift_m = t.num(data, "lift_m")
	row.far_m = t.num(data, "far_m")
	row.sparks = t.integer(data, "sparks")
	row.spark_cone = deg_to_rad(t.num(data, "spark_cone_deg"))
	row.spark_reach_m = t.num(data, "spark_reach_m")
	row.spark_ticks = t.integer(data, "spark_ticks")
	row.ring_m = t.num(data, "ring_m")
	row.ring_ticks = t.integer(data, "ring_ticks")
	row.ring_arc = deg_to_rad(t.num(data, "ring_arc_deg"))
	row.lines = t.integer(data, "lines")
	row.lines_ticks = t.integer(data, "lines_ticks")
	row.chips = t.integer(data, "chips")
	row.chip_reach_m = t.num(data, "chip_reach_m")
	row.chip_stay_ticks = t.integer(data, "chip_stay_ticks")
	row.chip_size_k = t.num(data, "chip_size_k")
	for cue: Variant in t.array(data, "cues"):
		row.cues.append(StringName(str(cue)))
	for delay: Variant in t.array(data, "cue_delay_ticks"):
		row.cue_delays.append(int(str(delay)))
	for cue: Variant in t.array(data, "base_cues"):
		row.base_cues.append(StringName(str(cue)))
	return row
