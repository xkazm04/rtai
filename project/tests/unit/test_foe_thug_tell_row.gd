extends GutTest


func test_swing_wind_up_draws_a_tell_row() -> void:
	assert_eq(FoeThugCardView.tell_row(48, 48, 999), 0)
	assert_eq(FoeThugCardView.tell_row(10, 48, 999), 1)
	assert_true(FoeThugCardView.tell_row(1, 48, 999) >= 0)


func test_no_swing_and_no_recent_strike_draws_none() -> void:
	assert_eq(FoeThugCardView.tell_row(0, 48, 999), -1)


func test_strike_tick_draws_the_strike_row() -> void:
	assert_eq(FoeThugCardView.tell_row(0, 48, 0), 2)


func _thug() -> Array:
	var arena: CombatArena = CombatArena.new(
		CombatTuning.shipped(), Events, RngRegistry.new(33).stream(&"combat")
	)
	arena.guard_map = GuardRouteMap.new(Rect2(-20, -20, 40, 40), [], null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	var h: Fighter = arena.squad_ai.spawn_member(arena, Vector2.ONE, &"robot_thug")
	return [arena, h, arena.squad_ai.mind_for(h).agent.arch.telegraph_ticks]


func test_attack_row_follows_a_melee_swing_without_shot_tick() -> void:
	var made: Array = _thug()
	var arena: CombatArena = made[0]
	var h: Fighter = made[1]
	var wind: int = made[2]
	h.swing_tick = 100
	h.swing_left = 0
	arena.tick = 100 + wind
	assert_eq(FoeThugCardView.attack_row(h, arena), 2, "strike on the tick the swing ends")
	arena.tick = 100 + wind + CastCardPose.RECOVERY_TICKS
	assert_eq(FoeThugCardView.attack_row(h, arena), 3, "recovery after")
	arena.tick = 100 + wind + CastCardPose.RECOVERY_TICKS + 1
	assert_eq(FoeThugCardView.attack_row(h, arena), -1, "then the walk cells")
	h.swing_left = wind
	arena.tick = 100
	assert_eq(FoeThugCardView.attack_row(h, arena), 0, "wind-up draws back")
