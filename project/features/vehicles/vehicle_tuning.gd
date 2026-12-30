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

const OPTIONAL: Array[String] = [
	"corner_grip", "power_yaw", "slide_visc", "restore_slide", "hb_spin", "brake_yaw"
]

## A menu mode's pick (the DamageResist.mode pattern); "" reads the flag.
static var override: String = ""
## n45: true while VehicleService steps its cars: hold() asked the flags once for the whole tick
## (they, and CarsN39 and CarsN40, were asked some 56 times a tick).
static var held: bool = false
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
## n39 (optional in a preset row; these defaults are the old model exactly): the grip multiplier
## while the tyres hold, the yaw cap multiplier at full throttle, the slide grip per m/s of slip,
## the slip-restoring yaw while sliding (-1 = restore), the handbrake yaw off the total speed,
## the yaw cap multiplier under the brake (the weight is on the nose: it turns in harder).
var corner_grip: float = 1.0
var power_yaw: float = 1.0
var brake_yaw: float = 1.0
var slide_visc: float = 0.0
var restore_slide: float = -1.0
var hb_spin: bool = false


## The preset in force: the override, else the flag, else shipped (re-read when the pick changes).
static func active() -> VehicleTuning:
	if held:
		return _active
	var want: String = override if override != "" else LaunchArgs.value(FLAG)
	if want == "":
		want = "n39" if CarsN39.on() else "shipped"
	if _active == null or _active_id != want:
		_active = load_preset(VehicleProfile.TABLE, want)
		_active_id = want
	return _active


## Asks every car flag once, for everything until let_go().
static func hold() -> void:
	let_go()
	CarsN39.held = int(CarsN39.on())
	CarsN40.held = int(CarsN40.on())
	@warning_ignore("return_value_discarded")
	active()
	held = true


static func let_go() -> void:
	held = false
	CarsN39.held = -1
	CarsN40.held = -1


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
	for f: String in OPTIONAL:
		if row.has(f):
			t.set(f, row[f])
	return t
