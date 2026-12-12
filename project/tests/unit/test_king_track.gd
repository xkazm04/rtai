extends GutTest
## n38 gap 2: a led tell of the King on foot tracks Rivet until its lock, is fixed from there (d8),
## and is dropped when Rivet leaves its reach before the lock (KingTrack, king.json `aim.track`).

const DT: float = SimClock.TICK_DT
const R: float = 0.45


func _fight(track: bool = true) -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(9).stream(spec.rng), Vector2(10, 4))
	var km: KingMoves = f.moves as KingMoves
	km.arm(f, KingDuel.shipped())
	if not track:
		km.track = KingTrack.new()  # no numbers (never mutate the shared KingDuel)
	f.brain = BossBrain.new(f, RngRegistry.new(9).stream(&"king_track_test"))
	f.start(1)  # on foot (the court is the step-down under the duel)
	return f


## Rivet at `rel` from the King, moving at `vel`; returns his position.
func _seen(f: BossFight, rel: Vector2, vel: Vector2 = Vector2.ZERO) -> Vector2:
	f.brain.seen.rel = rel
	f.brain.seen.dist = rel.length()
	f.brain.seen.vel = vel
	return f.body.pos + rel


func _step(f: BossFight, tick: int, rivet: Vector2) -> void:
	@warning_ignore("return_value_discarded")
	f.step(tick, rivet, R)


## As BossBrain.idle does: a led row is begun locked.
func _begin(f: BossFight, id: StringName, rivet: Vector2) -> BossAttack:
	var a: BossAttack = f.spec.attacks[id]
	f.begin(a, rivet)
	f.locked = a.lead > 0
	return a


func test_the_shipped_numbers() -> void:
	assert_eq(BossAttack.opt(KingDuel.shipped().track, "reach_k", 0.0), 1.2)
	assert_false(KingTrack.new().on, "no numbers: the tell locks on its first tick, as before")
	var tr: KingTrack = KingTrack.new(KingDuel.shipped().track)
	var spec: BossSpec = BossSpec.shipped(&"king")
	var slam: BossAttack = spec.attacks[&"duel_slam"]
	assert_eq(slam.lock, slam.windup, "bosses.json: every row's lock is its whole windup (d8)")
	assert_eq(tr.lock_at(slam), slam.windup - 27, "the slam sets 0.45 s out: the hop is the tell")
	var crush: BossAttack = spec.attacks[&"press_crush"]
	assert_eq(tr.lock_at(crush), crush.windup - 18, "the rest set 0.3 s before the blow")


func test_reach_is_the_ring_past_the_leap_or_the_rows_range() -> void:
	var spec: BossSpec = BossSpec.shipped(&"king")
	assert_almost_eq(KingTrack.reach_of(spec.attacks[&"duel_slam"]), 6.0 + 3.0, 0.001)
	assert_almost_eq(KingTrack.reach_of(spec.attacks[&"press_crush"]), 4.6, 0.001)


func test_the_aim_follows_rivet_until_the_lock_then_holds() -> void:
	var f: BossFight = _fight()
	var a: BossAttack = _begin(f, &"press_crush", _seen(f, Vector2(3, 0)))
	assert_almost_eq(f.aim.angle(), 0.0, 0.001)
	var rivet: Vector2 = _seen(f, Vector2(0, 3))  # he steps round to the King's side
	var tick: int = 100
	var km: KingMoves = f.moves as KingMoves
	while f.t < km.track.lock_at(a):
		tick += 1
		_step(f, tick, rivet)
	assert_true(f.locked, "locked at windup - lock")
	assert_almost_eq(f.aim.angle(), PI * 0.5, 0.02, "turned onto him (240 deg/s, 36 ticks)")
	var held: Vector2 = f.aim
	rivet = _seen(f, Vector2(-3, 0))
	while f.state == BossFight.State.WINDUP:
		tick += 1
		_step(f, tick, rivet)
	assert_eq(f.aim, held, "d8: fixed from the lock")
	assert_eq(km.track.tracked, 1)
	assert_eq(km.track.turned, 1)


