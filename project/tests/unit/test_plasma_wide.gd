extends GutTest
## n32 melee 02b (the owner's "draw a wider sweep and hit that"): with --plasma-wide the plasma
## sword's crescent is drawn over its strike cell and the hit clamps to the crescent's range
## (`sweep_arc_wide_deg`); off, the baked cell's arc (`sweep_arc_deg`) and needs_arc are unchanged.

var _was_sweep: bool = MeleeHit.sweep


func after_each() -> void:
	RivetSwipe.plasma_wide = false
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
	RivetSwipe.plasma_wide = wide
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
	RivetSwipe.plasma_wide = true
	for o: int in [0, 2, 4]:
		assert_true(RivetSwipe.needs_arc(_rig(&"plasma_sword"), o), "plasma %d" % o)
		for w: StringName in [&"katana", &"chainsaw", &"electro_baton"]:
			RivetSwipe.plasma_wide = false
			var off: bool = RivetSwipe.needs_arc(_rig(w), o)
			RivetSwipe.plasma_wide = true
			assert_eq(RivetSwipe.needs_arc(_rig(w), o), off, "%s %d" % [w, o])
