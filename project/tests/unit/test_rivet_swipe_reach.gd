extends GutTest
## n33 fight 02a (the owner's "melee weapons are visible smashing through enemies and nothing
## happened"): RivetSwipeView's crescent, the swing drawn in the octants whose cell shows no blade
## (RivetSwipe.BLADE_DRAWN 0), reaches the hit's reach plus the body radius the sweep tests
## (MeleeSweep.crosses), for every weapon Rivet holds. One number per weapon, not per facing.

## The swing row's reach with the sweep (sweep_reach_m where set) plus the 0.45 m body.
const DRAWN_M: Dictionary[StringName, float] = {
	&"claw": 1.85, &"chainsaw": 2.1, &"electro_baton": 2.65, &"katana": 2.7, &"plasma_sword": 2.65
}


func after_each() -> void:
	MeleeSweep.on = MeleeHit.default_sweep()
	MeleeHit.plasma_wide = false
	RivetSwipe.enabled = true


func _swing(id: StringName) -> MeleeHit:
	var t: MeleeTable = MeleeTable.shipped() if id == MeleeTable.CLAW else MeleeTable.weapon(id)
	assert_true(t.errors.is_empty(), "%s loads" % id)
	return t.hits[0]


func test_the_body_is_the_hurt_radius_the_sweep_adds() -> void:
	var f: Fighter = Fighter.new()
	assert_almost_eq(RivetSwipeView.BODY_M, f.radius_m, 0.0001)


func test_the_crescent_is_the_hit_reach_plus_the_body_for_every_weapon() -> void:
	MeleeSweep.on = true
	for id: StringName in DRAWN_M:
		var h: MeleeHit = _swing(id)
		var r: float = RivetSwipeView.radius_m(h.reach_m)
		assert_almost_eq(r, h.reach_m + RivetSwipeView.BODY_M, 0.0001, "%s: reach + body" % id)
		assert_almost_eq(r, DRAWN_M[id], 0.0001, "%s: the drawn radius" % id)


func test_sweep_off_keeps_the_before_clamp() -> void:
	MeleeSweep.on = false
	assert_almost_eq(RivetSwipeView.radius_m(2.25), RivetSwipeView.REACH_MAX_M, 0.0001)
	assert_almost_eq(RivetSwipeView.radius_m(0.5), RivetSwipeView.ARM_MIN_M, 0.0001)


## n33 fight 02b: one blade on screen, the reach drawn as its sweep, not a second blade.
func _strike_rig(weapon: StringName) -> CutRig:
	var rig: CutRig = add_child_autofree(CutRig.new())
	rig.plan = RivetPlan.build()
	var card: Sprite2D = Sprite2D.new()
	rig.add_child(card)
	rig.head_card = card
	card.set_meta(RivetFrames.ON, "x.png")
	rig.gun_out = true
	rig.set_meta(RivetFrames.WEAPON, weapon)
	rig.clips.strike_t = 0.05
	rig.clips.strike_ph = Vector3(0.1, 0.05, 0.1)
	return rig


## n33 fight 02e: a thin crescent, not a filled fan: the outer edge on its radius, the width at
## most 30 % of it (greatest at the lead), tapering to a point at the trailing end.
func test_the_band_is_a_thin_crescent_tapering_to_the_trail() -> void:
	var r: float = 2.7 * SimConst.PX_PER_M
	var band: PackedVector2Array = RivetSwipeTip.crescent(Vector2.ZERO, r, -0.6, 0.4, r)
	var n: int = RivetSwipeView.STEPS + 1
	var c: int = RivetSwipeView.CAP
	assert_eq(band.size(), n * 2 - 1 + c, "the trailing end is one point")
	assert_lte(RivetSwipeTip.THIN, 0.3, "at most 30 % of the radius")
	for s: int in n:
		assert_almost_eq(band[s].length(), r, 0.01, "outer %d on the radius" % s)
	assert_almost_eq(band[0].angle(), -0.6, 0.0001, "the trailing point")
	assert_almost_eq(band[n - 1].angle(), 0.4, 0.0001, "the outer edge ends on the lead")
	var last_w: float = 0.0
	for s: int in n - 1:  # the inner edge from the trailing end (last) to the lead (first)
		var p: Vector2 = band[band.size() - 1 - s]
		var w: float = r - p.length()
		assert_gt(w, last_w, "inner %d: wider toward the lead" % s)
		assert_lte(w, r * 0.3 + 0.01, "inner %d: no sector toward the body" % s)
		last_w = w
	var cap: float = minf(RivetSwipeTip.THIN, RivetSwipeTip.LEN_K * 1.0)
	assert_almost_eq(last_w, r * cap, 0.01, "greatest at the lead, capped")
	var long: PackedVector2Array = RivetSwipeTip.crescent(Vector2.ZERO, r, -2.0, 2.0, r)
	assert_almost_eq(r - long[n + c].length(), r * RivetSwipeTip.THIN, 0.01, "a long arc: THIN")
	assert_lt(r - band[band.size() - 1].length(), r * 0.02, "about nothing at the trailing end")


