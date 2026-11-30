extends GutTest
## n33 fight 02e: RivetSwipeView's per-frame update driven on a stub rig (a CharacterRigs holding
## one CutRig, a StagePilot's katana combo), and its pure per-frame numbers (RivetSwipeTip): the
## 02c/02d mutate survivors in _process, _draw's fade and alpha, _sweep's side and _hit.

const ID: int = 7


func after_each() -> void:
	MeleeSweep.on = MeleeHit.default_sweep()
	MeleeHit.plasma_wide = false
	RivetSwipe.enabled = true


func _rig() -> CutRig:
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
	return rig


func _view(rig: CutRig) -> RivetSwipeView:
	var rigs: CharacterRigs = autofree(CharacterRigs.new())
	rigs._by_actor[ID] = rig
	var pilot: StagePilot = StagePilot.new(PlayerActions.new(false))
	pilot.melee = PlayerMelee.new(MeleeTable.weapon(&"katana"))
	var v: RivetSwipeView = RivetSwipeView.make(rigs, pilot, ID)
	rig.add_child(v)
	return v


func test_a_cutting_frame_keeps_an_angle_and_the_drawn_tip() -> void:
	var rig: CutRig = _rig()
	var v: RivetSwipeView = _view(rig)
	assert_true(MeleeSwing.cutting(rig.clips.strike_t, rig.clips.strike_ph), "the stub cuts")
	v._process(0.0)
	v._process(0.0)
	assert_eq(v._angles.size(), 2, "one angle a cutting frame")
	assert_eq(v._after, 0)
	assert_false(is_nan(v._lead), "the drawn tip read this frame")
	assert_gt(v._tip_r, 0.0)
	assert_almost_eq(v._root, RivetSwipeView.band_root(v, rig), Vector2(0.01, 0.01), "blade height")


func test_the_trail_keeps_its_frames_then_lingers_and_clears() -> void:
	var rig: CutRig = _rig()
	var v: RivetSwipeView = _view(rig)
	var keep: int = MeleeSmearView.trail_frames(v._pilot.melee.combo.table)
	for _i: int in keep + 3:
		v._process(0.0)
	assert_eq(v._angles.size(), keep, "the oldest angle drops")
	rig.clips.strike_t = 5.0
	v._process(0.0)
	assert_eq(v._after, 1, "one frame past the cut")
	for _i: int in RivetSwipeView.LINGER - 1:
		v._process(0.0)
	assert_eq(v._angles.size(), keep, "still lingering at LINGER")
	v._process(0.0)
	assert_true(v._angles.is_empty(), "cleared past LINGER")


func test_the_view_draws_under_his_figure_away_from_the_camera() -> void:
	var rig: CutRig = _rig()
	var v: RivetSwipeView = _view(rig)
	var seen: Dictionary[int, bool] = {}
	for i: int in 8:
		rig.face_to = float(i) * TAU / 8.0
		v._process(0.0)
		var o: int = RivetFrames.oct_of(rig)
		seen[o] = true
		var want: int = rig.plan.head_z - 1 if o >= 5 else 0
		assert_eq(v.z_index, want, "octant %d" % o)
	assert_gt(seen.size(), 4, "the facings reach several octants")


func test_the_angle_goes_the_short_way_round() -> void:
	assert_almost_eq(RivetSwipeTip.unwrap(3.0, -3.0), TAU - 3.0, 0.0001, "across +PI")
	assert_almost_eq(RivetSwipeTip.unwrap(-3.0, 3.0), 3.0 - TAU, 0.0001, "across -PI")
	assert_almost_eq(RivetSwipeTip.unwrap(0.5, 0.7), 0.7, 0.0001, "near: as is")


func test_the_finished_arc_fades_out_in_linger_frames() -> void:
	assert_almost_eq(RivetSwipeTip.fade_of(0), 1.0, 0.0001)
	var n: float = float(RivetSwipeView.LINGER + 1)
	assert_almost_eq(RivetSwipeTip.fade_of(4), 1.6 - 4.0 / n * 1.6, 0.0001, "on the way out")
	assert_almost_eq(RivetSwipeTip.fade_of(RivetSwipeView.LINGER + 1), 0.0, 0.0001, "gone")
	assert_almost_eq(RivetSwipeTip.fade_of(1), 1.0, 0.0001, "full a frame on")


