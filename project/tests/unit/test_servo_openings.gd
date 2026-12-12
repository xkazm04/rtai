extends GutTest
## n38 gap 4: Servo's openings pay. A parried blow reels him (every row waits stutter.reel_s), a
## hit that lands while he breathes holds the breath catch_s longer (once a breath), and a pad a
## parry choked cannot fire his burst pivot.

const RIVET_R: float = 0.6


func _servo() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"servo")
	var reg: RngRegistry = RngRegistry.new(4)
	var f: BossFight = BossFight.new(spec, reg.stream(spec.rng), spec.arena.boss_at)
	f.moves.bind(f, reg)
	var m: ServoMoves = f.moves as ServoMoves
	m.duel = ServoDuel.shipped()
	m.duel.apply(f)
	m.duel.answer.track = ServoTrack.new()  # the tracked tells are test_servo_track's
	f.start(0)
	f.body.facing = Vector2.LEFT
	return f


func _duel(f: BossFight) -> ServoDuel:
	return (f.moves as ServoMoves).duel


## Runs `id` on a Rivet out of reach and parries it on its first active tick; returns the tick
## of the parry.
func _parried(f: BossFight, id: StringName) -> int:
	var far: Vector2 = f.body.pos + Vector2(-30.0, 0.0)
	f.begin(f.spec.attacks[id], far)
	var tick: int = 1
	while not (f.state == BossFight.State.ACTIVE and f.t >= 1) and tick < 200:
		@warning_ignore("return_value_discarded")
		f.step(tick, far, RIVET_R)
		tick += 1
	f.cut_short()
	@warning_ignore("return_value_discarded")
	f.step(tick, far, RIVET_R)
	return tick


func test_a_parry_reels_him_past_every_chain_window() -> void:
	var f: BossFight = _servo()
	var st: ServoStutter = _duel(f).stutter
	var swipe: BossAttack = f.spec.attacks[&"rotor_swipe"]
	var at: int = _parried(f, &"rotor_swipe")
	assert_eq(st.reels, 1)
	assert_eq(st.reel_ticks, 48, "0.8 s")
	for id: StringName in f.spec.phases[0].attacks:
		var ready: int = f.ready_at.get(id, 0)
		assert_gte(ready, at + st.reel_ticks, "%s waits" % id)
	var chain_end: int = at + swipe.recovery + swipe.follows[&"rotor_backhand"]
	assert_gt(at + st.reel_ticks, chain_end, "no blow chains out of a parried one")


## Caught breaths after a breath begins and two hits land on him, Rivet `m` metres off.
func _catches(m: float) -> Array[int]:
	var f: BossFight = _servo()
	var b: ServoBreath = _duel(f).breath
	var at: Vector2 = f.body.pos + Vector2(-m, 0.0)
	@warning_ignore("return_value_discarded")
	f.step(1, at, RIVET_R)
	b.call(&"_breathe", f)  # a string just ended
	var end: int = b.rest_until
	var out: Array[int] = []
	for i: int in 2:
		@warning_ignore("return_value_discarded")
		f.hurt(2.0)
		@warning_ignore("return_value_discarded")
		f.step(2 + i, at, RIVET_R)
		out.append(b.caught)
		out.append(b.rest_until - end)
	return out


func test_a_close_hit_in_the_breath_holds_it_once() -> void:
	var catch: int = ServoDuel.shipped().breath.catch_ticks
	assert_eq(catch, 24, "0.4 s")
	var once: Array[int] = [1, catch, 1, catch]
	var none: Array[int] = [0, 0, 0, 0]
	assert_eq(_catches(3.0), once, "once a breath: a stream does not hold him")
	assert_eq(_catches(ServoBreath.CATCH_M + 3.0), none, "a shot from range does not")


## Pivots fired in 10 ticks with Rivet 90 degrees off his facing, the firing pad choked or not.
func _pivots(choked: bool) -> int:
	var f: BossFight = _servo()
	for id: StringName in f.spec.attacks:
		f.ready_at[id] = 100000
	var at: Vector2 = f.body.pos + Vector2(0.0, 3.0)
	var side: float = signf(f.body.facing.angle_to(Vector2.DOWN))
	if choked:
		_duel(f).stutter.until[1 if side > 0.0 else -1] = 100000  # that pad was parried
	f.brain = BossBrain.new(f, RngRegistry.new(4).stream(f.spec.rng))
	for i: int in 10:
		@warning_ignore("return_value_discarded")
		f.step(10 + i, at, RIVET_R)
	return _duel(f).answer.pivot.count


func test_a_choked_pad_cannot_fire_the_pivot() -> void:
	assert_eq(_pivots(false), 1, "a free pad fires it")
	assert_eq(_pivots(true), 0, "his turn toward the choked side is the slow one")


func test_in_an_opening_he_never_steps_back_out_of_a_hug() -> void:
	var w: ServoFootwork = ServoDuel.shipped().footwork
	var read: BossRead = BossRead.new()
	read.rel = Vector2(-1.5, 0.0)
	read.dist = 1.5
	assert_lt(w.way(read).dot(Vector2.LEFT), 0.0, "a hug: he steps back")
	assert_almost_eq(w.way(read, true).dot(Vector2.LEFT), 0.0, 0.0001, "reeling: he holds")
