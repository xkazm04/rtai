extends GutTest
## n39 gfx round 2: under the look the budgeted muzzle light is Rivet's when he is shooting.

var _lights: LightLayer


func before_each() -> void:
	_lights = LightLayer.new()
	add_child_autofree(_lights)


func after_each() -> void:
	LookN39.forced = -1


func _arena() -> CombatArena:
	var bus: EventBus = autofree(EventBus.new())
	var reg: RngRegistry = RngRegistry.new(5)
	return CombatArena.new(CombatTuning.shipped(), bus, reg.stream(&"combat"))


func _cl(arena: CombatArena) -> ArenaCombatLights:
	var cl: ArenaCombatLights = ArenaCombatLights.make(arena, _lights)
	cl.on = true
	cl.radius_px = 20.0 * SimConst.PX_PER_M
	cl.focus_px = arena.rivet.pos * SimConst.PX_PER_M
	return cl


func _shot(arena: CombatArena, mine: bool) -> void:
	var s: Shot = Shot.new()
	s.pos = arena.rivet.pos
	s.vel = Vector2.RIGHT * 30.0
	s.from_rivet = mine
	arena.shots.append(s)


func test_an_enemy_round_yields_for_a_second_and_a_half_after_rivets() -> void:
	LookN39.forced = 1
	assert_true(RivetMuzzlePool.yields(100, 100))
	assert_true(RivetMuzzlePool.yields(100 + RivetMuzzlePool.YIELD_TICKS - 1, 100))
	assert_false(RivetMuzzlePool.yields(100 + RivetMuzzlePool.YIELD_TICKS, 100))
	assert_false(RivetMuzzlePool.yields(50, -1), "he has not fired at all")
	LookN39.forced = 0
	assert_false(RivetMuzzlePool.yields(100, 100), "flag off: first come, first lit, as before")


func test_rivets_pool_is_its_own_wider_longer_kind_only_under_the_look() -> void:
	LookN39.forced = 0
	var plain: ArenaCombatLights = _cl(_arena())
	assert_false(plain.lights.kinds.has(RivetMuzzlePool.KIND))
	assert_eq(RivetMuzzlePool.kind_of(plain.lights.kinds), RivetMuzzlePool.BASE)
	LookN39.forced = 1
	var cl: ArenaCombatLights = _cl(_arena())
	var base: Dictionary = cl.lights.kinds[RivetMuzzlePool.BASE]
	var mine: Dictionary = cl.lights.kinds[RivetMuzzlePool.KIND]
	var base_r: float = base["radius_m"]
	var mine_r: float = mine["radius_m"]
	assert_gt(mine_r, base_r)
	assert_eq(RivetMuzzlePool.kind_of(cl.lights.kinds), RivetMuzzlePool.KIND)


func test_the_cops_volley_does_not_take_the_light_from_a_shooting_rivet() -> void:
	LookN39.forced = 1
	var arena: CombatArena = _arena()
	var cl: ArenaCombatLights = _cl(arena)
	_shot(arena, true)
	cl.step(10)
	assert_eq(_lights._pool.kind[0], RivetMuzzlePool.KIND, "his round lit his own pool")
	var back: Vector2 = (
		(arena.rivet.pos - Vector2.RIGHT * 30.0 * SimClock.TICK_DT) * SimConst.PX_PER_M
	)
	assert_almost_eq(_lights._pool.xf[0].origin, back, Vector2(0.01, 0.01), "under the muzzle")
	arena.shots.clear()
	cl.budget.step_ticks(70)  # the budget is free again
	_shot(arena, false)
	cl.step(80)
	assert_eq(cl.budget.can_spend(FlashBudget.LIGHT_COST + FlashBudget.BEAT_COST), true, "unspent")
	arena.shots.clear()
	_shot(arena, true)
	cl.step(81)
	assert_false(
		cl.budget.can_spend(FlashBudget.LIGHT_COST + FlashBudget.BEAT_COST), "his next lit"
	)
	arena.shots.clear()
	cl.budget.step_ticks(200)
	_shot(arena, false)
	cl.step(81 + RivetMuzzlePool.YIELD_TICKS)
	assert_false(cl.budget.can_spend(3), "once he stops shooting the enemies light again")
