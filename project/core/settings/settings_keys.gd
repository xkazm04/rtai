class_name SettingsKeys
extends RefCounted
## The settings key table (data/tables/settings.json, gtai.settings-keys/1): per key its type
## (bool, enum, float, list), default, options or min/max/step, scope (device or profile) and an
## optional ui block (tab, order, label, rows). A key with no ui block is hidden. `clamp_value`
## is the one place a value is made legal: SettingsStore runs every load and set through it.

const TABLE: String = "res://data/tables/settings.json"
const SCHEMA: String = "gtai.settings-keys/1"
const TYPES: Array[String] = ["bool", "enum", "float", "list"]
const SCOPES: Array[String] = ["device", "profile"]

static var _shipped: SettingsKeys = null

## id -> the table row (as parsed).
var rows: Dictionary[StringName, Dictionary] = {}
## Table order of the ids.
var ids: Array[StringName] = []
var tabs: Array[String] = []
var ok: bool = false


static func shipped() -> SettingsKeys:
	if _shipped == null:
		_shipped = from_json(FileAccess.get_file_as_string(TABLE))
	return _shipped


static func from_json(text: String) -> SettingsKeys:
	var out: SettingsKeys = SettingsKeys.new()
	var parser: JSON = JSON.new()
	if parser.parse(text) != OK or not parser.data is Dictionary:
		return out
	var d: Dictionary = parser.data
	if d.get("schema", "") != SCHEMA:
		return out
	for raw: Variant in d.get("keys", []):
		if not raw is Dictionary:
			continue
		var row: Dictionary = raw
		if _row_ok(row):
			var id: StringName = StringName(str(row["id"]))
			out.rows[id] = row
			out.ids.append(id)
	for tab: Variant in d.get("tabs", []):
		out.tabs.append(str(tab))
	out.ok = not out.ids.is_empty()
	return out


static func _row_ok(row: Dictionary) -> bool:
	var type: String = str(row.get("type", ""))
	if not row.has("id") or not row.has("default") or not TYPES.has(type):
		return false
	if not SCOPES.has(str(row.get("scope", ""))):
		return false
	return type != "enum" or row.get("options", []) is Array


func has(id: StringName) -> bool:
	return rows.has(id)


func type_of(id: StringName) -> String:
	return str(rows[id]["type"])


func scope_of(id: StringName) -> String:
	return str(rows[id]["scope"])


func default_of(id: StringName) -> Variant:
	var v: Variant = rows[id]["default"]
	if v is Array:
		var list: Array = v
		return list.duplicate()
	return v


func options_of(id: StringName) -> Array:
	return rows[id].get("options", [])


## The ids of `scope`, in table order.
func ids_in(scope: String) -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in ids:
		if scope_of(id) == scope:
			out.append(id)
	return out


## The legal entries of `raw` (a parsed file's values) for keys of `scope`, into `values`.
func merge(values: Dictionary[StringName, Variant], raw: Variant, scope: String) -> void:
	if not raw is Dictionary:
		return
	var d: Dictionary = raw
	for k: Variant in d:
		var id: StringName = StringName(str(k))
		if has(id) and scope_of(id) == scope:
			var legal: Variant = clamp_value(id, d[k])
			if legal != null:
				values[id] = legal


## The values of `scope`'s keys, by String id (what a file stores).
func pick(values: Dictionary[StringName, Variant], scope: String) -> Dictionary:
	var out: Dictionary = {}
	for id: StringName in ids_in(scope):
		out[String(id)] = values[id]
	return out


## `v` made legal for key `id`, or null when it can't be (wrong type, not an option).
func clamp_value(id: StringName, v: Variant) -> Variant:
	var row: Dictionary = rows[id]
	match str(row["type"]):
		"bool":
			return v if v is bool else null
		"float":
			if not (v is float or v is int):
				return null
			var x: float = v
			var lo: float = row.get("min", 0.0)
			var hi: float = row.get("max", 1.0)
			return clampf(x, lo, hi)
		"enum":
			var options: Array = row.get("options", [])
			return _option(options, v)
		"list":
			return _string_list(v)
	return null


static func _option(options: Array, v: Variant) -> Variant:
	var is_number: bool = v is float or v is int
	for o: Variant in options:
		if is_number and (o is float or o is int):
			var a: float = o
			var b: float = v
			if is_equal_approx(a, b):
				return o
		elif o is String and v is String and o == v:
			return o
	return null


static func _string_list(v: Variant) -> Variant:
	if not v is Array:
		return null
	var out: Array = []
	for item: Variant in v:
		if item is String or item is StringName:
			out.append(str(item))
	return out
