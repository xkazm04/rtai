class_name HintRules
extends RefCounted
## The first-time control hints as pure rules (UX-09, data/tables/hints.json gtai.hints/1). Each
## frame the layer hands a snapshot it read from the arena and pilot state (ARC-07: no signals):
##   {"t_s": seconds in the mode, "presses": {action: count since the mode began},
##    "weapons": weapons carried, "ghost_ready": bool, "guard_broken": bool, "hp_frac": 0..1,
##    "subtitle": a subtitle is up, "car_near" / "car_burning" / "driveby_refused": 07's car
##    state (a car to get into, Rivet's car on fire, a two-hand gun refused from the window)}
## step() returns the hint id to show ("" = none): at most one plate, the current one until it is
## done, never over a subtitle, the highest priority whose trigger holds next. A done id joins
## `done` (the profile's hints_done) and never shows again.

const TABLE: String = "res://data/tables/hints.json"
const SCHEMA: String = "gtai.hints/1"
const HP_LOW: float = 0.4
## Triggers that are a bool of the snapshot itself.
const SNAP_FLAGS: Array[String] = [
	"ghost_ready", "guard_broken", "car_near", "car_burning", "driveby_refused"
]

var rows: Array[Dictionary] = []
var done: Array[String] = []
var mode: String = "test"
var current: String = ""
var _since_s: float = 0.0
var _presses_at: Dictionary = {}
var _weapons_at_start: int = -1


static func shipped() -> HintRules:
	var r: HintRules = HintRules.new()
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(TABLE)) == OK and parser.data is Dictionary:
		var d: Dictionary = parser.data
		if d.get("schema") == SCHEMA:
			for row: Variant in d.get("rows", []):
				if row is Dictionary:
					r.rows.append(row)
	return r


## The hint to show for `snap` this frame ("" = none).
func step(snap: Dictionary) -> String:
	var t: float = snap.get("t_s", 0.0)
	if _weapons_at_start < 0:
		_weapons_at_start = _int(snap.get("weapons", 0))
	if current != "" and _is_done(_row(current), snap, t):
		done.append(current)
		current = ""
	if current == "":
		current = _next(snap)
		if current != "":
			_since_s = t
			var presses: Dictionary = snap.get("presses", {})
			_presses_at = presses.duplicate()
	return "" if snap.get("subtitle", false) == true else current


func _next(snap: Dictionary) -> String:
	var best: String = ""
	var best_p: int = -1
	for row: Dictionary in rows:
		var id: String = row["id"]
		var p: int = _int(row.get("priority", 0))
		if done.has(id) or not _for_mode(str(row.get("modes", "all"))) or p <= best_p:
			continue
		if triggered(str(row["trigger"]), snap):
			best = id
			best_p = p
	return best


func triggered(trigger: String, snap: Dictionary) -> bool:
	if trigger == "mode_start":
		return true
	if SNAP_FLAGS.has(trigger):
		return snap.get(trigger, false) == true
	if trigger == "weapon_count_up":
		return _int(snap.get("weapons", 0)) > _weapons_at_start
	if trigger == "hp_below":
		var hp: float = snap.get("hp_frac", 1.0)
		return hp < HP_LOW
	return false


func _is_done(row: Dictionary, snap: Dictionary, t: float) -> bool:
	var rule: Dictionary = row.get("done", {})
	if rule.has("shown_s"):
		var s: float = rule["shown_s"]
		return t - _since_s >= s
	var need: int = _int(rule.get("action_presses", 1))
	var presses: Dictionary = snap.get("presses", {})
	var got: int = 0
	for action: Variant in rule.get("actions", []):
		got += _int(presses.get(action, 0)) - _int(_presses_at.get(action, 0))
	return got >= need


func _row(id: String) -> Dictionary:
	for row: Dictionary in rows:
		if row["id"] == id:
			return row
	return {}


func _for_mode(modes: String) -> bool:
	return modes == "all" or modes == mode


static func _int(v: Variant) -> int:
	if v is int:
		return v
	if v is float:
		var f: float = v
		return roundi(f)
	return 0
