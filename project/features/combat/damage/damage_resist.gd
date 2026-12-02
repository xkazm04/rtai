class_name DamageResist
extends RefCounted
## n35 types: per-type resistances, applied once in CombatArena.damage (the one entry point)
## after the raw hit is known and before hp changes: the figure MoveCarry debits is the figure
## credited. `k(kind, type)` is an enemies.json row's `resist[type]` (absent = 1.0) clamped to
## [MIN_K, MAX_K]; a type in its `plate_ignore` skips the front-plate / shield-cover cut (named
## deviation from armour-as-reduction: the owner wants per-type counters). Untyped hits (NONE:
## ghosts, scripted, unknown ids) and the human finisher are never resisted.
## `--damage-types=off` is the before: plate x damage_k only (the old MeleeLethal.damage_scale).
## Default on since the n35 T4 bars passed (docs/decisions.md).
## n36 soften: a row's `light_floor` is the least whole factor (plate x resist) a LIGHT round
## (weapons.json hit_class light, or QUEST_LIGHT) takes on that robot, so light guns lose less on
## an armoured front while every other type keeps its n35 figure. `--light-floor=off` = n35.

const FLAG: String = "--damage-types"
const TABLE: String = "res://data/tables/enemies.json"
const MIN_K: float = 0.1
const MAX_K: float = 4.0
## Shipped default of the flag (n35 T4 flip; see docs/decisions.md).
const DEFAULT_ON: bool = true
const FLOOR_FLAG: String = "--light-floor"
## Shipped default of `--light-floor` (n36 soften S3 flip; see docs/decisions.md).
const FLOOR_DEFAULT_ON: bool = true
## Light rounds with no weapons.json row: the quest assault rifle (combat.json, pierce).
const QUEST_LIGHT: Array[StringName] = [&"assault-rifle"]

## Tests and dev trials: &"on" / &"off" overrides the launch flag; &"" reads it.
static var mode: StringName = &""
## Tests and dev trials: &"on" / &"off" overrides `--light-floor`; &"" reads it.
static var floor_mode: StringName = &""
static var _rows: Dictionary[StringName, Row] = {}
static var _light: Dictionary[StringName, bool] = {}


class Row:
	var resist: Dictionary[StringName, float] = {}
	var plate_ignore: Array[StringName] = []
	var light_floor: float = 0.0


## True when typed damage is live (the flag, or `mode` when a test set it).
static func on() -> bool:
	if mode != &"":
		return mode == &"on"
	var v: String = LaunchArgs.value(FLAG)
	return v == "on" if v != "" else DEFAULT_ON


## True when the light floor is live (typed damage on, and the flag or `floor_mode`).
static func floor_on() -> bool:
	if not on():
		return false
	if floor_mode != &"":
		return floor_mode == &"on"
	var v: String = LaunchArgs.value(FLOOR_FLAG)
	return v == "on" if v != "" else FLOOR_DEFAULT_ON


## The least factor a `weapon` round takes on row `kind`: its light_floor when the floor is live
## and the round is light, else 0 (no floor).
static func light_floor(kind: StringName, weapon: StringName) -> float:
	if not floor_on() or not is_light(weapon):
		return 0.0
	var row: Row = row_of(kind)
	return 0.0 if row == null else row.light_floor


## True for a light round: a weapons.json row of hit_class light, or one of QUEST_LIGHT.
static func is_light(weapon: StringName) -> bool:
	if _light.is_empty():
		for id: StringName in QUEST_LIGHT:
			_light[id] = true
		for w: WeaponSpec in WeaponTable.shipped().weapons.values():
			if w.hit_class == &"light":
				_light[w.id] = true
	return _light.has(weapon)


## The multiplier a `type` hit takes on enemy row `kind`, clamped; 1.0 when untyped or unlisted.
static func k(kind: StringName, type: StringName) -> float:
	var row: Row = row_of(kind)
	if row == null or type == DamageTypes.NONE:
		return 1.0
	var raw: float = row.resist.get(type, 1.0)
	return clampf(raw, MIN_K, MAX_K)


