extends GutTest


func test_camera_handoff_leaves_movement_live_without_early_hits() -> void:
	var d: DeliveryDuel = DeliveryDuel.new()
	for i: int in DeliveryDuel.INTRO - 1:
		d.step(Vector2.UP, DeliveryDuel.STRIKE)
	assert_lt(d.distance(), 3.0)
	assert_eq(d.hull, d.score.boss_hp)
	assert_eq(d.hp, d.score.player_hp)
	assert_eq(d.target, d.player)


func test_guard_redirects_one_parcel_after_its_return_flight() -> void:
	var d: DeliveryDuel = DeliveryDuel.new()
	_advance(d, DeliveryDuel.INTRO + d.move.tell - 2)
	d.step(Vector2.ZERO, DeliveryDuel.GUARD)
	assert_eq(d.returns, 1)
	assert_eq(d.hull, d.score.boss_hp)
	_advance(d, 48)
	assert_eq(d.hull, d.score.boss_hp - d.score.return_damage)
	assert_eq(d.hp, d.score.player_hp)
	assert_eq(d.returns, 1)


func test_early_counter_expires_and_mark_stays_put() -> void:
	var d: DeliveryDuel = DeliveryDuel.new()
	_advance(d, DeliveryDuel.INTRO + d.move.tell - 31)
	var lock: Vector2 = d.target
	d.step(Vector2.RIGHT, DeliveryDuel.GUARD)
	_advance(d, 29)
	assert_eq(d.target, lock)
	assert_eq(d.hp, d.score.player_hp - d.move.damage)
	assert_eq(d.returns, 0)


func test_idle_loses_and_ending_is_terminal() -> void:
	var d: DeliveryDuel = DeliveryDuel.new()
	_advance(d, 3600)
	assert_eq(d.hp, 0)
	var tick: int = d.tick
	d.step(Vector2.UP, DeliveryDuel.STRIKE)
	assert_eq(d.tick, tick)
	assert_eq(d.hurt, 0)
	assert_true(d.cues.is_empty())


func test_both_routes_use_only_shipped_moves() -> void:
	var d: DeliveryDuel = DeliveryDuel.new()
	for id: StringName in d.score.moves:
		assert_has(d.ROUTE, id)
		assert_has(d.EXPRESS, id)
	for id: StringName in d.ROUTE + d.EXPRESS:
		assert_has(d.score.moves, id)


func test_pilot_can_win_and_replay_through_both_phases() -> void:
	var d: DeliveryDuel = DeliveryDuel.new()
	var copy: DeliveryDuel = DeliveryDuel.new()
	var breaks: int = 0
	var divergence: int = -1
	var farthest: float = 0
	for frame: int in 10800:
		DeliveryPilot.step(d)
		DeliveryPilot.step(copy)
		farthest = maxf(farthest, maxf(d.player.length(), d.boss.length()))
		if d.hull != copy.hull or d.player != copy.player or d.cues != copy.cues or d.hp != copy.hp:
			divergence = frame
			break
		if &"break" in d.cues:
			breaks += 1
		if d.ended():
			break
	assert_eq(divergence, -1)
	assert_lte(farthest, d.score.radius + .001)
	assert_eq(d.hull, 0)
	assert_eq(d.phase, 2)
	assert_gt(d.returns, 0)
	assert_gt(breaks, 0)
	_advance(d, 24)
	assert_eq(d.recoil, 0)


func _advance(d: DeliveryDuel, frames: int) -> void:
	for i: int in frames:
		d.step(Vector2.ZERO, 0)


func test_first_parcel_rewards_a_counter_and_misses_are_safe() -> void:
	for guard: bool in [true, false]:
		var d: DeliveryDuel = DeliveryDuel.new()
		d.approach = DeliveryDuel.ARRIVAL
		_advance(d, d.ARRIVAL - 7)
		d.step(Vector2.ZERO, d.GUARD if guard else 0)
		_advance(d, 6)
		assert_eq(d.charge, 32 if guard else 0)
		assert_eq(d.hp, d.score.player_hp)
		assert_eq(d.caught, guard)
		assert_eq(d.tick, 0)
		d.step(Vector2.ZERO, 0)
		assert_eq(d.tick, 1)


func test_complete_demo_returns_first_parcel_and_uses_air_slam() -> void:
	var d: DeliveryDuel = DeliveryDuel.new()
	d.approach = d.ARRIVAL
	var slams: int = 0
	for i: int in 2700:
		DeliveryPilot.step(d)
		if &"slam" in d.cues:
			slams += 1
		if d.ended():
			break
	assert_true(d.caught)
	assert_eq(d.hull, 0)
	assert_gt(slams, 0)
