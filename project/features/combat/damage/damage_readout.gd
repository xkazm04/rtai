class_name DamageReadout
extends RefCounted
## wk03 CB-13: what one `weapon` hit does to `h` along `dir`, through the one damage-factor seam
## (DamageResist.factor) so the range, the wheel pip and the damage numbers agree with the game.
## Pure: the plate is FoeArmor.k along the hit with the hit's death kind (a blast skips it, as
## FoeArmor.impact does), with no Tonnage crack, shield block or ally cover side effect. The
## rating is TypeHint's (EFFECTIVE / NORMAL / POOR) on the factor without the victim's damage_k,
## as the wheel reads it.

## Kinds FoeArmor.impact hands a detonating round (a splash row) unplated: the war machine always,
## the shield robot whenever a shield carrier stands (it is one).
const DETONATE_UNPLATED: Array[StringName] = [&"war_machine", &"shield_robot"]

## d40 frames: weapons.json parsed once for the readout (WeaponTable.shipped parses it anew on each
## call: two parses a read, eight a frame for the wheel's pips, 7-11 ms a frame for a second after
## each weapon switch with a robot in sight). Read only here, so the values are the table's.
static var _weapons: WeaponTable = null
static var _weapons_old: bool = false


class Reading:
	extends RefCounted
	## The whole factor CombatArena.damage applies (plate x resist, light floor, damage_k).
	var k: float = 1.0
	## The factor without damage_k: what the rating reads.
	var type_k: float = 1.0
	## Fighter hp one hit takes before the factor (a gun's pellets summed; a melee weapon's first
	## hit), and after it.
	var raw_hp: float = 0.0
	var hp_per_hit: float = 0.0
	## Hits from full hp to a kill (0 when a hit takes nothing).
	var hits_to_kill: int = 0
	var rating: int = TypeHint.NORMAL
	## A light round (DamageResist.is_light), and whether the light floor raised this factor.
	var light: bool = false
	var floored: bool = false
	var skips_plate: bool = false


static func read(h: Fighter, weapon: StringName, dir: Vector2, squad: ArenaSquad) -> Reading:
	var r: Reading = Reading.new()
	var plate: float = plate_of(h, weapon, dir, squad)
	var type: StringName = DamageTypes.resisted_type(weapon)
	r.k = DamageResist.factor(h.archetype, weapon, plate, h.damage_k)
	r.type_k = DamageResist.factor(h.archetype, weapon, plate)
	r.skips_plate = DamageResist.on() and DamageResist.ignores_plate(h.archetype, type)
	r.rating = TypeHint.rate(r.type_k, r.skips_plate)
	r.light = DamageResist.is_light(weapon)
	var least: float = DamageResist.light_floor(h.archetype, weapon)
	var met: float = maxf(plate, 1.0) if r.skips_plate else plate
	var plain: float = met * DamageResist.k(h.archetype, type) if DamageResist.on() else plate
	r.floored = least > 0.0 and plain < least
	r.raw_hp = raw_hp(weapon)
	r.hp_per_hit = r.raw_hp * r.k
	r.hits_to_kill = ceili(h.max_hp / r.hp_per_hit - 1e-6) if r.hp_per_hit > 0.0 else 0
	return r


## The plate a `weapon` hit meets on `h` along `dir`, as FoeArmor.impact finds it: DETONATE_UNPLATED
## take a detonating round (a splash row) unplated; otherwise FoeArmor.k with the hit's death
## kind (FightAreas.kind_of: a rocket or a nuke is `blown` and skips every plate; a shard, a
## molotov's fire and every melee hit meet it).
static func plate_of(h: Fighter, weapon: StringName, dir: Vector2, squad: ArenaSquad) -> float:
	return FoeArmor.k(h, dir, death_kind(h, weapon), squad)


## The kind CombatArena.damage gets for a `weapon` hit on `h` (FoeArmor reads only `blown`).
static func death_kind(h: Fighter, weapon: StringName) -> StringName:
	var table: WeaponTable = weapons()
	if not table.weapons.has(weapon):
		return &"shot"
	var w: WeaponSpec = table.weapon(weapon)
	if w.splash_radius_m > 0.0 and h.archetype in DETONATE_UNPLATED:
		return &"blown"
	return FightAreas.kind_of(w)


## Fighter hp of one unscaled hit: a table gun's damage x pellets / target_hp.human, or a melee
## weapon's (the claw's) first hit.
static func raw_hp(weapon: StringName) -> float:
	var table: WeaponTable = weapons()
	if table.weapons.has(weapon):
		var w: WeaponSpec = table.weapon(weapon)
		var human: float = table.target_hp.get(&"human", 100.0)
		return w.damage * w.pellets / maxf(human, 1.0)
	var m: MeleeTable = (
		MeleeTable.shipped() if weapon == MeleeTable.CLAW else MeleeTable.weapon(weapon)
	)
	return m.hits[0].damage if not m.hits.is_empty() else 0.0


## WeaponTable.shipped() for the cadence profile in force, parsed once (read only).
static func weapons() -> WeaponTable:
	var old: bool = GunCadence.old_profile()
	if _weapons == null or old != _weapons_old:
		_weapons = WeaponTable.shipped(WeaponTable.TABLE, old)
		_weapons_old = old
	return _weapons