func test_without_the_numbers_the_led_tell_never_moves() -> void:
	var f: BossFight = _fight(false)
	var a: BossAttack = _begin(f, &"press_crush", _seen(f, Vector2(3, 0)))
	assert_gt(a.lead, 0)
	var rivet: Vector2 = _seen(f, Vector2(0, 3))
	for i: int in 20:
		_step(f, 100 + i, rivet)
	assert_almost_eq(f.aim.angle(), 0.0, 0.001)


func test_a_rivet_out_of_reach_before_the_lock_makes_him_drop_the_blow() -> void:
	var f: BossFight = _fight()
	var a: BossAttack = _begin(f, &"press_crush", _seen(f, Vector2(3, 0)))
	assert_gt(a.lead, 0)
	_step(f, 101, f.body.pos + Vector2(3, 0))
	var rivet: Vector2 = _seen(f, Vector2(4.6 * 1.2 + 0.1, 0))
	_step(f, 102, rivet)
	assert_eq(f.state, BossFight.State.IDLE, "dropped: on his feet again")
	assert_eq((f.moves as KingMoves).track.dropped, 1)


func test_after_the_lock_leaving_does_not_drop_it() -> void:
	var f: BossFight = _fight()
	var a: BossAttack = _begin(f, &"press_crush", _seen(f, Vector2(3, 0)))
	var tick: int = 100
	var at: int = (f.moves as KingMoves).track.lock_at(a)
	while f.t < at:
		tick += 1
		_step(f, tick, f.body.pos + Vector2(3, 0))
	assert_eq(f.t, at)
	var rivet: Vector2 = _seen(f, Vector2(12, 0))
	_step(f, tick + 1, rivet)
	assert_eq(f.state, BossFight.State.WINDUP, "a locked blow is thrown: leaving it is the dodge")


func test_a_tracking_tell_looks_at_rivet_plus_the_rows_lead() -> void:
	var f: BossFight = _fight()
	var a: BossAttack = _begin(f, &"press_crush", _seen(f, Vector2(3, 0)))
	var rivet: Vector2 = _seen(f, Vector2(3, 0), Vector2(0, 4))
	var km: KingMoves = f.moves as KingMoves
	var want: Vector2 = rivet + Vector2(0, 4) * float(a.lead) * DT
	assert_almost_eq(km.track_target(f, rivet).distance_to(want), 0.0, 0.0001)


func test_round_a_circler_the_rest_of_the_tell_is_led() -> void:
	var f: BossFight = _fight()
	var a: BossAttack = _begin(f, &"press_crush", _seen(f, Vector2(5, 0)))
	f.brain.habits._level[BossHabits.ORBIT] = 1.0
	f.t = 10
	var rivet: Vector2 = _seen(f, Vector2(5, 0), Vector2(0, 6))
	var at: Vector2 = (f.moves as KingMoves).track_target(f, rivet)
	assert_almost_eq(at.y - rivet.y, 6.0 * float(a.windup - 10) * DT, 0.0001)


func test_the_stand_gauge_counts_still_idle_ticks_by_distance() -> void:
	var f: BossFight = _fight()
	var tr: KingTrack = (f.moves as KingMoves).track
	var near: Vector2 = _seen(f, Vector2(3, 0))
	tr.tick(f)
	tr.tick(f)
	var far: Vector2 = _seen(f, Vector2(12, 0))
	tr.tick(f)
	assert_gt(near.distance_to(far), 8.0)
	assert_eq(tr.stand_reach, 2, "the first tick has no speed yet: still")
	assert_eq(tr.stand_away, 1)


func test_on_the_throne_car_the_led_tells_track_too() -> void:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(9).stream(spec.rng), Vector2(10, 4))
	var km: KingMoves = f.moves as KingMoves
	km.arm(f, KingDuel.shipped())
	f.brain = BossBrain.new(f, RngRegistry.new(9).stream(&"king_track_car"))
	f.start(0)  # the hunt
	assert_true(km.track.car)
	var a: BossAttack = _begin(f, &"coin_volley", _seen(f, Vector2(12, 0)))
	var rivet: Vector2 = _seen(f, Vector2(0, 12))
	var tick: int = 100
	while f.t < km.track.lock_at(a):
		tick += 1
		_step(f, tick, rivet)
	assert_gt(f.aim.y, 0.5, "the cannon followed him round")
