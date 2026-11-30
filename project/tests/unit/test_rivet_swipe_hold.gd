extends GutTest
## n33 fight 04e-c: the katana crescent holds its longest arc through the linger (RivetSwipeView
## _keep_peak/_held), on a stub rig as test_rivet_swipe_frame.

const ID: int = 7


func after_each() -> void:
	MeleeSweep.on = MeleeHit.default_sweep()
	RivetSwipe.enabled = true


func _view() -> RivetSwipeView:
	var rig: CutRig = add_child_autofree(CutRig.new())
	rig.plan = RivetPlan.build()
	var card: Sprite2D = Sprite2D.new()
	rig.add_child(card)
	rig.head_card = card
	card.texture = ImageTexture.create_from_image(
		Image.create_empty(3784, 256, false, Image.FORMAT_RGBA8)
	)
	card.hframes = 8
	card.set_meta(RivetFrames.ON, RivetStrips.DIR + "p70/rivet_eq_katana.png")
	rig.gun_out = true
	rig.set_meta(RivetFrames.WEAPON, &"katana")
	rig.clips.strike_ph = Vector3(0.1, 0.05, 0.1)
	rig.clips.strike_t = 0.12
	var rigs: CharacterRigs = autofree(CharacterRigs.new())
	rigs._by_actor[ID] = rig
	var pilot: StagePilot = StagePilot.new(PlayerActions.new(false))
	pilot.melee = PlayerMelee.new(MeleeTable.weapon(&"katana"))
	var v: RivetSwipeView = RivetSwipeView.make(rigs, pilot, ID)
	rig.add_child(v)
	return v


func _arc(v: RivetSwipeView, steps: Array[float], tip_r: float) -> void:
	v._angles = PackedFloat32Array(steps)
	v._lead = steps[steps.size() - 1]
	v._from = NAN
	v._tip_r = tip_r
	v._wind = false
	v._keep_peak()


func test_the_peak_keeps_the_longest_arc_of_the_cut() -> void:
	var v: RivetSwipeView = _view()
	_arc(v, [0.0, 0.4, 0.8, 1.2], 40.0)
	var long: float = RivetSwipeTip.arc_px(v._peak)
	assert_gt(long, 40.0, "a real arc was kept")
	_arc(v, [1.2, 1.22, 1.24, 1.25], 40.0)
	assert_almost_eq(
		RivetSwipeTip.arc_px(v._peak), long, 0.001, "the eased-out stub does not replace it"
	)
	_arc(v, [0.0, 0.6, 1.2, 1.8], 40.0)
	assert_gt(RivetSwipeTip.arc_px(v._peak), long, "a longer one does")


func test_the_arc_never_shrinks_back_while_cutting_or_lingering() -> void:
	var v: RivetSwipeView = _view()
	_arc(v, [0.0, 0.4, 0.8, 1.2], 40.0)
	var peak: Vector3 = v._peak
	_arc(v, [1.2, 1.22, 1.24, 1.25], 40.0)
	assert_eq(v._held(), peak, "the eased-out cut keeps the longest arc")
	v._after = 2
	assert_eq(v._held(), peak, "past the cut: the same arc, fading")
	v._peak = Vector3.ZERO
	assert_eq(v._held(), v._shape(), "no peak kept: the live shape")


func test_a_new_cut_forgets_the_last_peak() -> void:
	var v: RivetSwipeView = _view()
	_arc(v, [0.0, 0.6, 1.2, 1.8], 400.0)
	var old: float = RivetSwipeTip.arc_px(v._peak)
	v._after = 3
	v._process(0.0)
	assert_eq(v._after, 0, "cutting again")
	assert_lt(RivetSwipeTip.arc_px(v._peak), old, "the old peak is gone")


func test_a_wind_up_frame_keeps_no_peak() -> void:
	var v: RivetSwipeView = _view()
	v._wind = true
	v._angles = PackedFloat32Array([0.0, 0.5, 1.0, 1.5])
	v._lead = 1.5
	v._tip_r = 40.0
	v._keep_peak()
	assert_eq(v._peak, Vector3.ZERO)


func test_the_lunge_camera_cell_rides_the_live_tip_not_the_held_peak() -> void:
	var v: RivetSwipeView = _view()
	_arc(v, [0.0, 0.4, 0.8], 140.0)
	var peak: Vector3 = v._peak
	v._tip_r = 170.0  # the drawn thrust blade is longer than the k5-7 cell's
	v._live = false
	assert_eq(v._held(), peak, "a slash or side cell: the held peak stays")
	v._live = true
	assert_eq(v._held(), v._shape(), "the lunge's camera cell: the live crescent")
	assert_gt(v._held().z, peak.z, "and it reaches the longer tip")


func test_only_the_thrust_files_cell_one_is_the_lunge_camera() -> void:
	var v: RivetSwipeView = _view()
	var card: Sprite2D = v._rigs.rig_for(ID).head_card
	card.frame = 1
	assert_false(RivetSwipeTip.lunge_camera(card), "the facing sheet's c1 (45) is not")
	card.set_meta(RivetFrames.ON, RivetStrips.DIR + "p70/rivet_eq_katana_thrust.png")
	assert_true(RivetSwipeTip.lunge_camera(card))
	card.set_meta(RivetFrames.ON, RivetStrips.DIR + "p70/rivet_eq_katana_thrust_recover.png")
	assert_true(RivetSwipeTip.lunge_camera(card))
	card.frame = 0
	assert_false(RivetSwipeTip.lunge_camera(card), "thrust c0 (0 facing) keeps its held arc")


## n34 chores C4 (mutate survivors): two angles are enough for a peak (>= 2, not > 2).
func test_two_angles_already_keep_a_peak() -> void:
	var v: RivetSwipeView = _view()
	_arc(v, [0.0, 1.0], 40.0)
	assert_gt(v._peak.z, 0.0, "a two-angle arc is kept")
	v._peak = Vector3.ZERO
	_arc(v, [0.5], 40.0)
	assert_eq(v._peak, Vector3.ZERO, "one angle is no arc")


## A wind-up cell records where the blade starts (`_from`), flags `_wind`, and keeps the lead.
func test_a_wind_up_cell_sets_from_and_wind_not_the_lead() -> void:
	var v: RivetSwipeView = _view()
	var card: Sprite2D = (v._rigs.rig_for(ID) as CutRig).head_card
	card.centered = false
	card.frame = 1
	card.offset = Vector2(-236.5, -250.0)
	card.set_meta(RivetFrames.ON, RivetStrips.DIR + "p70/rivet_eq_katana_windup.png")
	assert_true(RivetSwipeTip.winding(card))
	v._lead = 1.25
	v._root = Vector2.ZERO
	v._drawn_tip(card)
	assert_true(RivetSwipeTip.tip_of(card).is_finite(), "wind-up cell 1 has a tip")
	assert_true(v._wind, "winding")
	assert_false(is_nan(v._from), "the wind-up tip's angle is kept")
	assert_eq(v._lead, 1.25, "the lead is untouched by a wind-up cell")
