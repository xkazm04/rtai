extends GutTest
## ArenaSquad feeds pit.rivet_vel for arena and survival squads, not only the street squad.


func _arena() -> CombatArena:
	var rng: RandomNumberGenerator = RngRegistry.new(12).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	arena.rivet.hp = 10000
	arena.rivet.max_hp = 10000
	return arena


func test_moving_rivet_gives_nonzero_velocity() -> void:
	var arena: CombatArena = _arena()
	arena.rivet.pos = Vector2(5, 0)
	@warning_ignore("return_value_discarded")
	arena.squad_ai.spawn_member(arena, Vector2(-8, 0))
	for tick: int in range(1, 6):
		arena.rivet.pos += Vector2(0.1, 0)
		arena.step(tick)
	var vel: Vector2 = arena.squad_ai.pit.rivet_vel
	assert_almost_eq(vel.x, 0.1 * SimClock.TICK_RATE, 0.01)
	assert_almost_eq(vel.y, 0.0, 0.01)


func test_still_rivet_and_tick_gap_give_zero() -> void:
	var arena: CombatArena = _arena()
	arena.rivet.pos = Vector2(5, 0)
	@warning_ignore("return_value_discarded")
	arena.squad_ai.spawn_member(arena, Vector2(-8, 0))
	arena.step(1)
	arena.step(2)
	assert_eq(arena.squad_ai.pit.rivet_vel, Vector2.ZERO)
	arena.rivet.pos = Vector2(50, 0)
	arena.step(9)
	assert_eq(arena.squad_ai.pit.rivet_vel, Vector2.ZERO)
