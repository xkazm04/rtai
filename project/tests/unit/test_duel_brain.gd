extends GutTest
## Fixed contact fixtures. Test the decisions and contacts without replaying a pilot route.


func _duel(id: StringName, p: Vector2, left: int = 1) -> DuelState3D:
	var d := DuelState3D.new(&"servo" if id in [&"sweep", &"sort"] else &"kiln")
	d.tick = d.INTRO
	d.boss = Vector2.ZERO
	d.origin = d.boss
	d.player = p
	d.move = d.score.moves[id]
	d.left = left
	d.duration = d.move.tell
	d.target = Vector2.DOWN * 7.
	d.pattern.aim(d.boss, d.facing, d.target, d.score.radius)
	return d


## All samples end at the same point. Only the visible history changes.
func _approach(prior: StringName, dir: Vector2, end: Vector2, attack: bool = false) -> DuelState3D:
	var d: DuelState3D = _duel(prior, end)
	var samples: int = d.brain.SAMPLE * 4
	for i: int in samples:
		d.player = end - dir * (samples - i - 1) * SimClock.TICK_DT * d.score.speed
		d.swing = 1 if attack and i % d.brain.SAMPLE == 0 else 0
		d.brain.observe(d)
	return d


func test_same_distance_distinguishes_chasing_from_visible_pressure() -> void:
	var chase: DuelState3D = _approach(&"vent", Vector2.UP, Vector2.DOWN * 3.)
	var flurry: DuelState3D = _approach(&"vent", Vector2.UP, Vector2.DOWN * 3., true)
	assert_eq(chase.distance(), flurry.distance())
	assert_eq(chase.brain.pace, flurry.brain.pace)
	assert_ne(chase.brain.choose(chase).answer, &"flurry")
	assert_eq(flurry.brain.choose(flurry).id, &"clamp")
	assert_eq(flurry.brain.reason, &"flurry")


func test_escape_and_opposite_orbits_change_the_response_and_hand() -> void:
	var end := Vector2.DOWN * 7.
	var flee: DuelState3D = _approach(&"pulse", Vector2.DOWN, end)
	assert_eq(flee.brain.choose(flee).answer, &"escape")
	assert_eq(flee.brain.reason, &"escape")
	for dir: Vector2 in [Vector2.LEFT, Vector2.RIGHT]:
		var circle: DuelState3D = _approach(&"pulse", dir, end)
		assert_eq(circle.brain.choose(circle).id, &"vent")
		assert_eq(circle.brain.reason, &"orbit")
		assert_eq(circle.brain.hand(), dir.x)
		assert_gt((circle.brain.recover(circle) - circle.boss).dot(dir), 0.)


func test_lead_saturates_and_stays_inside_the_arena() -> void:
	var d: DuelState3D = _duel(&"vent", Vector2.DOWN * 4.)
	d.brain.pace = Vector2.RIGHT * 100.
	var capped: Vector2 = d.brain.aim(d)
	assert_gt(capped.x, d.player.x)
	assert_lt(capped.distance_to(d.player), d.distance())
	d.brain.pace *= 10.
	assert_almost_eq(d.brain.aim(d), capped, Vector2.ONE * .0001)
	d.player = Vector2.RIGHT * (d.score.radius - .1)
	assert_almost_eq(d.brain.aim(d).length(), d.score.radius, .0001)


func test_lock_freezes_all_markers_even_after_reversal() -> void:
	for id: StringName in [&"sort", &"vent", &"clamp", &"sweep"]:
		var d: DuelState3D = _duel(id, Vector2(2, 5), DuelThreat3D.lock_time(id) + 2)
		d.step(Vector2.RIGHT, 0)
		assert_ne(d.target, Vector2.DOWN * 7.)
		d.step(Vector2.RIGHT, 0)
		assert_has(d.cues, &"lock")
		var aim: Vector2 = d.target
		var forward: Vector2 = d.pattern.forward
		var marks: Array[Vector2] = d.pattern.marks.duplicate()
		for i: int in d.left:
			d.step(Vector2.LEFT, 0)
		assert_ne(d.player, aim)
		assert_eq(d.target, aim)
		assert_eq(d.pattern.forward, forward)
		assert_eq(d.pattern.marks, marks)


func test_break_interrupts_pending_contact_and_all_sort_followups() -> void:
	for id: StringName in [&"sort", &"vent", &"clamp", &"sweep"]:
		var d: DuelState3D = _duel(id, Vector2.DOWN * 3.)
		if id == &"sort":
			d.player = d.pattern.marks[0]
		assert_gt(d.eta(), 0)
		d.strain = d.score.break_limit - 1
		d.charge = 100
		d.step(Vector2.ZERO, d.OHM)
		assert_has(d.cues, &"break")
		assert_eq(d.eta(), -1)
		var impact: bool = &"impact" in d.cues
		for i: int in d.freeze + d.broken:
			d.step(Vector2.ZERO, 0)
			impact = impact or &"impact" in d.cues
		assert_false(impact)
		assert_eq(d.hp, d.score.player_hp)
		assert_has(d.cues, &"tell")


