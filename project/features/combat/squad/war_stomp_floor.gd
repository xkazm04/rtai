class_name WarStompFloor
extends RefCounted
## wk03 CB-03: the boss floor on the war machine (`--war-stomp=floor`). An archetype row with a
## `boss_floor` block ({max_hit_hp, min_tell_s}, enemies.json) gets floored copies of its weapon
## and alt_weapon: no damage or splash_damage over max_hit_hp, and its telegraph_ticks /
## alt_telegraph_ticks raised to at least min_tell_s. The shared weapon rows stay as written.
## `off` (the default) is the before: the row as written (stomp 48 HP after a 0.8 s tell, cannon
## 56 direct / 36 splash).

const FLAG: String = "--war-stomp"
const FLOOR: StringName = &"floor"

## Tests and dev trials: &"floor" / &"off" overrides the launch flag; &"" reads it.
static var mode: StringName = &""


class Floor:
	extends RefCounted
	var max_hit_hp: float = 0.0
	var min_tell_ticks: int = 0


static func on() -> bool:
	if mode != &"":
		return mode == FLOOR
	return StringName(_flag()) == FLOOR


## Applies every archetype's floor in `t` (the enemies table `roster` was read from) when on.
static func apply(roster: EnemyRoster, t: DataTable) -> void:
	if not on():
		return
	for raw: Variant in t.array(t.raw, "archetypes"):
		var row: Dictionary = raw if raw is Dictionary else {}
		if not row.has("boss_floor"):
			continue
		var a: EnemyRoster.Archetype = roster.archetype(StringName(t.text(row, "id")))
		if a != null:
			floor_archetype(a, read(t, t.object(row, "boss_floor")))


static func read(t: DataTable, block: Dictionary) -> Floor:
	var f: Floor = Floor.new()
	f.max_hit_hp = t.num(block, "max_hit_hp")
	f.min_tell_ticks = CombatTuning.ticks(t.num(block, "min_tell_s"))
	return f


static func floor_archetype(a: EnemyRoster.Archetype, f: Floor) -> void:
	a.weapon = floored(a.weapon, f.max_hit_hp)
	a.telegraph_ticks = maxi(a.telegraph_ticks, f.min_tell_ticks)
	if a.alt_weapon != null:
		a.alt_weapon = floored(a.alt_weapon, f.max_hit_hp)
		a.alt_telegraph_ticks = maxi(a.alt_telegraph_ticks, f.min_tell_ticks)


## A copy of `w` whose damage and splash_damage are at most `cap`.
static func floored(w: EnemyRoster.Weapon, cap: float) -> EnemyRoster.Weapon:
	var c: EnemyRoster.Weapon = EnemyRoster.Weapon.new()
	for p: Dictionary in w.get_property_list():
		var usage: int = p.usage
		var key: StringName = p.name
		if usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
			c.set(key, w.get(key))
	c.damage = minf(c.damage, cap)
	c.splash_damage = minf(c.splash_damage, cap)
	return c


static func _flag() -> String:
	return LaunchArgs.value(FLAG)
