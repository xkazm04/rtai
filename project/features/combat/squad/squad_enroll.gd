class_name SquadEnroll
extends RefCounted
## What a fresh wave member takes from its archetype row the tick ArenaSquad.spawn_member
## enrolls it: its body, its weapon, its mount or shield duty. (Moved out of ArenaSquad
## unchanged, n39: the squad file stays under its cap.)


static func dress(
	squad: ArenaSquad, arena: CombatArena, h: Fighter, a: EnemyRoster.Archetype
) -> void:
	h.archetype = a.id
	h.machine = a.body == &"robot"
	if h.machine:
		h.max_hp = a.hp
		h.hp = a.hp
	h.weapon = &"" if a.weapon.melee else a.production_weapon
	if a.explicit_spawn and not a.weapon.melee:
		h.weapon = a.weapon.id
	if a.weapon.id in [&"rocket", &"turret_gun", &"war_cannon"]:
		FoeRocket.enable_lines(arena, squad.pit.roster)
	if a.explicit_spawn and h.machine:
		h.body_class = &"robot"
	if a.id == &"sentry_turret":
		squad.mounts.pin(h)
	elif a.id == &"shield_robot":
		squad.shield_cover.carriers.append(h)
	h.cooldown = mini(h.cooldown, arena.tuning.weapon(a.production_weapon).cooldown_ticks)