## True when a `type` hit skips enemy row `kind`'s front plate and shield cover.
static func ignores_plate(kind: StringName, type: StringName) -> bool:
	var row: Row = row_of(kind)
	return row != null and type != DamageTypes.NONE and row.plate_ignore.has(type)


## The whole factor CombatArena.damage applies: armour (FoeArmor, called once: it has side
## effects), the victim's damage_k and, when on, the type's resist and plate skip, never under
## the light floor for a light round (n36 soften).
static func scale(
	arena: CombatArena, victim: Fighter, kind: StringName, killer_id: int, weapon: StringName
) -> float:
	if kind == MeleeLethal.FINISH:
		return 1.0
	var plate: float = FoeArmor.impact(arena, victim, kind, killer_id, weapon)
	return factor(victim.archetype, weapon, plate, victim.damage_k)


## wk03 CB-13 seam: the whole factor a `weapon` round takes on enemy row `kind` that met `plate`
## (FoeArmor's figure along the hit; 1.0 = no plate), times the victim's `damage_k`. Pure: the
## type from DamageTypes.resisted_type, the plate skip, the clamped resist and the light floor,
## with no arena or Tonnage side effect. `scale()` is this after FoeArmor.impact; the range read,
## DamageReadout and 07's car rows (`factor_row`) call it so every read agrees with the game.
static func factor(
	kind: StringName, weapon: StringName, plate: float, damage_k: float = 1.0
) -> float:
	return factor_row(row_of(kind), weapon, plate, damage_k)


## `factor` on an explicit row (null = no resist, no skip, no floor): a table that is not
## enemies.json (07's car rows) builds a Row and gets the same formula.
static func factor_row(row: Row, weapon: StringName, plate: float, damage_k: float = 1.0) -> float:
	if not on():
		return plate * damage_k
	var type: StringName = DamageTypes.resisted_type(weapon)
	var resist: float = 1.0
	if row != null and type != DamageTypes.NONE:
		if row.plate_ignore.has(type):
			plate = maxf(plate, 1.0)
		var raw: float = row.resist.get(type, 1.0)
		resist = clampf(raw, MIN_K, MAX_K)
	var f: float = plate * damage_k * resist
	var least: float = row.light_floor if row != null and floor_on() and is_light(weapon) else 0.0
	return maxf(f, least * damage_k)


static func row_of(kind: StringName) -> Row:
	if _rows.is_empty():
		_rows = read(TABLE)
	return _rows.get(kind)


## Every archetype row of the enemies table at `path` that carries a resist or a plate skip.
static func read(path: String) -> Dictionary[StringName, Row]:
	var out: Dictionary[StringName, Row] = {}
	var t: DataTable = DataTable.open(path, "gtai.enemies/1")
	if not t.ok():
		Log.warn("damage-resist", "; ".join(t.errors()))
		return out
	for item: Variant in t.raw.get("archetypes", []):
		var a: Dictionary = item if item is Dictionary else {}
		if a.has("resist") or a.has("plate_ignore") or a.has("light_floor"):
			out[StringName(str(a.get("id", "")))] = _row(a)
	return out


## wk03 CB-13: a Row from a dictionary of an enemies.json row's shape (resist, plate_ignore,
## light_floor): another table (07's car armour) reads its row here and calls factor_row.
static func row_from(a: Dictionary) -> Row:
	return _row(a)


static func _row(a: Dictionary) -> Row:
	var r: Row = Row.new()
	var resist: Dictionary = a.get("resist", {})
	for type: String in resist:
		var v: Variant = resist[type]
		if DamageTypes.known(StringName(type)) and (v is float or v is int):
			r.resist[StringName(type)] = float(str(v))
	for type: Variant in a.get("plate_ignore", []):
		if DamageTypes.known(StringName(str(type))):
			r.plate_ignore.append(StringName(str(type)))
	var floor_v: Variant = a.get("light_floor", 0.0)
	if floor_v is float or floor_v is int:
		r.light_floor = clampf(float(str(floor_v)), 0.0, 1.0)
	return r
