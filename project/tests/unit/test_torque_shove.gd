extends GutTest
## n40 duel: Torque's point-blank shove from his guard (TorqueShove, torque.json `shove`). Rounds
## the ward turns at arm's length build a streak; at `after` of them he drives both forearms out.

var _fight: BossFight
var _ward: TorqueWard
var _read: BossRead


func before_each() -> void:
	LaunchArgs.parse(["--duel-n40=on"])
	var spec: BossSpec = BossSpec.shipped(&"torque")
	_fight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2.ZERO)
	_fight.start()
	_fight.body.facing = Vector2.RIGHT
	_ward = TorqueWard.new(TorqueTuning.shipped())
	_ward.up = true
	_read = BossRead.new()
	_read.rel = Vector2(1.8, 0.0)
	_read.dist = 1.8


func after_each() -> void:
	LaunchArgs.parse()


func _turn(shove: TorqueShove, at: int, rounds: int = 1) -> bool:
	_fight._tick = at
	_ward.turned += rounds
	return shove.step(_fight, _ward, _read)


func test_off_without_the_flag_and_on_under_it_or_the_umbrella() -> void:
	LaunchArgs.parse()
	assert_false(TorqueShove.from_flags().on(), "main: no shove")
	assert_false(TorqueMoves.new().shove.on())
	var out: StreamPeerBuffer = StreamPeerBuffer.new()
	TorqueShove.from_flags().write_state(out)
	assert_eq(out.get_size(), 0, "off writes nothing to the replay hash")
	LaunchArgs.parse(["--n40=on"])
	assert_true(TorqueShove.from_flags().on(), "the umbrella")
	LaunchArgs.parse(["--n40=on", "--duel-n40=off"])
	assert_false(TorqueShove.from_flags().on(), "an explicit off wins over the umbrella")
	LaunchArgs.parse(["--duel-n40=on"])
	assert_true(TorqueShove.from_flags().on())


func test_the_row_is_a_quick_told_blow_that_throws() -> void:
	var a: BossAttack = TorqueShove.from_flags().attack
	assert_eq(a.id, TorqueShove.ID)
	assert_true(a.parryable, "a timed parry turns it")
	assert_true(a.blockable, "the guard takes it")
	assert_gt(a.knock_m, 0.0, "it throws Rivet out of point-blank")
	assert_gt(a.windup, a.lock, "a tell, aimed then locked")
	assert_between(a.windup, 10, 20, "from the guard: short")
	assert_false(_fight.spec.attacks.has(TorqueShove.ID), "never in the picker's rows")


func test_rounds_turned_at_arms_length_start_the_shove() -> void:
	var shove: TorqueShove = TorqueShove.from_flags()
	assert_false(_turn(shove, 100), "one round is a warning")
	assert_true(_turn(shove, 110), "the second inside within_s")
	assert_eq(_fight.state, BossFight.State.WINDUP)
	assert_eq(_fight.attack.id, TorqueShove.ID)
	assert_eq(shove.count, 1)


func test_once_per_cooldown() -> void:
	var shove: TorqueShove = TorqueShove.from_flags()
	assert_true(_turn(shove, 100, 2))
	_fight.state = BossFight.State.IDLE
	assert_false(_turn(shove, 100 + shove.cd - 1, 2), "still on its cooldown")
	assert_true(_turn(shove, 100 + shove.cd, 2))


func test_a_lapsed_streak_far_rivet_or_lowered_ward_does_not_shove() -> void:
	var shove: TorqueShove = TorqueShove.from_flags()
	assert_false(_turn(shove, 100))
	assert_false(_turn(shove, 100 + shove.within + 1), "the gap lapsed the streak")
	_read.dist = _fight.body.radius_m + shove.reach_m + 0.1
	assert_false(_turn(shove, 100 + shove.within + 5), "out of point-blank")
	_read.dist = 1.8
	_ward.up = false
	assert_false(_turn(shove, 100 + shove.within + 6), "no guard up, no shove from it")
	_ward.up = true
	assert_true(_turn(shove, 100 + shove.within + 7))


func test_through_the_tell_he_rocks_back_off_rivet_until_the_lock() -> void:
	LaunchArgs.parse(["--duel-n40=on", "--boss-brain=on"])
	var shove: TorqueShove = TorqueShove.from_flags()
	_fight.brain = BossBrain.enrol(_fight, RngRegistry.new(5).stream(_fight.spec.rng))
	_fight.brain.seen.rel = _read.rel
	_fight.brain.seen.dist = _read.dist
	assert_true(_turn(shove, 100, 2))
	var from: Vector2 = _fight.body.pos
	for i: int in shove.attack.windup - shove.attack.lock:
		shove.tell_step(_fight)
	assert_almost_eq(from.x - _fight.body.pos.x, shove.back_m, 0.001, "back off Rivet (to his +x)")
	assert_gt(shove.back_m, 0.0)
	_fight.locked = true
	var held: Vector2 = _fight.body.pos
	shove.tell_step(_fight)
	assert_eq(_fight.body.pos, held, "locked: he plants and drives")
