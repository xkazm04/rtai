extends GutTest
## wk03 CB-03: `--war-stomp=floor` puts the war machine at the boss floor (no hit over 30 HP, no
## tell under 1.0 s; enemies.json war_machine.boss_floor); `off` is the row as written.

const S := EnemyAgent.State


func after_each() -> void:
	WarStompFloor.mode = &""


func _arch(mode: StringName) -> EnemyRoster.Archetype:
	WarStompFloor.mode = mode
	return EnemyRoster.shipped(EnemyRoster.TABLE, true).archetype(&"war_machine")


func test_off_is_the_row_as_written() -> void:
	var a: EnemyRoster.Archetype = _arch(&"off")
	assert_eq(a.alt_weapon.splash_damage, 48.0)
	assert_eq(a.alt_telegraph_ticks, CombatTuning.ticks(0.8))
	assert_eq(a.weapon.damage, 56.0)
	assert_eq(a.weapon.splash_damage, 36.0)
	assert_eq(a.telegraph_ticks, CombatTuning.ticks(1.2))


func test_the_floor_caps_every_hit_and_lifts_every_tell() -> void:
	var a: EnemyRoster.Archetype = _arch(&"floor")
	for w: EnemyRoster.Weapon in [a.weapon, a.alt_weapon]:
		assert_lte(w.damage, 30.0, String(w.id))
		assert_lte(w.splash_damage, 30.0, String(w.id))
	assert_eq(a.alt_weapon.splash_damage, 30.0)
	assert_eq(a.weapon.damage, 30.0)
	assert_gte(a.alt_telegraph_ticks, CombatTuning.ticks(1.0))
	assert_gte(a.telegraph_ticks, CombatTuning.ticks(1.0))
	assert_eq(a.telegraph_ticks, CombatTuning.ticks(1.2))  # already over the floor: kept


func test_the_floor_touches_nothing_but_the_war_machine() -> void:
	WarStompFloor.mode = &"floor"
	var floored: EnemyRoster = EnemyRoster.shipped(EnemyRoster.TABLE, true)
	WarStompFloor.mode = &"off"
	var plain: EnemyRoster = EnemyRoster.shipped(EnemyRoster.TABLE, true)
	assert_eq(floored.weapons[&"stomp"].splash_damage, 48.0)  # the shared row is not edited
	assert_eq(floored.weapons[&"war_cannon"].damage, 56.0)
	for id: StringName in plain.archetypes:
		if id == &"war_machine":
			continue
		var p: EnemyRoster.Archetype = plain.archetypes[id]
		var f: EnemyRoster.Archetype = floored.archetypes[id]
		assert_eq(f.weapon.damage, p.weapon.damage, String(id))
		assert_eq(f.telegraph_ticks, p.telegraph_ticks, String(id))


func test_a_floored_stomp_costs_rivet_30_after_a_one_second_tell() -> void:
	WarStompFloor.mode = &"floor"
	var rng: RandomNumberGenerator = RngRegistry.new(22).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	var squad: ArenaSquad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad
	var h: Fighter = squad.spawn_member(arena, Vector2.ZERO, &"war_machine")
	h.pos = Vector2(2, 0)
	h.facing = Vector2.LEFT
	h.cooldown = 0
	var told: int = -1
	for now: int in range(1, 240):
		arena.step(now)
		var mind: SquadMind = squad.minds[h.id]
		if told < 0 and mind.agent.state == S.WINDUP:
			told = now
		if arena.rivet.hp < arena.rivet.max_hp:
			assert_gte(now - told, CombatTuning.ticks(1.0))
			break
	assert_gt(told, 0)
	assert_almost_eq(arena.rivet.max_hp - arena.rivet.hp, 30.0, 1e-4)


func test_the_launch_flags_switch_the_arms() -> void:
	WarStompFloor.mode = &""
	WarCannonLead.mode = &""
	RobotHitJolt.mode = &""
	LaunchArgs.parse(["--war-stomp=floor", "--war-lead=on", "--robot-jolt=on"])
	assert_true(WarStompFloor.on())
	assert_true(WarCannonLead.on())
	assert_true(RobotHitJolt.on())
	LaunchArgs.parse(["--war-stomp=off", "--war-lead=off", "--robot-jolt=off"])
	assert_false(WarStompFloor.on())
	assert_false(WarCannonLead.on())
	assert_false(RobotHitJolt.on())
	LaunchArgs.parse([])
	assert_false(WarStompFloor.on(), "default off")
	assert_false(WarCannonLead.on(), "default off")
	assert_false(RobotHitJolt.on(), "default off")
	LaunchArgs.parse()
