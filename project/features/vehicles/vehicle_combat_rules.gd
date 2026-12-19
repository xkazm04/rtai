class_name VehicleCombatRules
extends RefCounted
## vehicle_combat.json (gtai.vehicle_combat/1, w07 VC-03..): what weapons do to a car, read once.
## The car armour row has the shape of an enemies.json row and goes through DamageResist's own row
## parser and switches (`--damage-types`, `--light-floor`), so cars and robots move together: with
## typed damage off a car takes every hit at 1.0 (a car has no plate), the robots' before.
## wk03 CB-13: the row is read by DamageResist.row_from and every factor comes from the one seam,
## DamageResist.factor_row (a car has no plate: plate 1.0).

const TABLE: String = "res://data/tables/vehicle_combat.json"
const SCHEMA: String = "gtai.vehicle_combat/1"

static var _shipped: VehicleCombatRules = null

var armour: DamageResist.Row = DamageResist.Row.new()
var hp_units: Dictionary[StringName, float] = {}
var blast: Dictionary = {}
var wrecks: Dictionary = {}
var ram: Dictionary = {}
var seat: Dictionary = {}
var street_cars: Dictionary = {}
## d40: the cars --cars-n40 adds to each gauntlet segment (street_rows).
var street_cars_n40: Dictionary = {}
var drive_by: Dictionary = {}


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
	r.armour = DamageResist.row_from(cars)
	var units: Dictionary = t.object(cars, "hp_units")
	for id: String in units:
		r.hp_units[StringName(id)] = t.num(units, id)
	r.blast = t.object(t.raw, "blast")
	r.wrecks = t.object(t.raw, "wrecks")
	r.ram = t.object(t.raw, "ram")
	r.seat = t.object(t.raw, "seat")
	r.street_cars = t.raw.get("street_cars", {})
	r.street_cars_n40 = t.raw.get("street_cars_n40", {})
	r.drive_by = t.raw.get("drive_by", {})
	return r


## The gauntlet street's parked car rows per segment id: `street_cars`, and with `more` (d40, the
## n40 cars) each segment's `street_cars_n40` rows after its own (so a row's index stays its key).
func street_rows(more: bool) -> Dictionary:
	if not more:
		return street_cars
	var out: Dictionary = {}
	for id: String in street_cars:
		if id != "doc":
			var own: Array = street_cars[id]
			out[id] = own.duplicate()
	for id: String in street_cars_n40:
		if id != "doc":
			var rows: Array = out.get(id, [])
			var added: Array = street_cars_n40[id]
			rows.append_array(added)
			out[id] = rows
	return out


## The factor a `weapon` hit takes on a car: DamageResist.factor_row on the car row with no plate
## (type resist clamped, the light floor for a light round; 1.0 with typed damage off).
func factor(weapon: StringName) -> float:
	return DamageResist.factor_row(armour, weapon, 1.0)


## Car hp (of a 100 hp car) that `amount` fighter hp of `weapon` takes off a `kind` car.
func car_hp(kind: StringName, amount: float, weapon: StringName) -> float:
	var units: float = hp_units.get(kind, hp_units.get(&"sedan", 8.0))
	return amount * factor(weapon) / units * 100.0


## A number from one of the blocks (blast, wrecks, ram, seat), or `fallback`.
func num(block: Dictionary, key: String, fallback: float = 0.0) -> float:
	var v: Variant = block.get(key, fallback)
	return float(str(v)) if (v is float or v is int) else fallback
