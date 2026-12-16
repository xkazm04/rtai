extends GutTest


func test_jump_clears_wave_but_guard_does_not() -> void:
	for button: int in [DuelState3D.GUARD, DuelState3D.JUMP, DuelState3D.DODGE]:
		var d: DuelState3D = DuelState3D.new(&"kiln")
		d.move = d.score.moves[&"pulse"]
		d.tick = DuelState3D.INTRO
		d.left = 1
		d.player = d.boss + Vector2.DOWN * 3
		d.step(Vector2.ZERO, button)
		_advance(d, 14)
		assert_eq(d.hp < d.score.player_hp, button == DuelState3D.GUARD)


func test_rush_cue_matches_the_first_discrete_contact_or_miss() -> void:
	for offset: float in [0., 1.3, 2.1, 2.23, 2.26, 3.0]:
		var d: DuelState3D = DuelState3D.new(&"kiln")
		d.move = d.score.moves[&"rush"]
		d.tick = DuelState3D.INTRO
		d.origin = Vector2(0, -9.8)
		d.boss = d.origin
		d.target = Vector2(0, 9.8)
		d.player = Vector2(offset, 9.2)
		d.left = 18
		var eta: int = d.eta()
		var contact: int = -1
		for i: int in range(1, 38):
			d.step(Vector2.ZERO, 0)
			if d.hurt:
				contact = i
				break
		assert_eq(eta, contact)
		assert_eq(d.eta(), -1)


func test_neutral_dodge_clears_the_wave_throughout_the_late_prompt() -> void:
	for lead: int in range(1, 7):
		var d: DuelState3D = DuelState3D.new(&"kiln")
		d.tick = DuelState3D.INTRO
		d.move = d.score.moves[&"pulse"]
		d.player = d.boss + Vector2.DOWN * 2.08
		d.left = 20
		while d.eta() > lead:
			d.step(Vector2.ZERO, 0)
		d.step(Vector2.ZERO, d.DODGE)
		_advance(d, 30)
		assert_eq(d.hp, d.score.player_hp)


func test_airborne_close_discharge_spends_charge_on_tonnage() -> void:
	var d: DuelState3D = DuelState3D.new(&"servo")
	d.tick = DuelState3D.INTRO
	d.player = d.boss + Vector2.DOWN * 3
	d.charge = 100
	d.step(Vector2.ZERO, d.JUMP)
	_advance(d, 12)
	assert_gt(d.height(), 1.)
	d.step(Vector2.ZERO, d.OHM)
	assert_has(d.cues, &"slam")
	assert_eq(d.charge, 0)
	assert_eq(d.height(), 0.)
	assert_eq(d.hull, d.score.boss_hp - d.score.slam_damage)


func test_ground_discharge_fires_ohm_at_range() -> void:
	var d: DuelState3D = DuelState3D.new(&"servo")
	d.tick = DuelState3D.INTRO
	d.charge = 100
	d.step(Vector2.ZERO, d.OHM)
	assert_has(d.cues, &"burst")
	assert_eq(d.hull, d.score.boss_hp - d.score.burst_damage)
	assert_eq(d.charge, 0)


func test_early_slam_tap_is_saved_until_the_jump_can_discharge() -> void:
	var d: DuelState3D = DuelState3D.new(&"servo")
	d.tick = DuelState3D.INTRO
	d.player = d.boss + Vector2.DOWN * 5.
	d.charge = 100
	d.step(Vector2.ZERO, d.JUMP)
	assert_false(d.can_slam())
	d.step(Vector2.ZERO, d.OHM)
	assert_eq(d.charge, 100)
	# The launch locks for three ticks. A tap at +1 fires on +3.
	d.step(Vector2.ZERO, 0)
	assert_eq(d.charge, 100)
	assert_false(d.can_slam())
	d.step(Vector2.ZERO, 0)
	assert_has(d.cues, &"slam")
	assert_eq(d.charge, 0)


func test_shockwave_edge_timing_is_exact_at_grid_boundaries() -> void:
	for gap: float in [5., 12.75, 12.76, 15.]:
		var d: DuelState3D = DuelState3D.new(&"kiln")
		d.move = d.score.moves[&"pulse"]
		d.tick = DuelState3D.INTRO
		d.left = 18
		d.player = d.boss + Vector2.DOWN * gap
		var ticks: int = d.eta()
		_advance(d, ticks - 1)
		assert_eq(d.hp, d.score.player_hp)
		d.step(Vector2.ZERO, 0)
		assert_lt(d.hp, d.score.player_hp)


func _advance(d: DuelState3D, frames: int) -> void:
	for i: int in frames:
		d.step(Vector2.ZERO, 0)