func test_the_taper_grows_from_nothing_to_full() -> void:
	assert_almost_eq(RivetSwipeTip.width_at(0.0), 0.0, 0.0001)
	assert_almost_eq(RivetSwipeTip.width_at(1.0), 1.0, 0.0001)
	assert_lt(RivetSwipeTip.width_at(0.5), 0.5, "thin for most of the trail")
	assert_gt(RivetSwipeTip.width_at(0.5), 0.2, "not a hairline either")
	assert_almost_eq(RivetSwipeTip.width_at(2.0), 1.0, 0.0001, "clamped")


func test_the_band_keeps_a_narrower_asked_width() -> void:
	var r: float = 1.1 * SimConst.PX_PER_M
	var thin: PackedVector2Array = RivetSwipeTip.crescent(Vector2.ZERO, r, 0.0, 1.0, 0.1 * r)
	var n: int = RivetSwipeView.STEPS + 1 + RivetSwipeView.CAP
	assert_almost_eq(thin[n].length(), r * 0.9, 0.01, "the asked width under the cap")


func test_the_smear_draws_in_every_facing_of_a_strike() -> void:
	for w: StringName in [&"katana", &"chainsaw", &"electro_baton", &"plasma_sword", &""]:
		for o: int in 8:
			assert_true(RivetSwipeView.smears(_strike_rig(w), o), "%s %d" % [w, o])
	var idle: CutRig = _strike_rig(&"katana")
	idle.clips.strike_t = -1.0
	assert_false(RivetSwipeView.smears(idle, 0), "no strike, no smear")


func test_plasma_wide_keeps_its_own_fan() -> void:
	MeleeHit.plasma_wide = true
	for o: int in 8:
		var rig: CutRig = _strike_rig(&"plasma_sword")
		assert_eq(RivetSwipeView.smears(rig, o), RivetSwipe.needs_arc(rig, o), "plasma %d" % o)
	assert_true(RivetSwipeView.smears(_strike_rig(&"katana"), 0))
	MeleeHit.plasma_wide = false
	RivetSwipe.enabled = false
	assert_false(RivetSwipeView.smears(_strike_rig(&"katana"), 1), "--rivet-swipe=off: none")
	RivetSwipe.enabled = true


## n33 fight 02d/02e: the band rides the drawn blade: its outer edge just past the drawn tip (at
## most 0.3 m), the tip inside its width at the lead, the leading end rounded forward.
func test_the_band_rides_just_outside_the_drawn_tip_and_its_lead_is_round() -> void:
	var px: float = SimConst.PX_PER_M
	var tip_r: float = 1.5 * px
	var r: float = RivetSwipeTip.out_of_tip(tip_r)
	assert_gt(r, tip_r, "past the tip")
	assert_lte(r - tip_r, 0.3 * px, "never more than 0.3 m past the tip")
	var band: PackedVector2Array = RivetSwipeTip.crescent(Vector2.ZERO, r, -0.9, 0.3, r)
	var n: int = RivetSwipeView.STEPS + 1
	var c: int = RivetSwipeView.CAP
	assert_almost_eq(band[n + c].angle(), 0.3, 0.0001, "the inner lead on the blade's angle")
	assert_lt(band[n + c].length(), tip_r, "the tip inside the band: no gap to the blade")
	assert_gt(band[n + c].length(), tip_r * 0.7, "thin: not reaching in to his body")
	for i: int in c:
		var p: Vector2 = band[n + i]
		assert_gt(p.angle(), 0.3, "cap %d ahead of the lead, along the travel" % i)
		assert_between(p.length(), band[n + c].length(), r, "cap %d between the edges" % i)


