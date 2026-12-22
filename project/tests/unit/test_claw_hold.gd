extends GutTest
## n43 claw: the finisher that takes hold (ClawHold, FinaleHold) and the blow each swing draws.


func _rig() -> CutRig:
	var rig: CutRig = autofree(CutRig.new())
	rig.head_card = Sprite2D.new()
	rig.head_card.centered = false
	rig.add_child(rig.head_card)
	return rig


func _hold(rig: CutRig, facing: Vector2 = Vector2.RIGHT) -> ClawHold:
	var bus: EventBus = autofree(EventBus.new())
	var rng: RandomNumberGenerator = RngRegistry.new(3).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), bus, rng)
	arena.rivet.facing = facing
	return ClawHold.begin(rig, arena, PlayerMelee.new(), Vector2.UP)


func test_the_hold_seizes_hoists_lifts_and_throws_on_the_arenas_clock() -> void:
	var rig: CutRig = _rig()
	var hold: ClawHold = _hold(rig)
	var seen: Array[int] = []
	for age: int in ClawHold.THROW_AT + 1:
		hold.arena.tick = hold.at_tick + age
		assert_true(hold.shown(rig), "age %d" % age)
		if seen.is_empty() or seen[-1] != hold.row():
			seen.append(hold.row())
	assert_eq(seen, [0, 1, 2, 3] as Array[int])
	hold.arena.tick += ClawHold.HURL_TICKS
	assert_false(hold.shown(rig), "the throw's pose ends")


func test_a_new_swing_lets_go_at_once() -> void:
	var rig: CutRig = _rig()
	var hold: ClawHold = _hold(rig)
	hold.arena.tick += 5
	hold.melee.starts += 1
	assert_false(hold.shown(rig))
	assert_eq(hold.released, 5)
	hold.melee.starts -= 1
	rig.clips.strike_t = 0.1
	assert_false(hold.shown(rig), "a dropped hold stays dropped, the blow's clip still running")


## The body hangs from the drawn claw in all eight facings, tick by tick, until it is thrown.
func test_the_held_body_stays_on_the_drawn_claw() -> void:
	var rig: CutRig = _rig()
	add_child(rig)
	rig.head_card.texture = load(RivetStrips.DIR + "p70/" + RivetClawSheet.GRAB)
	rig.head_card.set_meta(RivetFrames.ON, RivetStrips.DIR + "p70/" + RivetClawSheet.GRAB)
	for oct: int in 8:
		var held: FinaleHold = FinaleHold.new()
		held.rig = rig
		held.hold = _hold(rig, Vector2.from_angle(oct * PI / 4.0))
		held._side = 1.0
		held._ground = Vector2(30.0, 0.0)
		for age: int in range(3, ClawHold.OVER_AT - 2):
			held.hold.arena.tick = held.hold.at_tick + age
			assert_true(RivetClawSheet.placed(rig, rig.head_card, 0.72))
			var m: FinaleMotion = FinaleMotion.new()
			held._carry(m, age)
			var neck: Vector2 = held._ground + m.shift + held._neck.rotated(m.turn)
			var claw: Vector2 = RivetClawSheet.grip(rig.head_card)
			assert_almost_eq(neck.distance_to(claw), 0.0, 0.5, "octant %d age %d" % [oct, age])


func test_he_hangs_from_where_his_drawing_stood_and_no_body_is_no_hold() -> void:
	var held: FinaleHold = FinaleHold.new()
	held.rig = _rig()
	held.hold = _hold(held.rig)
	var body: FinaleBody = autofree(FinaleBody.new())
	body.ground = Vector2(12.0, -60.0)
	held.bind(body)
	assert_eq(held._ground, body.ground)
	held.bind(null)
	assert_null(ClawHold.of(held.rig), "nothing to hold: he does not mime it")


## The throw's first ticks: the body rides the claw from overhead down to where it opens.
func test_the_whip_carries_the_body_to_the_opening_claw() -> void:
	var rig: CutRig = _rig()
	add_child(rig)
	rig.head_card.texture = load(RivetStrips.DIR + "p70/" + RivetClawSheet.GRAB)
	rig.head_card.set_meta(RivetFrames.ON, RivetStrips.DIR + "p70/" + RivetClawSheet.GRAB)
	var held: FinaleHold = FinaleHold.new()
	held.rig = rig
	held.hold = _hold(rig)
	held._side = 1.0
	held.hold.released = ClawHold.THROW_AT
	held._from_turn = -1.4
	held._over = Vector2(0.0, -70.0)
	assert_true(RivetClawSheet.placed(rig, rig.head_card, 0.72))
	var m: FinaleMotion = FinaleMotion.new()
	for t: int in FinaleHold.WHIP:
		held._fly(m, t)
	var middle: Vector2 = m.shift + held._middle.rotated(m.turn)
	assert_almost_eq(middle.distance_to(RivetClawSheet.grip(rig.head_card)), 0.0, 0.5)
	var at: Vector2 = m.shift
	held._fly(m, FinaleHold.WHIP)
	assert_lt(m.shift.distance_to(at), 12.0, "it leaves the claw from the claw")


