extends GutTest
## n37: Servo's footwork close in (--boss-brain; ServoFootwork, servo.json duel.footwork): between
## blows he steps on planted feet in a rhythm instead of standing: out of a crowd, in from afar,
## across with Rivet's circling (the cut-off), always at a walk.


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


## A Rivet `rel` from him, circling at `orbit` deg/s.
func _read(rel: Vector2, orbit: float = 0.0) -> BossRead:
	var r: BossRead = BossRead.new()
	r.rel = rel
	r.dist = rel.length()
	r.orbit_dps = orbit
	return r


## Runs `ticks` ticks of footwork from tick `from`; returns every tick's move.
func _walk(f: BossFight, w: ServoFootwork, read: BossRead, from: int, ticks: int) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for i: int in ticks:
		f._tick = from + i
		out.append(w.step(f, read))
	return out


func _sum(moves: Array[Vector2]) -> Vector2:
	var s: Vector2 = Vector2.ZERO
	for m: Vector2 in moves:
		s += m
	return s


func test_it_loads_and_no_block_means_he_stands() -> void:
	var w: ServoFootwork = ServoDuel.shipped().footwork
	assert_true(w.on())
	assert_lt(w.mps, ServoHover.FLY_MPS, "a walk: the legs carry it")
	assert_lt(w.near_m, w.far_m)
	var off: ServoFootwork = ServoFootwork.from_row({})
	assert_false(off.on())
	var f: BossFight = _servo()
	assert_eq(off.step(f, _read(Vector2(-2.0, 0.0))), Vector2.ZERO)


func test_he_steps_out_of_a_crowd() -> void:
	var f: BossFight = _servo()
	var w: ServoFootwork = ServoDuel.shipped().footwork
	var rel: Vector2 = Vector2(-1.8, 0.0)
	var moved: Vector2 = _sum(_walk(f, w, _read(rel), 10, w.step_ticks))
	assert_gt(moved.x, 0.0, "away from a Rivet on his left")
	# a half-sine step: mean speed 2/pi of mps, so the distance is exact to a tick
	var want: float = w.mps * 2.0 / PI * w.step_ticks * SimClock.TICK_DT
	assert_almost_eq(moved.length(), want, want * 0.05)


func test_he_steps_in_when_rivet_drifts_off() -> void:
	var f: BossFight = _servo()
	var w: ServoFootwork = ServoDuel.shipped().footwork
	var moved: Vector2 = _sum(_walk(f, w, _read(Vector2(-(w.far_m + 0.4), 0.0)), 10, w.step_ticks))
	assert_lt(moved.x, 0.0, "toward him")


func test_he_plants_between_steps() -> void:
	var f: BossFight = _servo()
	var w: ServoFootwork = ServoDuel.shipped().footwork
	var moves: Array[Vector2] = _walk(
		f, w, _read(Vector2(-3.0, 0.0)), 10, w.step_ticks + w.plant_ticks
	)
	for i: int in w.plant_ticks:
		assert_eq(moves[w.step_ticks + i], Vector2.ZERO, "planted tick %d" % i)
	for i: int in w.step_ticks:
		assert_lte(moves[i].length() / SimClock.TICK_DT, w.mps + 0.001)
	assert_lt(moves[0].length(), moves[w.step_ticks / 2].length(), "he gets up to speed")


func test_he_cuts_off_an_orbit_and_alternates_otherwise() -> void:
	var f: BossFight = _servo()
	var w: ServoFootwork = ServoDuel.shipped().footwork
	var rel: Vector2 = Vector2(-3.0, 0.0)
	var across: Vector2 = (rel / rel.length()).orthogonal()
	var cycle: int = w.step_ticks + w.plant_ticks
	for k: int in 3:
		var moved: Vector2 = _sum(_walk(f, w, _read(rel, 60.0), 10 + k * cycle, cycle))
		assert_gt(moved.dot(across), 0.0, "step %d goes with his circling" % k)
	var sides: Array[float] = []
	for k: int in 2:
		var moved: Vector2 = _sum(_walk(f, w, _read(rel), 100 + k * cycle, cycle))
		sides.append(signf(moved.dot(across)))
	assert_eq(sides[0], -sides[1], "standing still, he swaps sides")


func test_a_blow_between_restarts_the_rhythm() -> void:
	var f: BossFight = _servo()
	var w: ServoFootwork = ServoDuel.shipped().footwork
	var read: BossRead = _read(Vector2(-3.0, 0.0))
	@warning_ignore("return_value_discarded")
	_walk(f, w, read, 10, w.step_ticks + 2)  # into his plant
	var after: Array[Vector2] = _walk(f, w, read, 200, 2)
	assert_gt(after[0].length(), 0.0, "after a gap he steps at once")
	assert_eq(w.steps, 2)


func test_in_the_fight_he_no_longer_stands_still_close_in() -> void:
	var f: BossFight = _servo()
	var from: Vector2 = f.body.pos
	var rivet: Vector2 = from + Vector2(-3.0, 0.0)
	var moved: float = 0.0
	for i: int in 40:
		f._tick = 10 + i
		f.brain.seen = _read(rivet - f.body.pos, 40.0)
		f.moves.brain_step(f, f.brain)
		moved = maxf(moved, f.body.pos.distance_to(from))
	assert_gt(moved, 0.5, "he took a step")
