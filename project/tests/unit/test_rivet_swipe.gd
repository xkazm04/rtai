extends GutTest
## n11 hero (the owner's "melee attack follows always only one direction"): a strike only draws its
## one baked cell where that art points the aim's way; elsewhere the game's arc goes along the aim.


func after_each() -> void:
	RivetSwipe.enabled = true


func _rig(o: int, weapon: StringName) -> CutRig:
	var rig: CutRig = add_child_autofree(CutRig.new())
	rig.plan = RivetPlan.build()
	for n: StringName in [&"head", &"body"]:
		var node: Node2D = Node2D.new()
		rig.add_child(node)
		rig.set(n, node)
	var card: Sprite2D = Sprite2D.new()
	rig.head.add_child(card)
	rig.head_card = card
	rig.head.rotation = o * PI * 0.25
	rig.face_to = o * PI * 0.25
	rig.gun_out = weapon != &""
	rig.aiming = weapon != &""
	rig.set_meta(RivetFrames.WEAPON, weapon)
	rig.clips.strike_t = 0.05
	rig.clips.strike_ph = Vector3(0.1, 0.05, 0.1)
	return rig


func test_the_claw_cell_is_only_for_the_octants_it_is_drawn_for() -> void:
	for o: int in 8:
		var cell: Vector2i = RivetFrames.cell_of(_rig(o, &""), RivetFrames.BASE_CELLS)
		var want: int = RivetFrames.Cell.CLAW if o in [1, 2, 3] else RivetFrames.BASE_OCT[o]
		assert_eq(cell.x, want, "octant %d" % o)


func test_a_blade_draws_its_strike_cell_along_the_side_and_camera_only() -> void:
	for o: int in 8:
		var rig: CutRig = _rig(o, &"katana")
		var cell: Vector2i = RivetFrames.cell_of(rig, RivetFrames.EQ_CELLS)
		if o in [0, 2, 4]:
			assert_true(
				cell.x in [RivetFrames.Eq.FIRE_SIDE, RivetFrames.Eq.FIRE_CAM], "octant %d fires" % o
			)
		else:
			assert_false(
				cell.x in [RivetFrames.Eq.FIRE_SIDE, RivetFrames.Eq.FIRE_CAM], "octant %d faces" % o
			)


func test_off_is_the_old_single_cell_everywhere() -> void:
	RivetSwipe.enabled = false
	for o: int in 8:
		var cell: Vector2i = RivetFrames.cell_of(_rig(o, &""), RivetFrames.BASE_CELLS)
		assert_eq(cell.x, RivetFrames.Cell.CLAW, "octant %d" % o)


func test_an_arc_is_only_asked_for_where_no_cell_shows_one() -> void:
	var rig: CutRig = _rig(6, &"")
	assert_false(RivetSwipe.needs_arc(rig, 6), "no drawn card yet")
	var away: CutRig = _rig(6, &"")
	away.head_card.set_meta(RivetFrames.ON, "res://x.png")
	assert_true(RivetSwipe.needs_arc(away, 6))
	assert_false(RivetSwipe.needs_arc(away, 2), "toward: the cell draws its own")
	away.clips.strike_t = -1.0
	assert_false(RivetSwipe.needs_arc(away, 6), "no strike")


## n34 chores C4 (mutate survivors): the held blade's side flips with the combo's last hit, and the
## glow line's width curve is flat to 0.9 then narrows to GLOW_TIP_K.
func test_the_held_sweep_takes_its_side_from_the_combos_last_hit() -> void:
	var pilot: StagePilot = StagePilot.new(PlayerActions.new(false))
	pilot.melee = PlayerMelee.new(MeleeTable.weapon(&"katana"))
	var clips: RigClips = RigClips.new()
	clips.strike_t = 0.02
	clips.strike_ph = Vector3(0.1, 0.05, 0.1)
	var arc: float = 1.0
	pilot.melee.combo.last_index = 1
	var odd: float = RivetSwipe.held_sweep(pilot, clips, arc)
	assert_almost_eq(odd, MeleeSwing.angle(clips.strike_t, clips.strike_ph, 1.0, arc, &""), 0.0001)
	pilot.melee.combo.last_index = 2
	var even: float = RivetSwipe.held_sweep(pilot, clips, arc)
	assert_almost_eq(
		even, MeleeSwing.angle(clips.strike_t, clips.strike_ph, -1.0, arc, &""), 0.0001
	)
	assert_ne(odd, even, "the two sides swing opposite ways")


func test_the_glow_line_is_flat_then_narrows_at_the_tip() -> void:
	var line: Line2D = autofree(RivetSwipe.glow_line(Color.WHITE, 6.0))
	var c: Curve = line.width_curve
	assert_eq(c.point_count, 3)
	assert_almost_eq(c.sample(0.0), 1.0, 0.0001)
	assert_almost_eq(c.sample(0.9), 1.0, 0.0001, "full width to 0.9")
	assert_almost_eq(c.sample(1.0), RivetSwipe.GLOW_TIP_K, 0.0001, "narrow at the tip")
	assert_lt(c.sample(0.95), 1.0)
	assert_gt(c.sample(0.95), RivetSwipe.GLOW_TIP_K)
