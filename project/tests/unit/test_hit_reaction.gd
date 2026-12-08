extends GutTest
## --hit-reactions: a non-lethal hit interrupts a squad foe's telegraph by its stagger_s.


func before_each() -> void:
	HitReaction.mode = &"on"


func after_each() -> void:
	HitReaction.mode = &""


func _arena() -> CombatArena:
	var rng: RandomNumberGenerator = RngRegistry.new(12).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	arena.squad_ai.pit.roster.own_weapons = false
	arena.rivet.hp = 10000
	arena.rivet.max_hp = 10000
	arena.rivet.pos = Vector2.ZERO
	return arena


## Steps until the foe is in its wind-up (`swing_left` for a blow, `burst_left` for a gun).
func _telegraphing(arena: CombatArena, id: StringName, at: Vector2) -> Fighter:
	var g: Fighter = arena.squad_ai.spawn_member(arena, at, id)
	g.pos = at
	g.cooldown = 0
	for tick: int in 240:
		arena.step(tick)
		if g.swing_left > 0 or g.burst_left > 0:
			return g
	return g


func _claw(arena: CombatArena, g: Fighter, weapon: StringName = &"claw") -> void:
	arena.damage(g, 0.05, arena.rivet.id, weapon, &"melee")


func test_a_claw_hit_cancels_a_melee_windup() -> void:
	var arena: CombatArena = _arena()
	var g: Fighter = _telegraphing(arena, &"riot_cop", Vector2(-1.0, 0))
	assert_gt(g.swing_left, 0, "the riot cop is in its wind-up")
	_claw(arena, g)
	assert_true(g.alive())
	assert_eq(g.swing_left, 0)
	assert_gt(arena.squad_ai.mind_for(g).stun_until, arena.tick)


func test_a_claw_hit_cancels_a_robot_burst_tell() -> void:
	var arena: CombatArena = _arena()
	var g: Fighter = _telegraphing(arena, &"robot_gunner", Vector2(-6.0, 0))
	assert_gt(g.burst_left, 0, "the gunner robot started its burst")
	_claw(arena, g, &"pistol")  # a plain-type hit: TypeStagger's own path is not the one under test
	assert_true(g.alive())
	assert_eq(g.burst_left, 0)
	assert_gt(arena.squad_ai.mind_for(g).stun_until, arena.tick)


func test_off_the_hit_does_not_interrupt() -> void:
	HitReaction.mode = &"off"
	var arena: CombatArena = _arena()
	var g: Fighter = _telegraphing(arena, &"riot_cop", Vector2(-1.0, 0))
	_claw(arena, g)
	assert_gt(g.swing_left, 0)


func test_a_heavy_robot_with_zero_stagger_is_not_interrupted() -> void:
	var arena: CombatArena = _arena()
	var g: Fighter = _telegraphing(arena, &"robot_thug", Vector2(-1.0, 0))
	assert_gt(g.swing_left, 0)
	_claw(arena, g)
	assert_gt(g.swing_left, 0)
	assert_eq(arena.squad_ai.mind_for(g).stun_until, 0)


func test_rapid_hits_do_not_lock_the_foe() -> void:
	var arena: CombatArena = _arena()
	var g: Fighter = _telegraphing(arena, &"riot_cop", Vector2(-1.0, 0))
	_claw(arena, g)
	var first: int = arena.squad_ai.mind_for(g).stun_until
	arena.step(arena.tick + 1)
	_claw(arena, g)
	assert_eq(arena.squad_ai.mind_for(g).stun_until, first, "no second hold inside the grace")
