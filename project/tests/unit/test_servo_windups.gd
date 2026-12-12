extends GutTest
## n38 c12 (gap 1, zones off): the swipe, the thrust and the led dash wind up differently on the
## body (ServoStrike, render only). The swipe coils (the body twists away from its pad, the pad
## swings wide), the thrust draws back (the pad pulled back at his side, the body leaning back),
## the dash tucks (both pads in, the body leaning into the lane).

const RIVET_R: float = 0.6


func _servo() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"servo")
	var reg: RngRegistry = RngRegistry.new(4)
	var f: BossFight = BossFight.new(spec, reg.stream(spec.rng), spec.arena.boss_at)
	f.moves.bind(f, reg)
	var m: ServoMoves = f.moves as ServoMoves
	m.duel = ServoDuel.shipped()
	m.duel.apply(f)
	f.brain = BossBrain.new(f, reg.stream(spec.rng))
	f.start(0)
	f.body.facing = Vector2.LEFT
	return f


## `id`'s tell run to its last tick on a Rivet `m` metres ahead.
func _told(id: StringName, m: float = 3.0) -> BossFight:
	var f: BossFight = _servo()
	var a: BossAttack = f.spec.attacks[id]
	var at: Vector2 = f.body.pos + Vector2(-m, 0.0)
	f.begin(a, at)
	f.locked = a.lead > 0
	for i: int in a.windup - 1:
		@warning_ignore("return_value_discarded")
		f.step(1 + i, at, RIVET_R)
	assert_eq(f.state, BossFight.State.WINDUP)
	return f


func test_the_swipe_coils_away_from_its_pad() -> void:
	var f: BossFight = _told(&"rotor_swipe")
	var fwd: Vector2 = f.body.facing
	var drawn: Vector2 = ServoStrike.turn(f, fwd)
	var twist: float = rad_to_deg(fwd.angle_to(drawn))
	assert_almost_eq(absf(twist), rad_to_deg(ServoStrike.TWIST_RAD), 8.0, "most of the coil")
	var pad: Vector2 = ServoStrike.reach(f, 1.0, fwd, fwd.orthogonal())
	assert_gt(pad.dot(fwd.orthogonal()), 1.2, "the right pad swings wide")
	var b: BossFight = _told(&"rotor_backhand")
	var mirror: float = rad_to_deg(b.body.facing.angle_to(ServoStrike.turn(b, b.body.facing)))
	assert_lt(twist * mirror, 0.0, "the backhand coils the other way")


func test_the_thrust_draws_back_and_leans_back() -> void:
	var f: BossFight = _told(&"rotor_lance")
	var fwd: Vector2 = f.body.facing
	var pad: Vector2 = ServoStrike.reach(f, 1.0, fwd, fwd.orthogonal())
	assert_lt(pad.dot(fwd), -1.0, "the pad pulled straight back")
	assert_gt(pad.dot(fwd.orthogonal()), 0.3, "at his side, not under his body")
	assert_almost_eq(ServoStrike.turn(f, fwd), fwd, Vector2(0.001, 0.001), "no coil")
	assert_lt(ServoStrike.lean(f, 1.0), ServoStrike.LEAN_M, "leans back more than any tell")


func test_the_led_dash_tucks_both_pads_and_leans_in() -> void:
	var f: BossFight = _told(&"rotor_dash_lead", 9.0)
	var fwd: Vector2 = f.body.facing
	var side: Vector2 = fwd.orthogonal()
	for s: float in [1.0, -1.0]:
		var pad: Vector2 = ServoStrike.reach(f, s, fwd, side)
		assert_lt(pad.dot(side * s), -0.7, "pad %d tucked in" % s)
	assert_gt(ServoStrike.lean(f, 1.0), 0.0, "leaning into the lane")
