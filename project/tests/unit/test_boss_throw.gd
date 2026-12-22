extends GutTest
## n43 weight: a parry throws a boss off his place in a course (BossThrow): caught off balance on
## the contact, carried back on his feet, a heel catches, he hangs, he steps home. Render only.

const AT: int = 500

var _stance: BossStance = null


func before_each() -> void:
	BossPoseFlag.forced = 1
	WeightFlag.forced = 1


func after_each() -> void:
	BossPoseFlag.forced = -1
	WeightFlag.forced = -1


## A fight whose blow was perfectly parried `age` ticks ago by a guard on his left.
func _parried(age: int) -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(4).stream(spec.rng), Vector2.ZERO)
	f.start()
	@warning_ignore("return_value_discarded")
	f.step(AT + age, Vector2(30, 0), 0.6)
	f.state = BossFight.State.RECOVER
	_stance = BossStance.new()
	_stance.parry_tick = AT
	_stance.parry_at = f.body.pos - Vector2(2.0, 0.0)
	return f


func _back(age: int) -> float:
	return BossThrow.shove_m(_parried(age), _stance).x


func test_he_is_carried_back_after_the_contact_and_stands_home_when_it_ends() -> void:
	assert_gt(_back(0), 0.0, "off his place on the contact")
	assert_gt(_back(6), _back(0) * 2.0, "and his feet go on back from there")
	assert_almost_eq(_back(18), _back(12), 0.02, "where the heel caught he hangs")
	assert_lt(_back(BossHurt.PARRY_TICKS - 1), 0.05, "and he is home when it is over")
	assert_eq(_back(BossHurt.PARRY_TICKS), 0.0)


func test_no_tick_of_the_course_jumps() -> void:
	for keys: Array[Vector2] in [BossThrow.FEET, BossThrow.TOP]:
		for i: int in range(1, BossHurt.PARRY_TICKS):
			var was: float = BossThrow.along(keys, float(i - 1) / BossHurt.PARRY_TICKS)
			var now: float = BossThrow.along(keys, float(i) / BossHurt.PARRY_TICKS)
			assert_lt(absf(now - was), 0.25, "tick %d" % i)


func test_the_heel_catches_once_and_his_top_goes_on() -> void:
	var caught: int = 0
	for age: int in BossHurt.PARRY_TICKS:
		caught += int(BossThrow.catches(_parried(age), _stance))
	assert_eq(caught, 1)
	var feet: Transform2D = BossThrow.bend(_parried(6), _stance)
	var hung: Transform2D = BossThrow.bend(_parried(13), _stance)
	assert_gt(-hung.y.x, -feet.y.x * 1.5, "he tips furthest after his feet have stopped")
	assert_ne(
		BossThrow.foot(_parried(2), _stance), BossThrow.foot(_parried(6), _stance), "two steps"
	)
	assert_eq(BossThrow.foot(_parried(14), _stance), -1, "then they stand")


func test_a_tell_is_read_where_he_stands() -> void:
	var f: BossFight = _parried(14)
	f.state = BossFight.State.WINDUP
	f.t = BossThrow.TELL_TICKS
	assert_eq(BossThrow.shove_m(f, _stance), Vector2.ZERO)
	assert_eq(BossThrow.bend(f, _stance), Transform2D.IDENTITY)


## His rig, and the press plates on their rods, are laid from the same thrown place.
func test_the_king_takes_his_plates_with_him() -> void:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(4).stream(spec.rng), Vector2.ZERO)
	f.start()
	@warning_ignore("return_value_discarded")
	f.step(AT + 14, Vector2(30, 0), 0.6)
	f.state = BossFight.State.RECOVER
	_stance = BossStance.new()
	_stance.parry_tick = AT
	_stance.parry_at = f.body.pos - Vector2(2.0, 0.0)
	BossHurt.note(f, _stance)
	f.phase = 0
	assert_eq(KingBeats.stands_m(f), f.body.pos, "on the throne he is thrown in his seat")
	f.phase = KingBeats.foot(f)
	assert_gt(KingBeats.stands_m(f).x, f.body.pos.x + 0.2)
	var laid: Vector2 = KingBeats.king_px(f, Vector2.ZERO)
	assert_almost_eq(laid, BossView.ink_px(KingBeats.stands_m(f)), Vector2(0.01, 0.01))


func test_flag_off_is_the_n39_recoil() -> void:
	WeightFlag.forced = 0
	var f: BossFight = _parried(5)
	assert_eq(BossThrow.shove_m(f, _stance), BossRecoilPose.shove_m(f, _stance))
	assert_eq(BossThrow.bend(f, _stance, 1.5), BossRecoilPose.bend(f, _stance, 1.5))
	assert_eq(BossThrow.feet_m(f, _stance), Vector2.ZERO, "his legs and shadow stay on their place")
	assert_eq(BossThrow.foot(f, _stance), -1)
