class_name RobotDeathTable
extends RefCounted
## n36 routes R1: robot_deaths.json read as data. Which death a robot plays per damage type
## (`deaths`: type -> {death, draw}), the blades whose robot rows in signature_kills.json are
## fatalities (`blades`), the arena death kinds that name a type when the weapon id does not
## (`kind_types`), and the bosses (`bosses`: drawn at boss scale; `finishes` are the types that
## end in a boss finish; `blade_finishes` the type death a blade fatality ends in instead of the
## cut; `deaths` its own type deaths ahead of the shared rows: n36 routes2 W2's electric overload).
## RobotDeathType and RobotDeaths read it at runtime; the enemy register reads the same file
## as every robot kind's death routes. Pure data, no state after the load.

const PATH: String = "res://data/tables/robot_deaths.json"
const SCHEMA: String = "gtai.robot_deaths/1"
## The RobotDeathFx kinds a row may name (RobotDeaths.make).
const DRAWS: Array[StringName] = [&"fall", &"cut", &"hole", &"burst", &"overload"]

static var _shipped: RobotDeathTable = null

## Damage type -> the death it plays (DeathPipe.kill_robot's return).
var deaths: Dictionary[StringName, StringName] = {}
## Death -> the RobotDeathFx that draws it (DRAWS).
var draws: Dictionary[StringName, StringName] = {}
var blades: Array[StringName] = []
var kind_types: Dictionary[StringName, StringName] = {}
## Boss archetype -> the types that end in its finish.
var finishes: Dictionary[StringName, Array] = {}
## Boss archetype -> {blade: the type whose death its fatality ends in}.
var blade_finishes: Dictionary[StringName, Dictionary] = {}
## Boss archetype -> {type: its own death} (bosses.<id>.deaths).
var boss_deaths: Dictionary[StringName, Dictionary] = {}
var problems: Array[String] = []


## The shipped table, read once.
static func shipped() -> RobotDeathTable:
	if _shipped == null:
		_shipped = load_table()
		if not _shipped.problems.is_empty():
			Log.warn("robot-deaths", "; ".join(_shipped.problems))
	return _shipped


static func load_table(path: String = PATH) -> RobotDeathTable:
	return from_table(DataTable.open(path, SCHEMA))


static func from_table(t: DataTable) -> RobotDeathTable:
	var out: RobotDeathTable = RobotDeathTable.new()
	if t.ok():
		var rows: Dictionary = t.object(t.raw, "deaths")
		for type: String in rows:
			out._read_death(t, StringName(type), rows[type], out.deaths)
		for b: Variant in t.array(t.raw, "blades"):
			out.blades.append(StringName(str(b)))
		var kinds: Dictionary = t.object(t.raw, "kind_types")
		for k: String in kinds:
			out.kind_types[StringName(k)] = out._type(StringName(str(kinds[k])), "kind_types." + k)
		var bosses: Dictionary = t.object(t.raw, "bosses")
		for id: String in bosses:
			out._read_boss(t, StringName(id), bosses[id])
	out.problems.append_array(t.errors())
	return out


func _read_death(t: DataTable, type: StringName, row: Variant, into: Dictionary) -> void:
	var r: Dictionary = row if row is Dictionary else {}
	var death: StringName = StringName(t.text(r, "death"))
	var draw: StringName = StringName(t.text(r, "draw"))
	if not DRAWS.has(draw):
		problems.append("deaths.%s.draw: %s is no RobotDeathFx" % [type, draw])
		return
	if _type(type, "deaths." + type) != DamageTypes.NONE:
		into[type] = death
		draws[death] = draw


func _read_boss(t: DataTable, archetype: StringName, row: Variant) -> void:
	var r: Dictionary = row if row is Dictionary else {}
	var own: Dictionary = {}
	var rows: Dictionary = r.get("deaths", {})
	for type: String in rows:
		_read_death(t, StringName(type), rows[type], own)
	boss_deaths[archetype] = own
	var types: Array[StringName] = []
	for v: Variant in r.get("finishes", []):
		types.append(_type(StringName(str(v)), "bosses.%s.finishes" % archetype))
	finishes[archetype] = types
	var by_blade: Dictionary = {}
	var raw: Dictionary = r.get("blade_finishes", {})
	for blade: String in raw:
		by_blade[StringName(blade)] = _type(StringName(str(raw[blade])), "blade_finishes." + blade)
	blade_finishes[archetype] = by_blade


## `type` when it is a DamageTypes type with a death row (or a known type for kind_types), else
## NONE with a problem recorded.
func _type(type: StringName, where: String) -> StringName:
	if DamageTypes.known(type):
		return type
	problems.append("%s: %s is no damage type" % [where, type])
	return DamageTypes.NONE


## The death `type` plays, or `fallback` (no row: none, electric, unknown).
func death_of(type: StringName, fallback: StringName) -> StringName:
	return deaths.get(type, fallback)


## The death boss `archetype` plays for `type` by its own row (bosses.<id>.deaths), else
## `fallback` (any other archetype, or a type it has no row for).
func boss_death_of(archetype: StringName, type: StringName, fallback: StringName) -> StringName:
	var own: Dictionary = boss_deaths.get(archetype, {})
	return own.get(type, fallback)


## The RobotDeathFx kind that draws `death` (fall when unknown).
func draw_of(death: StringName) -> StringName:
	return draws.get(death, &"fall")


## True for an archetype drawn at boss scale (the war machine).
func boss(archetype: StringName) -> bool:
	return finishes.has(archetype)


## The death blade `blade`'s fatality on boss `archetype` ends in, or `cut` (the fatality's cut).
func blade_finish(archetype: StringName, blade: StringName, cut: StringName) -> StringName:
	var by_blade: Dictionary = blade_finishes.get(archetype, {})
	var type: StringName = by_blade.get(blade, DamageTypes.NONE)
	return deaths.get(type, cut)
