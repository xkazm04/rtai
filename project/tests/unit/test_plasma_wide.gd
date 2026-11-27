extends GutTest
## n32 melee 02b (the owner's "draw a wider sweep and hit that"): with --plasma-wide the plasma
## sword's crescent is drawn over its strike cell and the hit clamps to the crescent's range
## (`sweep_arc_wide_deg`); off, the baked cell's arc (`sweep_arc_deg`) and needs_arc are unchanged.

## n32 melee 02e: from the cut on the plasma body is the bladeless claw strike grid, the held
## blade is not hidden (RivetHeldView swings it), no crescent; flag off and other blades unchanged.
const EQ: String = RivetStrips.DIR + "p70/rivet_eq_"

var _was_sweep: bool = MeleeHit.sweep


func after_each() -> void:
	MeleeHit.plasma_wide = false
	MeleeHit.sweep = _was_sweep


func _rig(weapon: StringName) -> CutRig:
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


func _arc(wide: bool) -> Vector2:
	MeleeHit.plasma_wide = wide
	MeleeHit.sweep = true
	return MeleeTable.weapon(&"plasma_sword").hits[0].sweep_arc


func test_flag_off_keeps_the_baked_arc_and_no_crescent() -> void:
	var a: Vector2 = _arc(false)
	assert_almost_eq(a.x, deg_to_rad(-48.0), 0.0001)
	assert_almost_eq(a.y, deg_to_rad(41.0), 0.0001)
	for o: int in 8:
		assert_false(RivetSwipe.needs_arc(_rig(&"plasma_sword"), o) and o in [0, 2, 4])


func test_flag_on_uses_the_wide_range_and_covers_a_dummy_at_80() -> void:
	var a: Vector2 = _arc(true)
	assert_almost_eq(a.x, deg_to_rad(-101.0), 0.0001)
	assert_almost_eq(a.y, deg_to_rad(101.0), 0.0001)
	var d: float = deg_to_rad(80.0)
	assert_true(a.x <= -d and a.y >= d)


func test_flag_on_needs_arc_for_plasma_only() -> void:
	MeleeHit.plasma_wide = true
	for o: int in [0, 2, 4]:
		assert_true(RivetSwipe.needs_arc(_rig(&"plasma_sword"), o), "plasma %d" % o)
		for w: StringName in [&"katana", &"chainsaw", &"electro_baton"]:
			MeleeHit.plasma_wide = false
			var off: bool = RivetSwipe.needs_arc(_rig(w), o)
			MeleeHit.plasma_wide = true
			assert_eq(RivetSwipe.needs_arc(_rig(w), o), off, "%s %d" % [w, o])


func _cut_rig(weapon: StringName) -> CutRig:
	var rig: CutRig = _rig(weapon)
	rig.clips.strike_t = 0.08  # past MeleeSwing.cut_start (0.067), still in the wind-up (0.1)
	return rig


func test_flag_on_plasma_cut_shows_the_bladeless_strike_grid() -> void:
	MeleeHit.plasma_wide = true
	var grid: String = RivetStrips.DIR + "p70/" + RivetStrike.STRIP
	assert_true(RivetStrips.has_file(grid))
	for tail: String in [".png", "_left.png"]:
		var path: String = EQ + "plasma_sword" + tail
		assert_eq(
			RivetWindup.path_or(_cut_rig(&"plasma_sword"), "p70", &"plasma_sword", path), grid
		)
	var early: CutRig = _rig(&"plasma_sword")  # before the cut: the drawn wind-up cell stays
	var eq: String = EQ + "plasma_sword.png"
	assert_eq(
		RivetWindup.path_or(early, "p70", &"plasma_sword", eq), EQ + "plasma_sword_windup.png"
	)


func test_flag_on_plasma_strike_grid_keeps_the_held_blade_and_no_crescent() -> void:
	MeleeHit.plasma_wide = true
	var rig: CutRig = _cut_rig(&"plasma_sword")
	rig.head_card.set_meta(RivetFrames.ON, RivetStrips.DIR + "p70/" + RivetStrike.STRIP)
	rig.head_card.hframes = RivetStrike.COLS
	rig.head_card.vframes = RivetStrike.ROWS
	assert_true(RivetSwipe.plasma_held(rig, &"plasma_sword"))
	assert_false(RivetStrips.hides_held(rig))
	rig.face_to = 0.4
	assert_almost_eq(RivetSwipe.held_line(rig, 1.5), 0.4, 0.0001)  # the hit's sweep about the aim
	MeleeHit.plasma_wide = false
	assert_almost_eq(RivetSwipe.held_line(rig, 1.5), 1.5, 0.0001)
	MeleeHit.plasma_wide = true
	for o: int in 8:
		assert_false(RivetSwipe.needs_arc(rig, o), "no crescent %d" % o)


func test_flag_off_and_other_blades_keep_their_strips() -> void:
	for w: StringName in [&"plasma_sword", &"katana", &"chainsaw", &"electro_baton"]:
		for tail: String in [".png", "_left.png"]:
			var path: String = EQ + String(w) + tail
			MeleeHit.plasma_wide = false
			var off: String = RivetWindup.path_or(_cut_rig(w), "p70", w, path)
			assert_false(RivetSwipe.plasma_held(_cut_rig(w), w))
			MeleeHit.plasma_wide = true
			var on: String = RivetWindup.path_or(_cut_rig(w), "p70", w, path)
			if w != &"plasma_sword":
				assert_eq(on, off, "%s%s" % [w, tail])
				assert_false(RivetSwipe.plasma_held(_cut_rig(w), w))
			else:
				assert_ne(off, on)


func test_smear_tint_is_amber_only_for_plasma_with_the_flag() -> void:
	MeleeHit.plasma_wide = false
	assert_eq(MeleeSmearView.tint_of(&"plasma_sword"), MeleeSmearView.HOT)
	MeleeHit.plasma_wide = true
	assert_eq(MeleeSmearView.tint_of(&"plasma_sword"), MeleeSmearView.PLASMA_AMBER)
	assert_eq(MeleeSmearView.tint_of(&"katana"), MeleeSmearView.STEEL)