func test_the_thrown_body_comes_down_where_it_was_thrown() -> void:
	var held: FinaleHold = FinaleHold.new()
	held.rig = _rig()
	held.hold = _hold(held.rig)
	var heard: Array[StringName] = []
	held.hold.arena.set_meta(
		ImpactSound.KEY, func(id: StringName, _at: Vector2, _tick: int) -> void: heard.append(id)
	)
	held.hold.released = 16
	held.end = Vector2(60.0, 10.0)
	var m: FinaleMotion = FinaleMotion.new()
	held._fly(m, FinaleHold.FLIGHT + FinaleHold.SETTLE)
	assert_almost_eq(m.shift, held.end, Vector2(0.1, 0.1))
	assert_eq(m.fold, 1.0)
	assert_eq(held.landed, 16 + FinaleHold.FLIGHT)
	held._fly(m, FinaleHold.FLIGHT + FinaleHold.SETTLE)
	assert_eq(heard, [&"body_fall"] as Array[StringName], "one thud")


func test_each_hit_of_the_chain_has_its_own_drawing() -> void:
	RivetBlow._on = 1
	var rig: CutRig = _rig()
	var rows: Array[int] = []
	for arm: int in 3:
		rig.clips.strike(rig, 0.1, 0.05, 0.13, arm)
		rig.clips.strike_t = 0.0
		RivetBlow.watch(rig)
		rows.append(RivetBlow.row(rig))
		for t: float in [0.101, 0.2]:
			rig.clips.strike_t = t
			RivetBlow.watch(rig)
			rows.append(RivetBlow.row(rig))
	RivetBlow._on = -1
	assert_eq(rows, [-1, -1, -1, 0, 4, 1, 2, 3, 3] as Array[int], "wind, contact, end of each hit")


## The sim's rake (5 + 3 ticks) lands on tick 5; hit-stop freezes the picture one tick later.
func test_the_backhand_still_touches_on_the_frame_the_hit_stop_holds() -> void:
	RivetBlow._on = 1
	var rig: CutRig = _rig()
	var dt: float = SimClock.TICK_DT
	rig.clips.strike(rig, 5.0 * dt, 3.0 * dt, 18.0 * dt, 1)
	rig.clips.strike_t = 0.0
	RivetBlow.watch(rig)
	rig.clips.strike_t = 5.0 * dt + 3.0 * dt
	assert_eq(RivetBlow.row(rig), RivetBlow.Row.HIT)
	rig.clips.strike_t += dt
	assert_eq(RivetBlow.row(rig), RivetBlow.Row.WIDE)
	RivetBlow._on = -1


func test_a_chain_always_opens_on_the_jab() -> void:
	RivetBlow._on = 1
	var was: bool = MeleeHit.duel
	MeleeHit.duel = true
	var rig: CutRig = _rig()
	for i: int in 3:
		rig.clips.strike(rig, 0.05, 0.05, 0.1, 0)
		rig.clips.strike_t = 0.0
		RivetBlow.watch(rig)
		assert_eq(RivetBlow.of(rig), RivetBlow.Kind.JAB, "bout %d" % i)
		rig.clips.strike_t = 0.15
		RivetBlow.watch(rig)
	MeleeHit.duel = was
	RivetBlow._on = -1


func test_the_streets_rake_alternates_and_its_swoosh_with_it() -> void:
	RivetBlow._on = 1
	var rig: CutRig = _rig()
	var swoosh: Array[float] = []
	for i: int in 3:
		rig.clips.strike(rig, 0.083, 0.05, 0.3, 0)
		rig.clips.strike_t = 0.0
		RivetBlow.watch(rig)
		swoosh.append(RivetBlow.swoosh(rig))
		rig.clips.strike_t = 0.2
		RivetBlow.watch(rig)
	RivetBlow._on = -1
	assert_eq(swoosh, [1.0, -1.0, 1.0] as Array[float])
