extends GutTest
## n38 gap 2: Servo's close tells follow Rivet until the lock (ServoTrack, servo.json duel.track),
## then stay fixed (d8); a Rivet who leaves the row's band drops the tell; a lunging row walks him
## in while it tracks. Between blows a Rivet far off his facing meets a burst pivot (ServoPivot).

const RIVET_R: float = 0.6
## The pivot the tests run (the shipped block may differ; these numbers pin the formulas).
const PIVOT: Dictionary = {
	"pivot": {"cd_s": 2.0, "deg": 70.0, "dps": 720.0, "hop_m": 1.2, "s": 0.25, "stand_m": 3.2}
}


func _servo(seed_v: int = 4) -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"servo")
	var reg: RngRegistry = RngRegistry.new(seed_v)
	var f: BossFight = BossFight.new(spec, reg.stream(spec.rng), spec.arena.boss_at)
	f.moves.bind(f, reg)
	var m: ServoMoves = f.moves as ServoMoves
	m.duel = ServoDuel.shipped()
	m.duel.apply(f)
	f.brain = BossBrain.new(f, reg.stream(spec.rng))
	f.start(0)
	f.body.facing = Vector2.LEFT
	return f


func _answer(f: BossFight) -> ServoAnswer:
	return (f.moves as ServoMoves).duel.answer


## Begins `id` as the brain does (a led row is locked on its first tick).
func _begin(f: BossFight, id: StringName, at: Vector2) -> BossAttack:
	var a: BossAttack = f.spec.attacks[id]
	f.begin(a, at)
	f.locked = a.lead > 0
	return a


func test_the_track_block_loads() -> void:
	var t: ServoTrack = ServoDuel.shipped().answer.track
	for id: StringName in [&"rotor_swipe", &"rotor_backhand", &"rotor_lance", &"pad_slam"]:
		assert_true(t.lock.has(id), "%s tracks" % id)
	assert_eq(t.lock[&"rotor_swipe"], 18, "0.3 s before the blow")
	assert_false(t.lock.has(&"rotor_dash_lead"), "the led dash keeps its lane from the first tick")
	assert_eq(ServoTrack.from_row({}).lock.size(), 0, "no block: every row locks as before")


func test_a_swipe_follows_rivet_until_the_lock_then_holds() -> void:
	var f: BossFight = _servo()
	var p: Vector2 = f.body.pos
	var a: BossAttack = _begin(f, &"rotor_swipe", p + Vector2(-2.8, 0.0))
	var aside: Vector2 = p + Vector2(-2.8, 1.2)  # he side-steps in the tell's first tick
	var track: ServoTrack = _answer(f).track
	var tick: int = 1
	@warning_ignore("return_value_discarded")
	f.step(tick, aside, RIVET_R)
	while track.tracking(f):
		tick += 1
		@warning_ignore("return_value_discarded")
		f.step(tick, aside, RIVET_R)
	assert_eq(tick, a.windup - track.lock[a.id], "it locks lock_s before the blow, not at once")
	assert_true(ServoTrack.locked(f))
	assert_gt(f.aim.dot((aside - f.body.pos).normalized()), 0.999, "the aim followed him")
	assert_gt(f.body.facing.dot(f.aim), 0.999, "and so did his body")
	var aim: Vector2 = f.aim
	var away: Vector2 = p + Vector2(-2.8, -1.5)
	for i: int in a.windup - tick - 1:
		@warning_ignore("return_value_discarded")
		f.step(tick + 1 + i, away, RIVET_R)
	assert_eq(f.state, BossFight.State.WINDUP)
	assert_almost_eq(f.aim, aim, Vector2(0.0001, 0.0001), "after the lock nothing moves it (d8)")
	assert_eq(_answer(f).track.tracked, 1)


func test_a_rivet_who_leaves_its_band_before_the_lock_drops_the_tell() -> void:
	var f: BossFight = _servo()
	var p: Vector2 = f.body.pos
	var a: BossAttack = _begin(f, &"rotor_swipe", p + Vector2(-3.0, 0.0))
	@warning_ignore("return_value_discarded")
	f.step(1, p + Vector2(-3.0, 0.0), RIVET_R)
	assert_eq(f.state, BossFight.State.WINDUP)
	assert_true(_answer(f).track.tracking(f), "tracking")
	@warning_ignore("return_value_discarded")
	f.step(2, p + Vector2(-(a.max_m + 0.5), 0.0), RIVET_R)
	assert_eq(f.state, BossFight.State.IDLE, "he lets it go")
	assert_eq(f.dazed, 0, "no daze: he is free to go after Rivet")
	assert_eq(f.ready_at[a.id], 2 + a.windup, "the row is back a tell's length later")
	assert_eq(_answer(f).track.dropped, 1)