func _next_hit(d: DuelState3D) -> int:
	var hull: int = d.hull
	for i: int in d.move.recovery:
		d.step(Vector2.ZERO, d.STRIKE)
		if &"hit" in d.cues:
			return hull - d.hull
	fail_test("Expected a melee connection")
	return 0


func test_close_dodge_banks_only_one_enhanced_strike() -> void:
	var d: DuelState3D = _duel(&"sweep", Vector2.ZERO)
	d.player = d.pattern.sweep_at(0)
	d.step(-d.player.normalized(), d.DODGE)
	assert_has(d.cues, &"slip")
	assert_eq(d.hp, d.score.player_hp)
	assert_gt(d.riposte, 0)
	var first: int = _next_hit(d)
	assert_has(d.cues, &"punish")
	assert_eq(d.riposte, 0)
	assert_lt(_next_hit(d), first)
	assert_false(&"punish" in d.cues)


func test_dodging_outside_the_swing_earns_no_riposte() -> void:
	var d: DuelState3D = _duel(&"sweep", Vector2.UP * 5.)
	d.step(Vector2.RIGHT, d.DODGE)
	assert_eq(d.riposte, 0)
	assert_false(&"slip" in d.cues)


func test_dodging_along_the_jet_only_protects_while_invulnerable() -> void:
	var d: DuelState3D = _duel(&"vent", Vector2.DOWN * 3.)
	d.step(d.facing, d.DODGE)
	assert_has(d.cues, &"slip")
	var reward: int = d.charge
	for i: int in d.dodge - 1:
		d.step(Vector2.ZERO, 0)
	assert_eq(d.charge, reward)
	assert_eq(d.hp, d.score.player_hp)
	assert_eq(d.eta(), 1)
	d.step(Vector2.ZERO, 0)
	assert_has(d.cues, &"hurt")
	assert_eq(d.hp, d.score.player_hp - d.move.damage)


func test_flanking_earns_a_punish_only_during_vent() -> void:
	var side := Vector2.RIGHT * 2.45
	var live: DuelState3D = _duel(&"vent", side, 0)
	var cool: DuelState3D = _duel(&"vent", side, -DuelPattern3D.FIRE - 1)
	var rear: DuelState3D = _duel(&"vent", Vector2.UP * 2.45, 0)
	assert_eq(live.eta(), -1)
	var punished: int = _next_hit(live)
	assert_gt(punished, _next_hit(cool))
	assert_gt(punished, _next_hit(rear))
	assert_has(live.cues, &"punish")
	assert_false(&"punish" in cool.cues)
	assert_false(&"punish" in rear.cues)


func _check_forecast(d: DuelState3D, hit: bool) -> void:
	assert_false(DuelThreat3D.touches(d, -1))
	assert_false(DuelThreat3D.touches(d, DuelThreat3D.last(d.move.id) + 1))
	var eta: int = d.eta()
	var contact: int = -1
	for i: int in d.left + DuelThreat3D.last(d.move.id):
		d.step(Vector2.ZERO, 0)
		if d.hp < d.score.player_hp:
			contact = i + 1
			break
	assert_eq(contact > 0, hit, String(d.move.id))
	assert_eq(eta, contact, String(d.move.id))


func test_forecast_matches_contact_on_both_presses_sweep_and_jet() -> void:
	for id: StringName in [&"clamp", &"sweep", &"vent"]:
		for s: float in [-1., 1.]:
			var d: DuelState3D = _duel(id, Vector2(s * .67, 3.))
			if id == &"clamp":
				d.player = d.pattern.clamp_at(0 if s < 0. else 1, d.pattern.CLOSE >> 1)
			_check_forecast(d, true)
		_check_forecast(_duel(id, Vector2.UP * 5.), false)


func test_sort_predicts_each_independent_mark_in_line_and_column() -> void:
	for column: bool in [true, false]:
		for i: int in 3:
			var d: DuelState3D = _duel(&"sort", Vector2.ZERO)
			d.pattern.column = column
			d.pattern.aim(d.boss, d.facing, d.target, d.score.radius)
			d.player = d.pattern.marks[i]
			assert_eq(d.eta(), d.left + i * d.pattern.INTERVAL)
			_check_forecast(d, true)
			if i < 2:
				d.player = d.pattern.marks[i + 1]
				assert_eq(d.eta(), d.pattern.INTERVAL)
	_check_forecast(_duel(&"sort", Vector2.UP * 5.), false)
