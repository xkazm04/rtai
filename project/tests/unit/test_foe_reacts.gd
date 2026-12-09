extends GutTest
## --squad-reads: instant squad answers to Rivet's hands (FoeReacts over RivetRead).


func _arena(on: bool) -> CombatArena:
	var rng: RandomNumberGenerator = RngRegistry.new(12).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	arena.squad_ai.pit.roster.own_weapons = false
	arena.squad_ai.reacts = FoeReacts.from_table(on)
	arena.rivet.hp = 10000
	arena.rivet.max_hp = 10000
	arena.rivet.pos = Vector2.ZERO
	arena.rivet.facing = Vector2.LEFT
	return arena


func _read(arena: CombatArena) -> RivetRead:
	var r: RivetRead = RivetRead.new()
	arena.rivet.set_meta(RivetRead.META, r)
	return r


func _foe(arena: CombatArena, id: StringName, at: Vector2) -> Fighter:
	var g: Fighter = arena.squad_ai.spawn_member(arena, at, id)
	g.pos = at
	var mind: SquadMind = arena.squad_ai.mind_for(g)
	mind.agent.pos = at
	mind.agent.sees = true
	arena.squad_ai.pit.rivet_pos = arena.rivet.pos
	return g


func _step(arena: CombatArena, g: Fighter) -> bool:
	var mind: SquadMind = arena.squad_ai.mind_for(g)
	var sq: ArenaSquad = arena.squad_ai
	return sq.reacts.step(mind, g, arena, sq.pit, arena.guard_map)


func test_off_reads_no_row_and_never_reacts() -> void:
	var arena: CombatArena = _arena(false)
	var r: RivetRead = _read(arena)
	r.winding = true
	var g: Fighter = _foe(arena, &"riot_cop", Vector2(-2, 0))
	assert_false(_step(arena, g))
	assert_true(arena.squad_ai.reacts.fired.is_empty())


func test_whiff_in_range_grants_token_and_cooldown() -> void:
	var arena: CombatArena = _arena(true)
	var reacts: FoeReacts = arena.squad_ai.reacts
	reacts.rows[&"riot_cop"].punish_chance = 1.0
	var r: RivetRead = _read(arena)
	var g: Fighter = _foe(arena, &"riot_cop", Vector2(-2, 0))
	var mind: SquadMind = arena.squad_ai.mind_for(g)
	mind.agent.cooldown = 50
	mind.agent.token = false
	arena.tick = 10
	r.events.append(RivetRead.WHIFF)
	assert_false(_step(arena, g))
	assert_true(mind.agent.token)
	assert_eq(mind.agent.cooldown, 0)
	assert_eq(reacts.count_of(&"punish"), 1)


func test_whiff_out_of_range_or_on_cooldown_does_nothing() -> void:
	var arena: CombatArena = _arena(true)
	var reacts: FoeReacts = arena.squad_ai.reacts
	reacts.rows[&"riot_cop"].punish_chance = 1.0
	var r: RivetRead = _read(arena)
	var far: Fighter = _foe(arena, &"riot_cop", Vector2(-12, 0))
	arena.tick = 10
	r.events.append(RivetRead.WHIFF)
	assert_false(_step(arena, far))
	assert_eq(reacts.count_of(&"punish"), 0)
	var near: Fighter = _foe(arena, &"riot_cop", Vector2(-2, 0))
	assert_false(_step(arena, near))
	assert_eq(reacts.count_of(&"punish"), 1)
	arena.tick = 12  # the same foe's cooldown has not run out
	assert_false(_step(arena, near))
	assert_eq(reacts.count_of(&"punish"), 1)


func test_windup_makes_a_foe_in_front_sidestep() -> void:
	var arena: CombatArena = _arena(true)
	arena.squad_ai.reacts.rows[&"riot_cop"].evade_chance = 1.0
	var r: RivetRead = _read(arena)
	var g: Fighter = _foe(arena, &"riot_cop", Vector2(-2, 0))
	r.winding = true
	arena.tick = 5
	assert_true(_step(arena, g))
	assert_gt(absf(g.pos.y), 0.01)
	assert_eq(arena.squad_ai.reacts.count_of(&"evade"), 1)


func test_windup_away_from_the_foe_is_ignored() -> void:
	var arena: CombatArena = _arena(true)
	arena.squad_ai.reacts.rows[&"riot_cop"].evade_chance = 1.0
	var r: RivetRead = _read(arena)
	arena.rivet.facing = Vector2.RIGHT
	var g: Fighter = _foe(arena, &"riot_cop", Vector2(-2, 0))
	r.winding = true
	assert_false(_step(arena, g))


func test_shield_carrier_braces_toward_rivet() -> void:
	var arena: CombatArena = _arena(true)
	arena.squad_ai.reacts.rows[&"shield_robot"].evade_chance = 1.0
	var r: RivetRead = _read(arena)
	var g: Fighter = _foe(arena, &"shield_robot", Vector2(-2, 1))
	var mind: SquadMind = arena.squad_ai.mind_for(g)
	mind.agent.facing = Vector2.UP
	r.winding = true
	assert_true(_step(arena, g))
	assert_gt(mind.agent.facing.dot(Vector2(2, -1).normalized()), 0.99)
	assert_eq(g.pos, Vector2(-2, 1))


func test_reload_pushes_foes_in_range_only() -> void:
	var arena: CombatArena = _arena(true)
	var r: RivetRead = _read(arena)
	r.reloading = true
	var near: Fighter = _foe(arena, &"swat", Vector2(-8, 0))
	var far: Fighter = _foe(arena, &"swat", Vector2(-25, 0))
	assert_false(_step(arena, near))
	assert_false(_step(arena, far))
	assert_gt(arena.squad_ai.mind_for(near).press, 0.0)
	assert_eq(arena.squad_ai.mind_for(far).press, 0.0)
	r.reloading = false
	assert_false(_step(arena, near))
	assert_eq(arena.squad_ai.mind_for(near).press, 0.0)


func test_a_stunned_foe_does_not_react() -> void:
	var arena: CombatArena = _arena(true)
	arena.squad_ai.reacts.rows[&"riot_cop"].evade_chance = 1.0
	var r: RivetRead = _read(arena)
	r.winding = true
	var g: Fighter = _foe(arena, &"riot_cop", Vector2(-2, 0))
	arena.squad_ai.mind_for(g).stun_until = 100
	arena.step(1)
	assert_eq(arena.squad_ai.reacts.count_of(&"evade"), 0)


func test_rivet_read_watch_feeds_the_arena_meta() -> void:
	var arena: CombatArena = _arena(true)
	assert_null(RivetRead.of(arena))
	var motion: PlayerMotion = PlayerMotion.shipped()
	var melee: PlayerMelee = PlayerMelee.new()
	var a: RivetRead = RivetRead.watch(arena, motion, melee)
	assert_same(RivetRead.of(arena), a)
	assert_false(a.winding)
	melee.combo.press()
	var b: RivetRead = RivetRead.watch(arena, motion, melee)
	assert_same(a, b)
	assert_true(b.swinging)
	assert_true(b.winding)