func test_the_trail_runs_back_toward_the_wind_up_tip() -> void:
	assert_almost_eq(RivetSwipeTip.trail_of(0.0, -2.0, -0.7, 1.2), -1.9, 0.0001, "the sim span")
	assert_almost_eq(RivetSwipeTip.trail_of(0.0, -1.0, -0.7, 1.2), -1.0, 0.0001, "never past it")
	assert_almost_eq(RivetSwipeTip.trail_of(0.5, NAN, -0.7, 1.2), -1.4, 0.0001, "no wind-up seen")
	var across: float = -3.0 - (TAU - 6.0)
	assert_almost_eq(RivetSwipeTip.trail_of(-3.0, 3.0, 0.0, 1.0), across, 0.0001, "across +-PI")
	assert_almost_eq(RivetSwipeTip.trail_of(3.0, -3.0, 0.0, 1.0), 2.0, 0.0001, "across, far side")


func test_the_tip_is_the_drawn_cells_through_the_card() -> void:
	var card: Sprite2D = add_child_autofree(Sprite2D.new())
	card.centered = false
	var img: Image = Image.create_empty(3784, 256, false, Image.FORMAT_RGBA8)
	card.texture = ImageTexture.create_from_image(img)
	card.hframes = 8
	card.frame = 5
	card.offset = Vector2(-236.5, -250.0)
	card.position = Vector2(100.0, 50.0)
	card.scale = Vector2(0.5, 0.5)
	card.set_meta(RivetFrames.ON, RivetStrips.DIR + "p70/rivet_eq_katana.png")
	var want: Vector2 = Vector2(100.0, 50.0) + (card.offset + Vector2(432.0, 161.0)) * 0.5
	assert_almost_eq(RivetSwipeTip.tip_of(card), want, Vector2(0.01, 0.01), "cell 5's tip")
	card.flip_h = true
	want = Vector2(100.0, 50.0) + (card.offset + Vector2(473.0 - 432.0, 161.0)) * 0.5
	assert_almost_eq(RivetSwipeTip.tip_of(card), want, Vector2(0.01, 0.01), "mirrored")
	assert_false(RivetSwipeTip.winding(card))
	card.frame = 6
	card.set_meta(RivetFrames.ON, RivetStrips.DIR + "p70/rivet_eq_katana_windup.png")
	assert_true(RivetSwipeTip.winding(card))
	assert_false(RivetSwipeTip.tip_of(card).is_finite(), "no cell 6 on the wind-up strip")
	card.set_meta(RivetFrames.ON, RivetStrips.DIR + "p70/rivet_eq_chainsaw.png")
	card.frame = 0
	assert_false(RivetSwipeTip.tip_of(card).is_finite(), "no table: the sim curve stands")


## n33 fight 04e-c: the band's arc centre is the blade's height above his feet (the held blade's
## ShotLift.GUN_H_M) in the view's own space, so the arc passes through the drawn blade.
func test_the_band_is_centred_at_the_blade_height() -> void:
	ViewMode.select("tilt70")
	var rig: Node2D = add_child_autofree(Node2D.new())
	rig.position = Vector2(300.0, 200.0)
	var view: Node2D = Node2D.new()
	rig.add_child(view)
	view.position = Vector2(12.0, -40.0)
	view.rotation = 0.7
	var root: Vector2 = RivetSwipeView.band_root(view, rig)
	var lift: Vector2 = ShotLift.up_m() * SimConst.PX_PER_M
	assert_almost_eq(
		view.to_global(root), rig.global_position + lift, Vector2(0.01, 0.01), "the blade's height"
	)
	var feet: Vector2 = view.to_local(rig.global_position)
	assert_almost_eq(
		root.distance_to(feet), lift.length(), 0.01, "lifted by gun height, not at the feet"
	)
	assert_gt(lift.length(), 1.0, "the tilt view really lifts")
	assert_gt(root.distance_to(feet), 1.0)
	ViewMode.select("top")
