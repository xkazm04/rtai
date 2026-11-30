class_name DamageTypes
extends RefCounted
## n35 contract (director stub): the damage type a weapon deals, keyed by the weapon id the kill and
## damage paths already carry. Lane `types` replaces MAP with a `damage_type` field read from
## the weapon tables and keeps these names and signatures; lane `robot-deaths` keys robot deaths
## on them.
## Untyped damage (ghosts, scripted, unknown ids) is NONE and is never resisted (multiplier 1.0).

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

## Provisional map (stub); lane `types` moves it into the weapon tables.
const MAP: Dictionary[StringName, StringName] = {
	&"pistol": PIERCE,
	&"machine_pistol": PIERCE,
	&"gloria": PIERCE,
	&"hand_cannon": PIERCE,
	&"assault-rifle": PIERCE,
	&"shotgun": PIERCE,
	&"gatling": PIERCE,
	&"homing_shard": PIERCE,
	&"plasma_rifle": PLASMA,
	&"ray_gun": PLASMA,
	&"plasma_sword": PLASMA,
	&"flamethrower": FIRE,
	&"molotov": FIRE,
	&"electro_gun": ELECTRIC,
	&"electro_baton": ELECTRIC,
	&"rocket_launcher": BLAST,
	&"mini_nuke": BLAST,
	&"claw": SLASH,
	&"katana": SLASH,
	&"chainsaw": REND,
}


## The damage type of weapon `weapon_id`, or NONE when it has none.
static func of_weapon(weapon_id: StringName) -> StringName:
	return MAP.get(weapon_id, NONE)


## True when `type` is one of ALL.
static func known(type: StringName) -> bool:
	return ALL.has(type)
