extends GutTest
## n39 rivet round 4 (--rivet-feel): a guard and a deflect with a blade out keep the blade: the
## held part sits in the guard pose's pincer (RivetGuardProp).

var _view: ViewMode


func before_each() -> void:
	_view = ViewMode.shared()
	ViewMode.select("combo")
	LaunchArgs.parse(["--rivet-feel=on"])


func after_each() -> void:
	ViewMode._shared = _view
	LaunchArgs.parse()


func _rig(art: String, phase: PlayerGuardPose.Phase, octant: int) -> CutRig:
	ViewMode.shared().art = art
	var rig: CutRig = autofree(CutRig.new())
	rig.head_card = add_child_autofree(Sprite2D.new())
	rig.head_card.global_position = Vector2(300, 200)
	PlayerGuardPose.apply(rig.head_card, art, phase, octant)
	return rig


func _pose(rig: CutRig) -> Sprite2D:
	return rig.head_card.get_node(PlayerGuardPose.CHILD)


func test_the_rows_that_hold_a_weapon() -> void:
	var rig: CutRig = _rig("p70", PlayerGuardPose.Phase.HELD, 2)
	assert_eq(RivetGuardProp.row_of(_pose(rig)), &"held")
	PlayerGuardPose.apply(rig.head_card, "p70", PlayerGuardPose.Phase.LOW, 2)
	assert_eq(RivetGuardProp.row_of(_pose(rig)), &"low")
	PlayerGuardPose.apply(rig.head_card, "p70", PlayerGuardPose.Phase.STAGGER, 2)
	assert_eq(RivetGuardProp.row_of(_pose(rig)), &"", "a broken guard holds nothing")
	PlayerGuardPose.apply(rig.head_card, "p70", PlayerGuardPose.Phase.DEFLECT, 2)
	assert_eq(RivetGuardProp.row_of(_pose(rig)), &"deflect")
	PlayerGuardPose.apply(rig.head_card, "p70", PlayerGuardPose.Phase.HIT, 2)
	assert_eq(RivetGuardProp.row_of(_pose(rig)), &"")
	PlayerGuardPose.apply(rig.head_card, "p70", PlayerGuardPose.Phase.REST, 2)
	assert_eq(RivetGuardProp.row_of(_pose(rig)), &"", "no pose")


func test_the_blade_sits_in_the_pincer_raised_and_mirrors_with_the_cell() -> void:
	for art: String in ["p70", "p55"]:
		var rig: CutRig = _rig(art, PlayerGuardPose.Phase.HELD, 2)
		var pose: Sprite2D = _pose(rig)
		var blade: Sprite2D = add_child_autofree(Sprite2D.new())
		RivetGuardProp.place(rig, blade)
		var xy: PackedInt32Array = RivetGuardProp.PINCER[art][&"held"]
		var at: Vector2 = pose.global_transform * (pose.offset + Vector2(xy[0], xy[1]))
		assert_almost_eq(blade.global_position, at, Vector2.ONE * 0.01, art)
		assert_true(blade.visible)
		assert_lt(sin(blade.global_rotation), -0.9, art + ": raised")
		assert_gt(RigDepthSort.eff_z(blade), RigDepthSort.eff_z(pose), "drawn over the pose")
		PlayerGuardPose.apply(rig.head_card, art, PlayerGuardPose.Phase.HELD, 3)  # 3/4, mirrored
		RivetGuardProp.follow(pose)
		var cell_w: float = pose.texture.get_width() / float(pose.hframes)
		var flip: Vector2 = pose.global_transform * (pose.offset + Vector2(cell_w - xy[2], xy[3]))
		assert_almost_eq(blade.global_position, flip, Vector2.ONE * 0.01, art + " mirrored")


func test_off_the_guard_the_part_gets_back_its_own_look_and_hides() -> void:
	var rig: CutRig = _rig("p70", PlayerGuardPose.Phase.HELD, 2)
	var blade: Sprite2D = add_child_autofree(Sprite2D.new())
	var rim: Sprite2D = Sprite2D.new()
	rim.name = "Rim0"
	blade.add_child(rim)
	blade.z_index = 3
	RivetGuardProp.place(rig, blade)
	assert_false(rim.visible, "no paper rim in the pincer")
	assert_eq(blade.self_modulate, RivetGuardProp.TINT)
	PlayerGuardPose.apply(rig.head_card, "p70", PlayerGuardPose.Phase.REST, 2)
	RivetGuardProp.follow(_pose(rig))
	assert_false(blade.visible, "the pose went down: the card draws the blade again")
	assert_eq(blade.z_index, 3)
	assert_true(rim.visible)
	assert_eq(blade.self_modulate, Color.WHITE)


func test_with_the_flag_off_nothing_moves() -> void:
	LaunchArgs.parse([])
	var rig: CutRig = _rig("p70", PlayerGuardPose.Phase.HELD, 2)
	var blade: Sprite2D = add_child_autofree(Sprite2D.new())
	blade.visible = false
	RivetGuardProp.place(rig, blade)
	assert_false(blade.visible)
	assert_false(RivetGuardProp.shows(rig))


func test_a_blade_is_a_weapon_with_a_drawn_wind_up() -> void:
	ViewMode.shared().art = "p70"
	var rig: CutRig = autofree(CutRig.new())
	rig.gun_out = true
	for w: String in ["katana", "chainsaw", "electro_baton", "plasma_sword"]:
		rig.set_meta(RivetFrames.WEAPON, w)
		assert_true(RivetGuardProp.blade_out(rig), w)
	rig.set_meta(RivetFrames.WEAPON, "pistol")
	assert_false(RivetGuardProp.blade_out(rig), "a gun keeps the base")
	rig.set_meta(RivetFrames.WEAPON, "katana")
	rig.gun_out = false
	assert_false(RivetGuardProp.blade_out(rig), "nothing in hand")


func test_a_claw_strike_still_drawn_keeps_the_gun_stowed() -> void:
	var rig: CutRig = autofree(CutRig.new())
	rig.clips.strike_t = 0.3  # a finisher's cut ended the sim's swing; his drawn swing runs on
	assert_true(RivetGuardProp.claw_clip(rig, false))
	assert_false(RivetGuardProp.claw_clip(rig, true), "a blade's swing is the blade's")
	rig.clips.strike_t = -1.0
	assert_false(RivetGuardProp.claw_clip(rig, false), "the clip is over: the gun comes back")
	rig.clips.strike_t = 0.3
	LaunchArgs.parse([])
	assert_false(RivetGuardProp.claw_clip(rig, false), "flag off: the base")