func test_after_the_lock_a_rivet_who_runs_does_not_drop_it() -> void:
	var f: BossFight = _servo()
	var p: Vector2 = f.body.pos
	var a: BossAttack = _begin(f, &"rotor_lance", p + Vector2(-3.0, 0.0))
	var lock: int = _answer(f).track.lock[a.id]
	for i: int in a.windup - lock:
		@warning_ignore("return_value_discarded")
		f.step(1 + i, p + Vector2(-3.0, 0.0), RIVET_R)
	assert_true(ServoTrack.locked(f))
	@warning_ignore("return_value_discarded")
	f.step(a.windup - lock + 1, p + Vector2(-(a.max_m + 3.0), 0.0), RIVET_R)
	assert_eq(f.state, BossFight.State.WINDUP, "a locked blow is thrown")


func test_a_swipe_walks_him_in_while_it_tracks() -> void:
	var f: BossFight = _servo()
	var p: Vector2 = f.body.pos
	var at: Vector2 = p + Vector2(-6.0, 0.0)
	var a: BossAttack = _begin(f, &"rotor_swipe", at)
	var stalk: float = _answer(f).track.stalk_mps
	var ticks: int = a.windup - _answer(f).track.lock[a.id] - 1
	for i: int in ticks:
		@warning_ignore("return_value_discarded")
		f.step(1 + i, at, RIVET_R)
	var walked: float = p.distance_to(f.body.pos)
	var most: float = stalk * float(ticks) * SimClock.TICK_DT
	assert_almost_eq(walked, most, 0.01, "a walk in at stalk_mps through the tracked part")
	assert_lt(stalk, ServoHover.FLY_MPS, "his legs carry it")


func test_the_led_dash_keeps_its_first_tick_lock() -> void:
	var f: BossFight = _servo()
	var p: Vector2 = f.body.pos
	@warning_ignore("return_value_discarded")
	_begin(f, &"rotor_dash_lead", p + Vector2(-9.0, 0.0))
	@warning_ignore("return_value_discarded")
	f.step(1, p + Vector2(-9.0, 3.0), RIVET_R)
	assert_true(f.locked)
	assert_almost_eq(f.aim, Vector2.LEFT, Vector2(0.0001, 0.0001))


func test_the_slam_locks_early_enough_to_walk_out_of() -> void:
	var a: BossAttack = BossSpec.shipped(&"servo").attacks[&"pad_slam"]
	var lock: int = ServoDuel.shipped().answer.track.lock[a.id]
	var walk: float = 6.75  # Rivet's walk (arena tuning rivet.walk_mps)
	var out_m: float = a.radius_m + RIVET_R
	assert_gte(float(lock) * SimClock.TICK_DT * walk, out_m, "from its centre at the lock, a walk")


## Degrees between his facing and Rivet after `ticks` with Rivet at his flank.
func _flank(pivot: bool, ticks: int) -> float:
	var f: BossFight = _servo()
	if pivot:
		_answer(f).pivot = ServoPivot.from_row(PIVOT)
	for id: StringName in f.spec.attacks:
		f.ready_at[id] = 100000  # no attack: only the movement
	var at: Vector2 = f.body.pos + Vector2(0.0, 3.2)
	for i: int in ticks:
		@warning_ignore("return_value_discarded")
		f.step(i, at, RIVET_R)
	return rad_to_deg(absf(f.body.facing.angle_to((at - f.body.pos).normalized())))


func test_a_rivet_at_his_flank_meets_a_burst_pivot() -> void:
	var turn: float = BossAttack.opt(BossSpec.shipped(&"servo").brain, "turn_dps", 0.0)
	assert_gt(_flank(false, 15), 90.0 - turn * 16.0 / 60.0 - 1.0, "his standing turn: 130 deg/s")
	assert_lt(_flank(true, 15), 1.0, "the pivot: square to Rivet in a quarter second")


func test_the_pivot_hops_him_to_his_standoff_and_waits_its_cooldown() -> void:
	var f: BossFight = _servo()
	var pv: ServoPivot = ServoPivot.from_row(PIVOT)
	_answer(f).pivot = pv
	for id: StringName in f.spec.attacks:
		f.ready_at[id] = 100000
	var p: Vector2 = f.body.pos
	var hug: Vector2 = p + Vector2(1.8, 0.0)  # at his back, inside his standoff
	for i: int in pv.ticks + 1:
		@warning_ignore("return_value_discarded")
		f.step(i, hug, RIVET_R)
	assert_eq(pv.count, 1)
	assert_almost_eq(f.body.pos.distance_to(hug), 3.0, 0.3, "1.2 m out, then a footwork step")
	var other: Vector2 = f.body.pos + f.body.facing.rotated(PI) * 3.0  # round to his back again
	for i: int in 60:
		@warning_ignore("return_value_discarded")
		f.step(pv.ticks + 1 + i, other, RIVET_R)
	assert_eq(pv.count, 1, "no second pivot inside cd_s")
	assert_eq(ServoPivot.from_row({}).on(), false, "no block: no pivot")
