extends GutTest

var arena: CombatArena
var squad: ArenaSquad
var riot: Fighter


func before_each() -> void:
	LaunchArgs.parse(["--foe-sig=riot_cop"])
	arena = CombatArena.new(CombatTuning.shipped(), Events, RngRegistry.new(22).stream(&"combat"))
	squad = ArenaSquad.new(GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45))
	arena.squad_ai = squad
	riot = squad.spawn_member(arena, Vector2.RIGHT, &"riot_cop")
	riot.facing = Vector2.RIGHT


func after_each() -> void:
	LaunchArgs.parse()


func test_directional_plate_requires_the_selected_wall_row() -> void:
	var arch: EnemyRoster.Archetype = squad.pit.roster.archetype(riot.archetype)
	arch.sig = FoeSigRow.from_row(DataTable.new(), {"kind": "wall", "wall_gap_m": 1.1})
	arch.rear_mult = 1.5
	assert_eq(FoeArmor.k(riot, Vector2.LEFT, &"shot", squad), arch.shield_front_mult)
	assert_eq(FoeArmor.k(riot, Vector2.RIGHT, &"shot", squad), arch.rear_mult)
	assert_eq(FoeArmor.k(riot, Vector2.UP, &"shot", squad), 1.0)
	assert_eq(FoeArmor.k(riot, Vector2.LEFT, &"blown", squad), 1.0)
	assert_eq(FoeArmor.k(riot, Vector2.ZERO, &"shot", squad), 1.0)
	for flag: String in ["--foe-sig=none", "--foe-sig=swat"]:
		LaunchArgs.parse([flag])
		for dir: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP]:
			assert_eq(FoeArmor.k(riot, dir, &"shot", squad), 1.0)


func test_front_round_and_blast_apply_their_damage_to_the_body() -> void:
	var arch: EnemyRoster.Archetype = squad.pit.roster.archetype(riot.archetype)
	arch.sig = FoeSigRow.from_row(
		DataTable.new(), {"kind": "wall", "wall_gap_m": 1.1, "plate_front_mult": 0.5}
	)
	var hp: float = riot.hp
	arena.hit_dir = Vector2.LEFT
	arena.damage(riot, hp, arena.rivet.id, &"pistol", &"shot")
	assert_almost_eq(riot.hp, hp * 0.5, 0.0001)
	arena.damage(riot, hp, arena.rivet.id, &"rocket_launcher", &"blown")
	assert_false(riot.alive())


func test_explicit_spawn_uses_its_shield_with_the_signature_enabled() -> void:
	var arch: EnemyRoster.Archetype = squad.pit.roster.archetype(riot.archetype)
	arch.explicit_spawn = true
	arch.sig.plate_front_mult = 0.5
	var hp: float = riot.hp
	arena.hit_dir = Vector2.LEFT
	arena.damage(riot, hp, arena.rivet.id, &"pistol", &"shot")
	assert_almost_eq(riot.hp, hp - hp * arch.shield_front_mult, 0.0001)


func test_claw_blocks_first_front_hit_and_finishes_an_open_side_or_rear() -> void:
	var claw: MeleeCombo = MeleeCombo.new(MeleeTable.shipped())
	claw.press()
	var contact: MeleeContact = MeleeContact.new()
	for dir: Vector2 in [Vector2.LEFT, Vector2.UP, Vector2.RIGHT]:
		var victim: Fighter = squad.spawn_member(arena, Vector2.RIGHT, &"riot_cop")
		victim.facing = Vector2.RIGHT
		arena.hit_dir = dir
		var hit: MeleeLethal.Contact = MeleeLethal.contact(victim, null, claw, dir, arena.tick)
		if dir == Vector2.LEFT:
			assert_eq(hit, MeleeLethal.Contact.BLOCKED)
			assert_true(contact.land(arena, victim, claw, dir, hit))
			assert_eq(victim.hp, victim.max_hp)
			hit = MeleeLethal.contact(victim, null, claw, dir, arena.tick + 1)
		assert_eq(hit, MeleeLethal.Contact.LETHAL)
		assert_true(contact.land(arena, victim, claw, dir, hit))
		assert_false(victim.alive())
