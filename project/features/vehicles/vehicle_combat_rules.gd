class_name VehicleCombatRules
extends RefCounted
## vehicle_combat.json (gtai.vehicle_combat/1, w07 VC-03..): what weapons do to a car, read once.
## The car armour row has the shape of an enemies.json row and goes through DamageResist's own row
## parser and switches (`--damage-types`, `--light-floor`), so cars and robots move together: with
## typed damage off a car takes every hit at 1.0 (a car has no plate), the robots' before.
## TODO(w07 NEED 03): DamageResist gains one public seam (a row's factor for a weapon) that both
## scale() and this call; until 03 grants it this repeats only the clamp and the floor's max.

const TABLE: String = "res://data/tables/vehicle_combat.json"
const SCHEMA: String = "gtai.vehicle_combat/1"

static var _shipped: VehicleCombatRules = null

var armour: DamageResist.Row = DamageResist.Row.new()
var hp_units: Dictionary[StringName, float] = {}
var blast: Dictionary = {}
var wrecks: Dictionary = {}
var ram: Dictionary = {}
var seat: Dictionary = {}


static func shipped() -> VehicleCombatRules:
	if _shipped == null:
		_shipped = load_table(TABLE)
	return _shipped


static func load_table(path: String) -> VehicleCombatRules:
	var r: VehicleCombatRules = VehicleCombatRules.new()
	var t: DataTable = DataTable.open(path, SCHEMA)
	if not t.ok():
		Log.error("vehicles", "; ".join(t.errors()))
		return r
	var cars: Dictionary = t.object(t.raw, "cars")
	r.armour = DamageResist._row(cars)
	var units: Dictionary = t.object(cars, "hp_units")
	for id: String in units:
		r.hp_units[StringName(id)] = t.num(units, id)
	r.blast = t.object(t.raw, "blast")
	r.wrecks = t.object(t.raw, "wrecks")
	r.ram = t.object(t.raw, "ram")
	r.seat = t.object(t.raw, "seat")
	return r


## The factor a `weapon` hit takes on a car: its type's resist (clamped as DamageResist.k does),
## never under the light floor for a light round; 1.0 untyped or with typed damage off.
func factor(weapon: StringName) -> float:
	if not DamageResist.on():
		return 1.0
	var type: StringName = DamageTypes.resisted_type(weapon)
	var k: float = 1.0
	if type != DamageTypes.NONE:
		var raw: float = armour.resist.get(type, 1.0)
		k = clampf(raw, DamageResist.MIN_K, DamageResist.MAX_K)
	var floor_k: float = 0.0
	if DamageResist.floor_on() and DamageResist.is_light(weapon):
		floor_k = armour.light_floor
	return maxf(k, floor_k)


## Car hp (of a 100 hp car) that `amount` fighter hp of `weapon` takes off a `kind` car.
func car_hp(kind: StringName, amount: float, weapon: StringName) -> float:
	var units: float = hp_units.get(kind, hp_units.get(&"sedan", 8.0))
	return amount * factor(weapon) / units * 100.0


## A number from one of the blocks (blast, wrecks, ram, seat), or `fallback`.
func num(block: Dictionary, key: String, fallback: float = 0.0) -> float:
	var v: Variant = block.get(key, fallback)
	return float(str(v)) if (v is float or v is int) else fallback
