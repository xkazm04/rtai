extends GutTest
## n45 stop-turn: slowing to a halt his feet come together, he turns to his aim on them and stands;
## a steady walk, a new aim and the switch off change nothing.

var _saved: PackedStringArray


func before_each() -> void:
	_saved = TestStateGuard.launch_args()
	LaunchArgs.parse(["--stop-turn-n45=on"])


func after_each() -> void:
	LaunchArgs.parse(_saved)


func _rig() -> CutRig:
	var rig: CutRig = add_child_autofree(CutRig.new())
	rig.setup(RivetPlan.build(), RigVariant.rivet())
	rig.t_alive = 1.0
	return rig


func _card(cols: int) -> Sprite2D:
	var card: Sprite2D = autofree(Sprite2D.new())
	card.hframes = cols
	card.vframes = RivetWalk.ROWS
	card.set_meta(RivetFrames.ON, "p70/rivet_walk8.png")
	return card


func _step(rig: CutRig, card: Sprite2D, mps: float, ph: float) -> float:
	rig.t_alive += SimClock.TICK_DT
	rig.speed_now = mps * CharacterRigs.PX_PER_M
	rig.vel_in = Vector2.from_angle(rig.face_to) * rig.speed_now
	return RivetStop.phase(rig, card, ph)


func test_the_feet_meet_in_the_step_he_is_in() -> void:
	assert_eq(RivetWalk.frame_of(0, RivetStop.passing(0.1, 4), 4) % 4, 1)
	assert_eq(RivetWalk.frame_of(0, RivetStop.passing(0.6, 4), 4) % 4, 3)
	assert_eq(RivetWalk.frame_of(0, RivetStop.passing(0.45, 8), 8) % 8, 2)
	assert_eq(RivetWalk.frame_of(0, RivetStop.passing(0.99, 8), 8) % 8, 6)


func test_slowing_brings_the_feet_together_and_a_steady_walk_steps() -> void:
	var rig: CutRig = _rig()
	var card: Sprite2D = _card(8)
	assert_eq(_step(rig, card, 2.4, 0.05), 0.05, "walking")
	assert_eq(_step(rig, card, 1.4, 0.05), RivetStop.passing(0.05, 8), "slowing")
	for tick: int in RivetStop.STEADY_TICKS:
		assert_eq(_step(rig, card, 1.4, 0.05), RivetStop.passing(0.05, 8))
	assert_eq(_step(rig, card, 1.4, 0.05), 0.05, "a slow walk is a walk")
	assert_eq(_step(rig, card, 0.3, 0.05), RivetStop.passing(0.05, 8))
	assert_eq(_step(rig, card, 0.9, 0.3), 0.3, "he walks on in the same tick")


## A halt out of a strafe: he walked in row `row` while he aims along octant 0.
func _halted(row: int) -> CutRig:
	var rig: CutRig = _rig()
	rig.speed_now = 100.0
	@warning_ignore("return_value_discarded")
	RivetWalk.moving(rig)
	@warning_ignore("return_value_discarded")
	_step(rig, _card(8), 0.1, 0.0)
	var stop: RivetStop = rig.get_meta(RivetStop.META)
	stop._row = row
	rig.speed_now = 0.0
	return rig


func test_he_turns_to_his_aim_feet_together_and_then_stands() -> void:
	var rig: CutRig = _halted(1)
	var turned: int = 0
	for tick: int in 20:
		rig.t_alive += SimClock.TICK_DT
		if RivetStop.turning(rig):
			turned += 1
			assert_eq(RivetStop.phase(rig, _card(8), 0.1), RivetStop.passing(0.1, 8))
			assert_ne(RivetWalk.path_of(rig, "p70", &""), "", "on the walk's drawing")
	assert_between(turned, 2, RivetStop.TURN_TICKS)
	assert_eq(RivetWalk.path_of(rig, "p70", &""), "", "then the stand")


func test_who_walked_the_way_he_aims_just_stands() -> void:
	var rig: CutRig = _halted(0)
	for tick: int in 20:
		rig.t_alive += SimClock.TICK_DT
		assert_false(RivetStop.turning(rig))


func test_a_new_aim_or_a_blow_ends_the_turn_at_once() -> void:
	for blow: bool in [false, true]:
		var rig: CutRig = _halted(1)
		while RivetWalk.moving(rig):
			rig.t_alive += SimClock.TICK_DT
		assert_true(RivetStop.turning(rig))
		if blow:
			rig.clips.strike_t = 0.0
		else:
			rig.face_to = PI * 0.5
		assert_false(RivetStop.turning(rig))
		rig.clips.strike_t = -1.0
		rig.face_to = 0.0
		assert_false(RivetStop.turning(rig), "and it does not come back")


func test_a_strafe_turned_round_goes_through_the_aims_own_row() -> void:
	var rig: CutRig = _rig()
	rig.vel_in = Vector2.DOWN * 120.0
	assert_eq(RivetStride.row(rig, 0), 1, "the strafe's row")
	rig.vel_in = Vector2.UP * 120.0
	var seen: Array[int] = []
	for tick: int in 16:
		rig.t_alive += SimClock.TICK_DT
		seen.append(RivetStride.row(rig, 0))
	assert_eq(seen[-1], 7, "the other strafe's row")
	assert_between(seen.count(0), 5, 7, "by way of the aim's")


func test_off_nothing_is_kept_on_the_rig() -> void:
	LaunchArgs.parse([])
	var rig: CutRig = _rig()
	assert_eq(_step(rig, _card(8), 0.2, 0.05), 0.05)
	assert_false(RivetStop.turning(rig))
	assert_false(rig.has_meta(RivetStop.META))
