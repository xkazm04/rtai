extends GutTest
## n44 roll: the drawn dodge (RivetDodge, rivet_dodge.json): which pose at which tick, where its
## contact point lies, what ends it.

const FLAG: String = RivetDodge.ROLL_FLAG

var _was: Array[RivetDodgeMove] = []


func before_each() -> void:
	_was = RivetDodge.moves().duplicate()
	LaunchArgs.parse(PackedStringArray([FLAG + "=on"]))
	ViewMode.select("tilt70")


func after_each() -> void:
	RivetDodge._moves = _was
	LaunchArgs.parse(PackedStringArray())
	ViewMode.select("top")


## A move on a sheet that is always there (n43's 5 x 5 blows), so the test needs no roll art.
func _move() -> RivetDodgeMove:
	var row: Dictionary = {
		"id": "test",
		"flag": FLAG,
		"strip": RivetBlow.FILE,
		"cols": 5.0,
		"rows": 5.0,
		"foot_px": 24.0,
		"hold_ticks": [4.0, 6.0, 6.0, 6.0, 8.0],
		"lift_m": [0.0, 0.0, 0.4, 0.0, 0.0],
		"shadow_k": [1.0, 0.5, 0.5, 0.5, 1.0],
		"along_m": [[0.0, -0.2], [0.0, 0.0], [0.0, 0.0], [0.0, 0.0], [0.0, 0.0]],
		"size": {"p70": 1.0},
		"exit_cols": {"p70": [2.0, 2.0, 6.0, 2.0, 2.0, 2.0, 2.0, 2.0]},
		"touches": [{"cue": "roll_thud", "dust": 0.3, "tick": 6.0, "ways_deg": [70.0, -70.0]}],
	}
	return RivetDodgeMove.read(DataTable.parse("{}", "", "test"), row)


func _rig() -> CutRig:
	RivetDodge._moves = [_move()]
	var rig: CutRig = add_child_autofree(CutRig.new())
	rig.head_card = Sprite2D.new()
	rig.head_card.centered = false
	rig.add_child(rig.head_card)
	return rig


func _pose(rig: CutRig, ticks: int) -> String:
	rig.t_alive = (ticks + 1) * SimClock.TICK_DT
	var path: String = RivetDodge.path_or(rig, "p70", "old")
	if path != "old":
		rig.head_card.texture = load(path)
		rig.head_card.set_meta(RivetFrames.ON, path)
	return path


func test_the_shipped_rows_are_whole() -> void:
	for m: RivetDodgeMove in _was:
		assert_true(m.whole(), "%s names every pose" % m.id)
		assert_true(FlagRegistry.shared().is_known(m.flag), m.flag)


func test_poses_follow_their_holds_and_the_move_ends() -> void:
	var rig: CutRig = _rig()
	RivetDodge.begin(rig, Vector2.LEFT)
	rig.clips.roll(22 * SimClock.TICK_DT)
	var seen: PackedInt32Array = []
	for t: int in 30:
		assert_ne(_pose(rig, t), "old", "tick %d" % t)
		assert_true(RivetDodge.placed(rig, rig.head_card, 0.5, 50.0))
		@warning_ignore("return_value_discarded")
		seen.append(rig.head_card.frame_coords.x)
		assert_eq(rig.head_card.frame_coords.y, 2, "the side facing")
		assert_true(rig.head_card.flip_h, "mirrored to the left")
	assert_eq(seen.count(0), 4)
	assert_eq(seen.count(4), 8)
	assert_eq(_pose(rig, 30), "old", "over")
	assert_eq(RivetDodge.age(rig), -1)


