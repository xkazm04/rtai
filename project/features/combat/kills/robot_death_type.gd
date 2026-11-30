class_name RobotDeathType
extends RefCounted
## n35 deaths D1: which death a robot plays, keyed on the killing blow's damage TYPE
## (DamageTypes), never on the weapon id, so a new weapon of a known type dies its robots for
## free. NONE and ELECTRIC keep today's power-down (`death_robot`; electric's shutdowns are
## signature kills). `--robot-deaths=off` = the before (every robot powers down), `=on` the
## type deaths.
## `--robot-death-as=<type>` (dev probe only) forces the type of every robot death.
## Pure lookups, no state.

const STANDARD: StringName = &"death_robot"
## The type deaths (DeathPipe.kill_robot's return, RobotDeaths' dispatch).
const KINDS: Dictionary[StringName, StringName] = {
	DamageTypes.PIERCE: &"robot_riddled",
	DamageTypes.SLASH: &"robot_cut",
	DamageTypes.REND: &"robot_torn",
	DamageTypes.PLASMA: &"robot_melted",
	DamageTypes.FIRE: &"robot_burnt",
	DamageTypes.BLAST: &"robot_blown",
	DamageTypes.BLUNT: &"robot_crumpled",
}
## The blades with a robot fatality (D2): their signature_kills.json row carries robot variants.
const BLADES: Array[StringName] = [&"katana", &"plasma_sword", &"chainsaw"]
## CombatArena's death kinds that name a type when the weapon id does not (a fire patch, a blast).
const KIND_TYPES: Dictionary[StringName, StringName] = {
	&"burned": DamageTypes.FIRE,
	&"blown": DamageTypes.BLAST,
}

## The default with no flag (flipped on by D4's DECISION once the matrix bar passed).
const DEFAULT_ON: bool = false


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
	return type if type != DamageTypes.NONE else KIND_TYPES.get(kind, DamageTypes.NONE)


## The death a robot killed by `type` plays: its type death, or STANDARD (none, electric, an
## unknown type, or the flag off).
static func kind_of(type: StringName, live: bool) -> StringName:
	if not live:
		return STANDARD
	return KINDS.get(type, STANDARD)


## The robot fatality row of blade `weapon` on robot `archetype` (D2), or null: only an explicit
## robot variant counts (the base row is a human's).
static func blade_row(
	table: SignatureKillTable, weapon: StringName, archetype: StringName
) -> SignatureKill:
	if table == null or not BLADES.has(weapon) or archetype == &"":
		return null
	var row: SignatureKill = table.for_weapon(weapon, archetype)
	return row if row != null and row.victim == archetype else null
