extends GutTest
## n37: pressure and breath (--boss-brain; ServoBreath, servo.json duel.breath): his blows come in
## strings that grow with the phases, and after a string he breathes, every row waiting.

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
	f.start(0)
	f.body.facing = Vector2.LEFT
	return f


func _breath(f: BossFight) -> ServoBreath:
	return (f.moves as ServoMoves).duel.breath


## Runs `id` to its end on a Rivet out of reach, from `tick`; returns the first IDLE tick after it.
func _blow(f: BossFight, id: StringName, tick: int) -> int:
	var far: Vector2 = f.body.pos + Vector2(-30.0, 0.0)
	f.begin(f.spec.attacks[id], far)
	var t: int = tick
	while f.state != BossFight.State.IDLE and t < tick + 400:
		@warning_ignore("return_value_discarded")
		f.step(t, far, RIVET_R)
		t += 1
	@warning_ignore("return_value_discarded")
	f.step(t, far, RIVET_R)  # the first idle tick: the breath is taken here, before a pick
	return t + 1


func test_it_loads() -> void:
	var b: ServoBreath = ServoDuel.shipped().breath
	assert_gt(b.ticks, 0)
	assert_eq(b.strings.size(), 3, "one string length per phase")
	assert_lte(b.strings[0], b.strings[1], "the strings grow as the fight goes on")
	assert_lte(b.strings[1], b.strings[2])
	assert_eq(ServoBreath.from_row({}).ticks, 0, "no block: he chains as before")


## n40 duel: the n37 call, strings of 3 / 3 / 4, under --duel-n40 or the umbrella only.
func test_the_n40_strings_are_three_three_four_under_the_flag_only() -> void:
	LaunchArgs.parse()
	assert_eq(ServoDuel.shipped().breath.strings, [2, 3, 4] as Array[int], "main")
	LaunchArgs.parse(["--n40=on"])
	assert_eq(ServoDuel.shipped().breath.strings, [3, 3, 4] as Array[int], "the umbrella")
	LaunchArgs.parse(["--n40=on", "--duel-n40=off"])
	assert_eq(ServoDuel.shipped().breath.strings, [2, 3, 4] as Array[int], "an explicit off wins")
	LaunchArgs.parse()


func test_after_a_string_every_row_waits() -> void:
	var f: BossFight = _servo()
	var n: int = _breath(f).string_of(0)
	var t: int = 10
	for i: int in n - 1:
		t = _blow(f, &"rotor_swipe" if i % 2 == 0 else &"rotor_backhand", t)
		assert_eq(_breath(f).count, 0, "blow %d of the string: no breath yet" % (i + 1))
	t = _blow(f, &"rotor_spin", t)
	assert_eq(_breath(f).count, 1, "the string's last blow is followed by a breath")
	assert_true(ServoBreath.of(f), "the rig vents through the breath")
	for id: StringName in f.spec.phases[0].attacks:
		var ready: int = f.ready_at.get(id, 0)
		assert_gte(ready, t - 1 + _breath(f).ticks - 1, "%s waits the breath" % id)


func test_a_long_gap_starts_a_new_string() -> void:
	var f: BossFight = _servo()
	var b: ServoBreath = _breath(f)
	var t: int = 10
	for i: int in b.string_of(0) - 1:
		t = _blow(f, &"rotor_swipe", t)
	for i: int in b.ticks + 2:  # he stood off for a breath of his own
		b.step(f, f.body.pos + Vector2(-30.0, 0.0))
	t = _blow(f, &"rotor_swipe", t + b.ticks + 2)
	assert_eq(b.count, 0, "the string started again")