func test_his_run_goes_on_from_the_last_drawing() -> void:
	var rig: CutRig = _rig()
	var walk: String = RivetStrips.DIR + "p70/" + RivetWalk.STRIP
	RivetDodge.begin(rig, Vector2.RIGHT)
	rig.t_alive = 31 * SimClock.TICK_DT
	assert_eq(RivetDodge.path_or(rig, "p70", walk).get_file(), RivetWalk.RUN, "no walk between")
	var phase: float = rig.get_meta(RivetWalk.META_PH, 0.0)
	assert_eq(RivetWalk.frame_of(RivetFrames.oct_of(rig), phase, 8) % 8, 6, "the matching legs")
	rig.t_alive += (RivetDodge.OUT_TICKS + 1) * SimClock.TICK_DT
	assert_eq(RivetDodge.path_or(rig, "p70", walk), walk, "then the walk is a walk again")


func test_the_contact_point_lies_on_his_spot_lifted_and_moved_as_the_row_says() -> void:
	var rig: CutRig = _rig()
	RivetDodge.begin(rig, Vector2.RIGHT)
	rig.clips.roll(22 * SimClock.TICK_DT)
	rig.global_position = Vector2(100.0, 40.0)
	@warning_ignore("return_value_discarded")
	_pose(rig, 0)
	@warning_ignore("return_value_discarded")
	RivetDodge.placed(rig, rig.head_card, 0.5, 50.0)
	assert_almost_eq(rig.head_card.global_position, Vector2(100.0, 40.0), Vector2.ONE * 0.01)
	@warning_ignore("return_value_discarded")
	_pose(rig, 2)
	@warning_ignore("return_value_discarded")
	RivetDodge.placed(rig, rig.head_card, 0.5, 50.0)
	assert_almost_eq(rig.head_card.global_position.x, 100.0 - 0.1 * SimConst.PX_PER_M, 0.01)
	@warning_ignore("return_value_discarded")
	_pose(rig, 10)
	@warning_ignore("return_value_discarded")
	RivetDodge.placed(rig, rig.head_card, 0.5, 50.0)
	assert_lt(rig.head_card.global_position.y, 40.0 - 1.0, "he is off the ground")


func test_a_strike_ends_the_rise_but_not_the_roll() -> void:
	var rig: CutRig = _rig()
	RivetDodge.begin(rig, Vector2.UP)
	rig.clips.roll(22 * SimClock.TICK_DT)
	rig.clips.strike_t = 0.1
	assert_ne(_pose(rig, 5), "old", "a swing he rolled out of does not come back")
	rig.clips.roll_t = 0.0
	assert_eq(_pose(rig, 24), "old", "a strike out of the recovery is drawn at once")


func test_he_touches_the_road_once_with_one_thud() -> void:
	var rig: CutRig = _rig()
	var bus: EventBus = autofree(EventBus.new())
	var rng: RandomNumberGenerator = RngRegistry.new(3).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), bus, rng)
	var heard: Array[StringName] = []
	var play: Callable = func(id: StringName, _at: Vector2, _t: int) -> void: heard.append(id)
	arena.set_meta(ImpactSound.KEY, play)
	var touch: RivetDodgeTouch = RivetDodgeTouch.new()
	assert_false(touch.step(rig, arena, null), "no dodge")
	RivetDodge.begin(rig, Vector2.UP)
	for t: int in [0, 4, 8, 12]:  # a frame may skip the touch's own tick
		rig.t_alive = (t + 1) * SimClock.TICK_DT
		assert_true(touch.step(rig, arena, null))
	assert_eq(heard, [&"roll_thud"] as Array[StringName])


func test_without_a_flag_or_a_strip_the_old_roll_draws() -> void:
	var rig: CutRig = _rig()
	RivetDodge._moves[0].strip = "no_such_strip.png"
	RivetDodge.begin(rig, Vector2.UP)
	assert_eq(RivetDodge.age(rig), -1)
	LaunchArgs.parse(PackedStringArray([FLAG + "=off"]))
	RivetDodge._moves = [_move()]
	RivetDodge.begin(rig, Vector2.UP)
	assert_eq(RivetDodge.age(rig), -1)
