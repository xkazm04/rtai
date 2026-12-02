class_name RobotHitJolt
extends RefCounted
## wk03 CB-04 (05's GA-03 design): `--robot-jolt=on`, the robot hit answer says what the hit did.
## The kick is data (robot_jolt.json): extent x the weapon class's weight x a multiplier on the
## hit's whole factor (CombatArena.damaged k, the figure the wheel pip and the damage number show)
## / the kind's mass, capped. A resisted hit (k <= resisted_max) pings and rings back, an effective
## one (k >= effective_min) rocks; hits inside the cap window add into the robot's current blow
## instead of restarting it. `off` (default) is the n36 answer (RobotHitAnswer's 0.13 / 0.19).

const FLAG: String = "--robot-jolt"
const TABLE: String = "res://data/tables/robot_jolt.json"
const SCHEMA: String = "gtai.robot-jolt/1"
const RESISTED: int = -1
const PLAIN: int = 0
const EFFECTIVE: int = 1

## Tests and dev trials: &"on" / &"off" overrides the launch flag; &"" reads it.
static var mode: StringName = &""
static var _shipped: RobotHitJolt = null

var extent: float = 0.15
var cap_extent: float = 0.26
var cap_window_ticks: int = 6
var release_ticks: int = 8
## MachineJolt's whole-card lean (degrees) and push (m) at gain 1 (gain = kick / extent).
var machine_tilt_deg: float = 10.0
var machine_push_m: float = 0.1
var class_weight: Dictionary[StringName, float] = {}
var mass: Dictionary[StringName, float] = {}
var mount: Dictionary[StringName, float] = {}
var melee_class: Dictionary[StringName, StringName] = {}
var resisted_max: float = 0.5
var resisted_mult: float = 0.55
var plain_mult: float = 0.85
var effective_min: float = 1.5
var effective_mult: float = 1.25
var _hit_class: Dictionary[StringName, StringName] = {}


static func on() -> bool:
	if mode != &"":
		return mode == &"on"
	return _flag() == "on"


static func shipped() -> RobotHitJolt:
	if _shipped == null:
		_shipped = from_table(DataTable.open(TABLE, SCHEMA))
	return _shipped


static func from_table(t: DataTable) -> RobotHitJolt:
	var j: RobotHitJolt = RobotHitJolt.new()
	j.extent = t.num(t.raw, "extent")
	j.cap_extent = t.num(t.raw, "cap_extent")
	j.cap_window_ticks = t.integer(t.raw, "cap_window_ticks")
	j.release_ticks = t.integer(t.raw, "release_ticks")
	j.machine_tilt_deg = t.num(t.raw, "machine_tilt_deg")
	j.machine_push_m = t.num(t.raw, "machine_push_m")
	j.class_weight = _nums(t, t.object(t.raw, "class_weight"))
	j.mass = _nums(t, t.object(t.raw, "mass"))
	j.mount = _nums(t, t.object(t.raw, "mount"))
	var mc: Dictionary = t.object(t.raw, "melee_class")
	for id: String in mc:
		j.melee_class[StringName(id)] = StringName(t.text(mc, id))
	var f: Dictionary = t.object(t.raw, "factor")
	j.resisted_max = t.num(f, "resisted_max")
	j.resisted_mult = t.num(f, "resisted_mult")
	j.plain_mult = t.num(f, "plain_mult")
	j.effective_min = t.num(f, "effective_min")
	j.effective_mult = t.num(f, "effective_mult")
	if not t.ok():
		Log.warn("robot-jolt", "; ".join(t.errors()))
	return j


## RESISTED / PLAIN / EFFECTIVE of a hit's whole factor `k`.
func read(k: float) -> int:
	if k <= resisted_max:
		return RESISTED
	return EFFECTIVE if k >= effective_min else PLAIN


## The kick of one hit (before the cap): `weapon`'s class weight x the read's multiplier / mass.
func kick(kind: StringName, weapon: StringName, k: float) -> float:
	var mult: float = plain_mult
	match read(k):
		RESISTED:
			mult = resisted_mult
		EFFECTIVE:
			mult = effective_mult
	var w: float = class_weight.get(class_of(weapon), 1.0)
	var m: float = mass.get(kind, mass.get(&"default", 1.0))
	return minf(extent * w * mult / maxf(m, 0.01), cap_extent)


## A hit landing `age` ticks into a blow of kick `current`: the summed kick, at most the cap
## (the caller keeps the blow's clock when `age` is inside the cap window).
func add(current: float, hit: float, age: int) -> float:
	if age < 0 or age >= cap_window_ticks:
		return minf(hit, cap_extent)
	return minf(maxf(current, hit) + minf(current, hit) * 0.5, cap_extent)


func mount_of(kind: StringName) -> float:
	return mount.get(kind, mount.get(&"default", 0.9))


## The jolt class of `weapon`: melee_class, else weapons.json hit_class, else medium.
func class_of(weapon: StringName) -> StringName:
	if melee_class.has(weapon):
		return melee_class[weapon]
	if _hit_class.is_empty():
		for w: WeaponSpec in WeaponTable.shipped().weapons.values():
			_hit_class[w.id] = w.hit_class
	return _hit_class.get(weapon, &"medium")


static func _nums(t: DataTable, d: Dictionary) -> Dictionary[StringName, float]:
	var out: Dictionary[StringName, float] = {}
	for key: String in d:
		out[StringName(key)] = t.num(d, key)
	return out


static func _flag() -> String:
	return LaunchArgs.value(FLAG)