func test_the_trail_fades_toward_its_end() -> void:
	assert_almost_eq(RivetSwipeTip.alpha_at(0), RivetSwipeView.TAIL_A, 0.0001, "the trailing end")
	assert_almost_eq(RivetSwipeTip.alpha_at(RivetSwipeView.STEPS), 1.0, 0.0001, "the lead")
	assert_almost_eq(RivetSwipeTip.alpha_at(RivetSwipeView.STEPS + 3), 1.0, 0.0001, "the cap")
	var t: float = 8.0 / RivetSwipeView.STEPS
	assert_almost_eq(RivetSwipeTip.alpha_at(8), lerpf(RivetSwipeView.TAIL_A, 1.0, t), 0.0001)


## n33 fight 04e: the trailing half stays visible (at 32 px/m a transparent tail left a flicker).
func test_the_trail_keeps_half_its_alpha_at_the_end() -> void:
	assert_almost_eq(RivetSwipeView.TAIL_A, 0.5, 0.05, "the trailing end about half")
	assert_gte(RivetSwipeTip.alpha_at(8), 0.7, "the trail's middle")
	assert_gt(RivetSwipeTip.LEN_K, 0.2, "the width grows with the arc fast enough to read")


func test_the_swing_side_alternates_with_the_hit() -> void:
	assert_eq(RivetSwipeTip.side_of(1), 1.0)
	assert_eq(RivetSwipeTip.side_of(2), -1.0)
	assert_eq(RivetSwipeTip.side_of(3), 1.0)


func test_claw_crescent_leads_at_the_tested_sector_for_both_sides() -> void:
	for previous: int in [0, 1]:
		var rig: CutRig = _rig()
		rig.gun_out = false
		rig.face_to = 0.35
		rig.head_card.set_meta(RivetFrames.ON, RivetStrips.DIR + "p70/" + RivetStrike.STRIP)
		rig.head_card.hframes = RivetStrike.COLS
		rig.head_card.vframes = RivetStrike.ROWS
		var view: RivetSwipeView = _view(rig)
		view._pilot.melee = PlayerMelee.new()
		var combo: MeleeCombo = view._pilot.melee.combo
		combo.last_index = previous
		combo.press()
		var h: MeleeHit = combo.current()
		var side: float = MeleeSweep.side(combo)
		var window: Vector2i = MeleeSweep.window(h)
		for tick: int in range(1, window.y + 2):
			combo.step()
			view._process(0.0)
			if tick < window.x:
				assert_true(view._angles.is_empty())
			elif tick <= window.y:
				var angle: float = MeleeSweep.drawn(combo, h, tick) * side
				var lead: float = rig.face_to + clampf(angle, h.sweep_arc.x, h.sweep_arc.y) * side
				assert_false(view._angles.is_empty())
				if not view._angles.is_empty():
					assert_almost_eq(
						view._angles[-1], lead, 0.0001, "side %s tick %d" % [side, tick]
					)
			else:
				assert_eq(view._after, 1, "the trail starts fading after the last cut")


func test_the_hit_is_the_current_or_the_one_just_ended() -> void:
	var c: MeleeCombo = MeleeCombo.new(MeleeTable.weapon(&"katana"))
	var n: int = c.table.hits.size()
	assert_null(RivetSwipeTip.hit_of(c), "no hit yet")
	c.last_index = 1
	assert_eq(RivetSwipeTip.hit_of(c), c.table.hits[0], "the first, just ended")
	c.last_index = n
	assert_eq(RivetSwipeTip.hit_of(c), c.table.hits[n - 1], "the last, just ended")
	c.last_index = n + 1
	assert_null(RivetSwipeTip.hit_of(c), "past the table")
	c.hit_index = 1
	assert_eq(RivetSwipeTip.hit_of(c), c.table.hits[0], "the current one first")


## n34 chores C4 (mutate survivor): the stored angle is in the view's own frame, so a rotated view
## subtracts its global rotation (- not +).
func test_the_angle_is_taken_in_the_views_own_rotation() -> void:
	var rig: CutRig = _rig()
	var v: RivetSwipeView = _view(rig)
	rig.rotation = 0.6
	assert_almost_eq(v.global_rotation, 0.6, 0.0001, "the view turns with its rig")
	v._process(0.0)
	var want: float = rig.face_to + v._sweep(rig) - v.global_rotation
	assert_eq(v._angles.size(), 1)
	assert_almost_eq(v._angles[0], want, 0.0001)
