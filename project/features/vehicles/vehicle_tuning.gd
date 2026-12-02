class_name VehicleTuning
extends RefCounted
## The handling constants shared by every VehicleBody, as a data preset (w07 VC-10):
## vehicle_handling.json `presets`, picked with `--car-handling=<id>` (or a menu mode's
## `override`). `shipped` holds exactly the old VehicleBody constants, so the before stays
## bit-identical; `tight` turns in sharper and bumps on kerbs, `loose` slides more.

const FLAG: String = "--car-handling"
const FIELDS: Array[String] = [
	"grip_yaw", "steer_full_v", "steer_high_fade", "restore", "handbrake_yaw", "handbrake_decel"
]

## A menu mode's pick (the DamageResist.mode pattern); "" reads the flag.
static var override: String = ""
static var _active: VehicleTuning = null
static var _active_id: String = ""

var id: String = "shipped"
var grip_yaw: float = 0.85
var steer_full_v: float = 6.0
var steer_high_fade: float = 0.35
var restore: float = 2.2
var handbrake_yaw: float = 1.35
var handbrake_decel: float = 6.0
## Crossing from kerb-side asphalt onto the walk above kerb_bump_mps costs speed x kerb_bump_k.
var kerb_bump: bool = false
var kerb_bump_mps: float = 4.0
var kerb_bump_k: float = 0.94


## The preset in force: the override, else the flag, else shipped (re-read when the pick changes).
static func active() -> VehicleTuning:
	var want: String = override if override != "" else LaunchArgs.value(FLAG)
	if want == "":
		want = "shipped"
	if _active == null or _active_id != want:
		_active = load_preset(VehicleProfile.TABLE, want)
		_active_id = want
	return _active


## Preset `want` of the table at `path`; shipped (the old constants) when the table has none.
static func load_preset(path: String, want: String) -> VehicleTuning:
	var t: VehicleTuning = VehicleTuning.new()
	var table: DataTable = DataTable.open(path, VehicleProfile.SCHEMA)
	var presets: Dictionary = table.raw.get("presets", {})
	var row: Dictionary = presets.get(want, {})
	if row.is_empty():
		if want != "shipped":
			Log.warn("vehicles", "unknown handling preset %s: shipped" % want)
		return t
	t.id = want
	for f: String in FIELDS:
		t.set(f, table.num(row, f))
	t.kerb_bump = row.get("kerb_bump", false)
	return t
