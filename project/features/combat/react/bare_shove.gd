class_name BareShove
extends RefCounted
## n34 react 03w: Rivet's picked-up assault rifle has no weapons.json row (quest combat.json's
## branch, no WeaponSpec), so its round never reached FightShove and moved nobody (0 m, 0
## ticks on every cell of the matrix). The round that damages a living hostile now takes the
## pistol's light recipe through the same FightShove as the table guns: hit_feel.json's
## `assault_rifle` row (shove_mps 1.5), a light-class hold. `--rifle-shove=off` = no shove.

static var on: bool:
	get:
		return LaunchArgs.value("--rifle-shove") != "off"
static var _specs: Dictionary[StringName, WeaponSpec] = {}


## A bullet of the light class named `id`: knockback 0 (the table row's shove_mps decides).
static func spec(id: StringName) -> WeaponSpec:
	if not _specs.has(id):
		var w: WeaponSpec = WeaponSpec.new()
		w.id = id
		w.kind = WeaponSpec.Kind.BULLET
		w.hit_class = &"light"
		_specs[id] = w
	return _specs[id]


## After Rivet's spec-less round damaged `victim` (hp was `before`): shove it along the round.
static func land(arena: CombatArena, victim: Fighter, s: Shot, before: float, dir: Vector2) -> void:
	if not on or not s.from_rivet or s.spec != null or not victim.alive() or victim.hp >= before:
		return
	var areas: FightAreas = PlayerShock.areas_of(arena)
	if not areas.fx.has(victim.id):
		areas.fx[victim.id] = FighterFx.new()
	areas.shove.land(arena, victim, spec(s.weapon), dir, false)
