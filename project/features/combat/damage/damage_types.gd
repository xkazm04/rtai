class_name DamageTypes
extends RefCounted
## n35 types: the damage type a weapon deals, keyed by the weapon id the kill and damage paths
## already carry. The type is each weapon row's `damage_type` in the weapon tables (weapons.json,
## melee_weapons.json, rivet_melee.json claw + shock, combat.json); ALIASES names the few hit ids
## that are not a weapon row (the burn a fire weapon leaves). Lane `robot-deaths` keys robot
## deaths on these names. Untyped damage (ghosts, scripted, unknown ids) is NONE and is never
## resisted (multiplier 1.0).

const NONE: StringName = &""
const PIERCE: StringName = &"pierce"
const SLASH: StringName = &"slash"
const REND: StringName = &"rend"
const BLUNT: StringName = &"blunt"
const ELECTRIC: StringName = &"electric"
const PLASMA: StringName = &"plasma"
const FIRE: StringName = &"fire"
const BLAST: StringName = &"blast"
const ALL: Array[StringName] = [PIERCE, SLASH, REND, BLUNT, ELECTRIC, PLASMA, FIRE, BLAST]

const TABLES: String = "res://data/tables/"
## Hit ids that are no weapon row: the burn of a lit body (FightAreas) is fire.
const ALIASES: Dictionary[StringName, StringName] = {&"burn": FIRE}
## n35 (lane deaths NEED): ghost moves carry a type for how a robot dies (Tonnage's stomps and ram,
## Dent's blast) but are never resisted: `resisted_type` is NONE for them (brief: ghost and
## scripted damage stay untyped for DamageResist).
const GHOSTS: Dictionary[StringName, StringName] = {
	&"stomp": BLUNT,
	&"stomp_wave": BLUNT,
	&"ram": BLUNT,
	&"deploy_tonnage": BLUNT,
	&"dent_blast": BLAST,
}
## The claw's charged shock lands as this id (PlayerShock.WEAPON); its type is rivet_melee shock.
const SHOCK_ID: StringName = &"claw_shock"

static var _map: Dictionary[StringName, StringName] = {}


## The damage type of weapon `weapon_id`, or NONE when it has none.
static func of_weapon(weapon_id: StringName) -> StringName:
	if _map.is_empty():
		_map = read_tables(TABLES)
	return _map.get(weapon_id, NONE)


## The type DamageResist scales `weapon_id` by: its type, except NONE for a ghost move.
static func resisted_type(weapon_id: StringName) -> StringName:
	return NONE if GHOSTS.has(weapon_id) else of_weapon(weapon_id)


## True when `type` is one of ALL.
static func known(type: StringName) -> bool:
	return ALL.has(type)


## Every typed weapon id in the four tables under `dir` (weapons.json wins for an id in two).
static func read_tables(dir: String) -> Dictionary[StringName, StringName]:
	var out: Dictionary[StringName, StringName] = ALIASES.duplicate()
	out.merge(GHOSTS)
	var combat: Dictionary = _raw(dir + "combat.json", "gtai.combat/1")
	var quest: Dictionary = combat.get("weapons", {})
	for id: String in quest:
		_put(out, id, quest[id])
	var rivet: Dictionary = _raw(dir + "rivet_melee.json", "gtai.rivet-melee/1")
	_put(out, String(MeleeTable.CLAW), rivet.get("claw", {}))
	_put(out, String(SHOCK_ID), rivet.get("shock", {}))
	var melee: Dictionary = _raw(dir + "melee_weapons.json", "gtai.melee-weapons/1")
	var blades: Dictionary = melee.get("weapons", {})
	for id: String in blades:
		_put(out, id, blades[id])
	var guns: Dictionary = _raw(dir + "weapons.json", "gtai.weapons/1")
	for row: Variant in guns.get("weapons", []):
		var gun: Dictionary = row if row is Dictionary else {}
		_put(out, str(gun.get("id", "")), gun)
	return out


static func _put(out: Dictionary[StringName, StringName], id: String, row: Variant) -> void:
	var r: Dictionary = row if row is Dictionary else {}
	var type: StringName = StringName(str(r.get("damage_type", "")))
	if id == "":
		return
	if known(type):
		out[StringName(id)] = type


static func _raw(path: String, schema_id: String) -> Dictionary:
	var t: DataTable = DataTable.open(path, schema_id)
	if not t.ok():
		Log.warn("damage-types", "; ".join(t.errors()))
		return {}
	return t.raw
