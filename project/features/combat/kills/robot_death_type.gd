class_name RobotDeathType
extends RefCounted
## n35 deaths D1: which death a robot plays, keyed on the killing blow's damage TYPE
## (DamageTypes), never on the weapon id, so a new weapon of a known type dies its robots for
## free. NONE and ELECTRIC keep today's power-down (`death_robot`; electric's shutdowns are
## signature kills). `--robot-deaths=off` = the before (every robot powers down), `=on` the
## type deaths.
## `--robot-death-as=<type>` (dev probe only) forces the type of every robot death.
## n36 routes R1: the type deaths, the blades and the kind types are data (robot_deaths.json,
## RobotDeathTable), so the enemy register reads the same routes the game plays.
## Pure lookups, no state.

const STANDARD: StringName = &"death_robot"

## The default with no flag (flipped on by D4's DECISION once the matrix bar passed).
const DEFAULT_ON: bool = true

## n36 routes R2: the war machine's blade fatalities (its signature_kills.json blade variants);
## `--war-fatality=off` = the before (a blade kill on it plays the blade's type death).
const WAR_FATALITY_DEFAULT: bool = true

## n36 routes2 W1: the chainsaw fatality's core pop after the plate peel; `--war-saw-pop=off` =
## the before (the rend finish alone).
const WAR_SAW_POP_DEFAULT: bool = false

## n36 routes2 W2: the war machine's electric overload (its robot_deaths.json boss row);
## `--war-overload=off` = the before (an electric kill powers it down, death_robot).
const WAR_OVERLOAD_DEFAULT: bool = false


## `--war-saw-pop=on|off`, else WAR_SAW_POP_DEFAULT.
static func war_saw_pop() -> bool:
	return _on_off("--war-saw-pop", WAR_SAW_POP_DEFAULT)


## `flag`=on|off, else `fallback`.
static func _on_off(flag: String, fallback: bool) -> bool:
	var value: String = LaunchArgs.value(flag)
	if value == "on" or value == "off":
		return value == "on"
	return fallback


## `--war-overload=on|off`, else WAR_OVERLOAD_DEFAULT.
static func war_overload() -> bool:
	return _on_off("--war-overload", WAR_OVERLOAD_DEFAULT)


## The death robot `archetype` killed by `type` plays when it is a boss with its own row for the
## type (W2), else `kind` (what kind_of picked); only with `live` (the type deaths and the flag on).
static func boss_kind(
	archetype: StringName, type: StringName, kind: StringName, live: bool
) -> StringName:
	if not live:
		return kind
	return RobotDeathTable.shipped().boss_death_of(archetype, type, kind)


## `--war-fatality=on|off`, else WAR_FATALITY_DEFAULT.
static func war_fatality() -> bool:
	var value: String = LaunchArgs.value("--war-fatality")
	if value == "on" or value == "off":
		return value == "on"
	return WAR_FATALITY_DEFAULT


## `--robot-deaths=on|off`, else DEFAULT_ON.
static func on() -> bool:
	return enabled(LaunchArgs.value("--robot-deaths"))


static func enabled(value: String) -> bool:
	if value == "on" or value == "off":
		return value == "on"
	return DEFAULT_ON


## The type of a kill by `weapon` whose CombatArena death kind is `kind`: the dev force first,
## a burn death is always fire, then the weapon's type, then the kind's (a blast with no id).
static func of_kill(weapon: StringName, kind: StringName, forced: String = "") -> StringName:
	if DamageTypes.known(StringName(forced)):
		return StringName(forced)
	if kind == &"burned":
		return DamageTypes.FIRE
	var type: StringName = DamageTypes.of_weapon(weapon)
	return type if type != DamageTypes.NONE else kind_types().get(kind, DamageTypes.NONE)


## The death a robot killed by `type` plays: its type death, or STANDARD (none, electric, an
## unknown type, or the flag off).
static func kind_of(type: StringName, live: bool) -> StringName:
	if not live:
		return STANDARD
	return RobotDeathTable.shipped().death_of(type, STANDARD)


## The robot fatality row of blade `weapon` on robot `archetype` (D2), or null: only an explicit
## robot variant counts (the base row is a human's); a boss's only with `war_on` (R2).
static func blade_row(
	table: SignatureKillTable,
	weapon: StringName,
	archetype: StringName,
	war_on: bool = war_fatality()
) -> SignatureKill:
	if table == null or not blades().has(weapon) or archetype == &"":
		return null
	if RobotDeathTable.shipped().boss(archetype) and not war_on:
		return null
	var row: SignatureKill = table.for_weapon(weapon, archetype)
	return row if row != null and row.victim == archetype else null


## The type deaths: damage type -> death (robot_deaths.json `deaths`).
static func kinds() -> Dictionary[StringName, StringName]:
	return RobotDeathTable.shipped().deaths


## The blades with a robot fatality (D2): their signature_kills.json row carries robot variants.
static func blades() -> Array[StringName]:
	return RobotDeathTable.shipped().blades


## CombatArena's death kinds that name a type when the weapon id does not (a fire patch, a blast).
static func kind_types() -> Dictionary[StringName, StringName]:
	return RobotDeathTable.shipped().kind_types
