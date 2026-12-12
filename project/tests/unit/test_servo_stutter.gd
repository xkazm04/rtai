extends GutTest
## n37: a parried rotor stutters (--boss-brain; ServoStutter, servo.json duel.stutter): the pad that
## led the parried blow chokes for 3 s, every row it leads waits, the other pad's rows do not.

const RIVET_R: float = 0.6


func _servo() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"servo")
	var reg: RngRegistry = RngRegistry.new(4)
	var f: BossFight = BossFight.new(spec, reg.stream(spec.rng), spec.arena.boss_at)
	f.moves.bind(f, reg)
	var m: ServoMoves = f.moves as ServoMoves
	m.duel = ServoDuel.shipped()
	m.duel.apply(f)
	m.duel.answer.track = ServoTrack.new()  # n38: the tracked tells are test_servo_track's
	m.duel.stutter.reel_ticks = 0  # n38: the parry's reel is test_servo_openings'
	f.start(0)
	f.body.facing = Vector2.LEFT
	return f


## Runs `id` on a Rivet out of reach; parries it on its `cut_at`-th active tick (0 = never).
## Returns the tick after its first recovery tick.
func _blow(f: BossFight, id: StringName, cut_at: int) -> int:
	var a: BossAttack = f.spec.attacks[id]
	var far: Vector2 = f.body.pos + Vector2(-30.0, 0.0)
	f.begin(a, far)
	var tick: int = 1
	while f.state != BossFight.State.RECOVER or f.t < 1:
		@warning_ignore("return_value_discarded")
		f.step(tick, far, RIVET_R)
		if f.state == BossFight.State.ACTIVE and f.t == cut_at:
			f.cut_short()
		tick += 1
		assert_lt(tick, 400, "the blow ends")
		if tick >= 400:
			break
	@warning_ignore("return_value_discarded")
	f.step(tick, far, RIVET_R)
	return tick + 1


func _stutter(f: BossFight) -> ServoStutter:
	return (f.moves as ServoMoves).duel.stutter


func test_it_loads() -> void:
	var st: ServoStutter = ServoDuel.shipped().stutter
	assert_eq(st.ticks, 180)
	assert_eq(st.pads[&"rotor_swipe"], 1)
	assert_eq(st.pads[&"rotor_lance"], 1)
	assert_eq(st.pads[&"rotor_backhand"], -1)
	assert_eq(ServoStutter.from_row({}).ticks, 0, "no block: a parry is as before")


func test_a_parried_swipe_chokes_the_right_pad_and_its_rows_wait() -> void:
	var f: BossFight = _servo()
	var now: int = _blow(f, &"rotor_swipe", 1)
	var st: ServoStutter = _stutter(f)
	assert_eq(st.count, 1)
	assert_gt(st.choke(1.0, now), 0.9, "the right pad is choked")
	assert_eq(st.choke(-1.0, now), 0.0, "the left pad turns freely")
	assert_gte(f.ready_at[&"rotor_swipe"], now + 170)
	assert_gte(f.ready_at[&"rotor_lance"], now + 170, "the thrust is the right pad's too")
	var backhand: int = f.ready_at.get(&"rotor_backhand", 0)
	assert_lt(backhand, now, "the backhand is still his")
	assert_eq(st.choke(1.0, now + 200), 0.0, "and it clears")


func test_a_parried_backhand_chokes_the_left_pad() -> void:
	var f: BossFight = _servo()
	var now: int = _blow(f, &"rotor_backhand", 1)
	assert_gt(_stutter(f).choke(-1.0, now), 0.9)
	assert_eq(_stutter(f).choke(1.0, now), 0.0)
	assert_gte(f.ready_at[&"rotor_backhand"], now + 170)


func test_a_blow_that_runs_its_course_chokes_nothing() -> void:
	var f: BossFight = _servo()
	var now: int = _blow(f, &"rotor_swipe", 0)
	assert_eq(_stutter(f).count, 0)
	assert_eq(_stutter(f).choke(1.0, now), 0.0)


func test_a_cut_row_no_pad_leads_chokes_nothing() -> void:
	var f: BossFight = _servo()
	@warning_ignore("return_value_discarded")
	_blow(f, &"rotor_dash_lead", 1)
	assert_eq(_stutter(f).count, 0)


func test_without_the_duel_the_rig_reads_no_choke() -> void:
	var spec: BossSpec = BossSpec.shipped(&"servo")
	var reg: RngRegistry = RngRegistry.new(4)
	var f: BossFight = BossFight.new(spec, reg.stream(spec.rng), spec.arena.boss_at)
	f.moves.bind(f, reg)
	assert_eq(ServoStutter.of(f, 1.0), 0.0)
