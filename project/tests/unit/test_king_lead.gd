extends GutTest
## n37 intelligence: against a circling Rivet the King aims where Rivet will be when the blow lands
## (KingLead, king.json aim.orbit_lead_k).

const DT: float = SimClock.TICK_DT


func _fight() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(9).stream(spec.rng), Vector2(10, 4))
	(f.moves as KingMoves).arm(f, KingDuel.shipped())
	f.brain = BossBrain.new(f, RngRegistry.new(9).stream(&"king_lead_test"))
	f.start(1)  # on foot (the court is the step-down under the duel)
	return f


## Rivet 5 m to the King's right, running round him at 6 m/s.
func _circling(f: BossFight) -> Vector2:
	f.brain.seen.rel = Vector2(5.0, 0.0)
	f.brain.seen.vel = Vector2(0.0, 6.0)
	return f.body.pos + f.brain.seen.rel


func test_the_shipped_factor() -> void:
	assert_eq(BossAttack.opt(KingDuel.shipped().aim, "orbit_lead_k", 0.0), 1.0)
	assert_eq(KingLead.new().orbit_k, 0.0, "no numbers: no lead")


func test_the_way_round_is_led_over_the_whole_tell_the_way_in_over_the_rows_lead() -> void:
	var at: Vector2 = KingLead.aim_at(Vector2(5, 0), Vector2(5, 0), Vector2(-3, 6), 54, 12, 1.0)
	assert_almost_eq(at.x, 5.0 - 3.0 * 12.0 * DT, 0.0001, "in: the row's own 0.2 s")
	assert_almost_eq(at.y, 6.0 * 54.0 * DT, 0.0001, "round: the whole 0.9 s tell")
	var half: Vector2 = KingLead.aim_at(Vector2(5, 0), Vector2(5, 0), Vector2(0, 6), 54, 12, 0.5)
	assert_almost_eq(half.y, 6.0 * 54.0 * DT * 0.5, 0.0001)


func test_a_tell_against_a_circler_is_aimed_ahead_of_him() -> void:
	var f: BossFight = _fight()
	var rivet: Vector2 = _circling(f)
	f.brain.habits._level[BossHabits.ORBIT] = 1.0
	var a: BossAttack = f.spec.attacks[&"press_jab"]
	f.begin(a, rivet)
	var want: Vector2 = KingLead.aim_at(
		rivet, f.brain.seen.rel, f.brain.seen.vel, a.windup, a.lead, 1.0
	)
	assert_almost_eq(f.aim.angle(), (want - f.body.pos).angle(), 0.0001)
	assert_gt(f.aim.y, 0.3, "ahead of him round the circle")
	assert_eq((f.moves as KingMoves).wits.lead.led, 1)


func test_a_rivet_who_does_not_circle_is_aimed_at_as_the_row_says() -> void:
	var f: BossFight = _fight()
	var rivet: Vector2 = _circling(f)
	f.brain.habits._level[BossHabits.ORBIT] = 0.1
	f.begin(f.spec.attacks[&"press_jab"], rivet)
	assert_almost_eq(f.aim.angle(), 0.0, 0.0001, "straight at him")
	assert_eq((f.moves as KingMoves).wits.lead.led, 0)
