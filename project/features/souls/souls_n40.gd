class_name SoulsN40
extends RefCounted
## Night n40 souls: the lane's flag and its table (data/tables/ghost_n40.json). On with
## --souls-n40=on or under the umbrella --n40=on; an explicit --souls-n40=off wins.

const FLAG: String = "--souls-n40"
const UMBRELLA: String = "--n40"
const PATH: String = "res://data/tables/ghost_n40.json"
const SCHEMA: String = "gtai.ghost_n40/1"

## Tests: 1 forces on, 0 forces off, -1 reads the launch flags.
static var forced: int = -1
static var _table: SoulsN40 = null

var fling_seek_m: float = 0.0
var _errors: Array[String] = []


static func on() -> bool:
	if forced >= 0:
		return forced == 1
	if LaunchArgs.has(FLAG):
		return LaunchArgs.on(FLAG)
	return LaunchArgs.on(UMBRELLA)


static func shipped() -> SoulsN40:
	if _table == null:
		_table = from_table(DataTable.open(PATH, SCHEMA))
	return _table


static func from_table(t: DataTable) -> SoulsN40:
	var s: SoulsN40 = SoulsN40.new()
	s.fling_seek_m = t.num(t.object(t.raw, "dent_fling"), "seek_m")
	s._errors = t.errors()
	return s


func ok() -> bool:
	return _errors.is_empty()
