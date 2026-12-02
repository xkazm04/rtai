class_name FlagRegistry
extends RefCounted
## The launch-flag registry (09 CH-01, FP-1): every flag a game scene or shipped script reads is a
## row of data/tables/launch_flags.json. LaunchArgs accepts the live rows (and family prefixes),
## entries check values through invalid(), replays record the `sim` rows. An unreadable table logs
## an error and is an empty registry, so LaunchArgs.unknown() then names every arg (never silent).

const TABLE: String = "res://data/tables/launch_flags.json"
const SCHEMA: String = "gtai.launch_flags/1"


## One row, typed (GDS-01). `family`: the row is a prefix covering `<flag><id>` (FP-6).
class Row:
	extends RefCounted
	var id: String = ""
	var flag: String = ""
	var kind: String = ""
	var family: bool = false
	var values: PackedStringArray = []
	var default_value: String = ""
	var before: String = ""
	var sim: bool = false
	var retired: bool = false
	## FP-9: when it retired and the commit that still has its before (film it from there).
	var retired_on: String = ""
	var before_commit: String = ""


static var _shared: FlagRegistry

var _rows: Dictionary[String, Row] = {}
var _families: Array[Row] = []
var _errors: Array[String] = []


## The shipped table, loaded once per process.
static func shared() -> FlagRegistry:
	if _shared == null:
		_shared = from_file(TABLE)
	return _shared


static func from_file(path: String) -> FlagRegistry:
	var reg: FlagRegistry = parse(FileAccess.get_file_as_string(path), path.get_file())
	if not reg.ok():
		Log.error(
			"flags", "flag registry unreadable, every launch flag is unknown: %s" % reg._errors
		)
	return reg


static func parse(json: String, name: String) -> FlagRegistry:
	var reg: FlagRegistry = FlagRegistry.new()
	var table: DataTable = DataTable.parse(json, SCHEMA, name)
	var flags: Dictionary = table.object(table.raw, "flags") if table.ok() else {}
	for id: String in flags:
		var d: Dictionary = flags[id] if flags[id] is Dictionary else {}
		var r: Row = Row.new()
		r.id = id
		r.flag = table.text(d, "flag")
		r.kind = table.text(d, "kind")
		r.family = d.get("family", false) == true
		var raw: Variant = d.get("values", [])
		var values: Array = raw if raw is Array else []
		r.values = PackedStringArray(values)
		r.default_value = str(d.get("default", ""))
		r.before = str(d.get("before", ""))
		r.sim = d.get("sim", false) == true
		r.retired = d.get("status", "live") == "retired"
		r.retired_on = str(d.get("retired", ""))
		r.before_commit = str(d.get("before_commit", ""))
		if r.family:
			reg._families.append(r)
		else:
			reg._rows[r.flag] = r
	if not table.ok():
		reg._rows.clear()
		reg._families.clear()
		reg._errors = table.errors()
	return reg


func ok() -> bool:
	return _errors.is_empty()


## The live exact flags, sorted (no family prefixes: see is_known()).
func known() -> PackedStringArray:
	var out: PackedStringArray = []
	for flag: String in _rows:
		if not _rows[flag].retired:
			@warning_ignore("return_value_discarded")
			out.append(flag)
	out.sort()
	return out


## The row of `flag` (exact, else the longest live family prefix it extends), or null.
func row(flag: String) -> Row:
	if _rows.has(flag):
		return _rows[flag]
	var best: Row = null
	for fam: Row in _families:
		var longer: bool = best == null or fam.flag.length() > best.flag.length()
		if flag.length() > fam.flag.length() and flag.begins_with(fam.flag) and longer:
			best = fam
	return best


func is_known(flag: String) -> bool:
	var r: Row = row(flag)
	return r != null and not r.retired


## The live rows with `sim: true`, sorted: what a replay tape records (SIM-05).
func sim_flags() -> PackedStringArray:
	var out: PackedStringArray = []
	for flag: String in known():
		if _rows[flag].sim:
			@warning_ignore("return_value_discarded")
			out.append(flag)
	return out


## FP-4: whether the after of `flag` is live given its arg (`present`, `arg_value`). An arm is on
## unless the arg names one of its befores (`before` "a|b"; "" = the bare flag is the before); an
## experiment is on only when passed (and not `=off`). Unknown or retired flags are off.
func on(flag: String, present: bool, arg_value: String) -> bool:
	var r: Row = row(flag)
	if r == null or r.retired:
		return false
	if r.kind != "arm":
		return present and arg_value != "off"
	return not present or not r.before.split("|").has(arg_value)


## "" when `flag` is live and `value` is one of its `values` (any value when it lists none; "" is
## the bare flag), else the offending `--x=v` (`--x` for an unknown or retired flag).
func invalid(flag: String, value: String) -> String:
	var r: Row = row(flag)
	if r == null or r.retired:
		return flag
	if r.values.is_empty() or r.values.has(value):
		return ""
	return "%s=%s" % [flag, value]
