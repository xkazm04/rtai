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

const FLAG: String = "--damage-types"
const TABLE: String = "res://data/tables/enemies.json"
const MIN_K: float = 0.1
const MAX_K: float = 4.0
## Shipped default of the flag (n35 T4 flip; see docs/decisions.md).
const DEFAULT_ON: bool = true

## Tests and dev trials: &"on" / &"off" overrides the launch flag; &"" reads it.
static var mode: StringName = &""
static var _rows: Dictionary[StringName, Row] = {}


class Row:
	var resist: Dictionary[StringName, float] = {}
	var plate_ignore: Array[StringName] = []


## True when typed damage is live (the flag, or `mode` when a test set it).
static func on() -> bool:
	if mode != &"":
		return mode == &"on"
	var v: String = LaunchArgs.value(FLAG)
	return v == "on" if v != "" else DEFAULT_ON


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
## effects), the victim's damage_k and, when on, the type's resist and plate skip.
static func scale(
	arena: CombatArena, victim: Fighter, kind: StringName, killer_id: int, weapon: StringName
) -> float:
	if kind == MeleeLethal.FINISH:
		return 1.0
	var plate: float = FoeArmor.impact(arena, victim, kind, killer_id, weapon)
	if not on():
		return plate * victim.damage_k
	var type: StringName = DamageTypes.resisted_type(weapon)
	if ignores_plate(victim.archetype, type):
		plate = maxf(plate, 1.0)
	return plate * victim.damage_k * k(victim.archetype, type)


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
		if a.has("resist") or a.has("plate_ignore"):
			out[StringName(str(a.get("id", "")))] = _row(a)
	return out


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
	return r
