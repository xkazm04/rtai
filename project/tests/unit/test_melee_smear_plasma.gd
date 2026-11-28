extends GutTest
## The wide plasma cut sweeps the hit sector with a short inked band about Rivet's pivot.

var _was: bool = MeleeHit.plasma_wide


func after_each() -> void:
	MeleeHit.plasma_wide = _was


func _cut(wide: bool, weapon: StringName, degs: Array[float]) -> MeleeSmearView:
	MeleeHit.plasma_wide = wide
	var v: MeleeSmearView = MeleeSmearView.new()
	add_child_autofree(v)
	v._n7 = 0
	v.tint = MeleeSmearView.tint_of(weapon)
	for d: float in degs:
		v.feed(Vector2.ZERO, deg_to_rad(d), 40.0, true)
	return v


func _sweep() -> Array[float]:
	var out: Array[float] = []
	for i: int in 11:
		out.append(-101.0 + 20.2 * i)  # the wide cut, -101 to +101
	return out


func _span(v: MeleeSmearView) -> float:
	var fan: PackedFloat32Array = v.fan()
	return rad_to_deg(absf(fan[-1] - fan[0]))


func test_flag_on_plasma_keeps_only_the_trailing_150_degrees() -> void:
	var v: MeleeSmearView = _cut(true, &"plasma_sword", _sweep())
	assert_true(v.plasma())
	assert_almost_eq(_span(v), 150.0, 0.01)
	assert_almost_eq(rad_to_deg(v.fan()[-1]), 101.0, 0.01)


func test_plasma_fades_from_last_motion_including_the_held_follow_pose() -> void:
	var v: MeleeSmearView = _cut(true, &"plasma_sword", _sweep())
	for f: int in range(1, 4):
		v.feed(Vector2.ZERO, deg_to_rad(101.0), 40.0, f == 1)
		assert_almost_eq(v.fade(), 1.0 - float(f) / 3.0, 0.001)
	assert_eq(v.steps(), 0)
	for f: int in 3:
		v.feed(Vector2.ZERO, 0.0, 40.0, false)
	assert_eq(v.steps(), 0)


func test_band_is_thinner_than_a_quarter_blade_and_tapers_to_the_tail() -> void:
	var v: MeleeSmearView = _cut(true, &"plasma_sword", [0.0, 25.0])
	for blade: float in [40.0, 80.0]:
		v.feed(Vector2.ZERO, 0.7, blade, true)
		for age: float in [0.0, 0.5, 1.0]:
			var band: PackedVector2Array = PlasmaCrescent.band(v._grip, v._len, 0.2, 0.4, age)
			var width: float = band[0].distance_to(band[3])
			assert_almost_eq(width / blade, lerpf(0.18, 0.06, age), 0.001)
			assert_lt(width + MeleeSmearView.EDGE_PX * 0.5, blade * 0.25)
			assert_almost_eq((band[0] - v._grip).length(), blade, 0.01)
			assert_almost_eq((band[1] - v._grip).angle(), 0.4, 0.001)


func _rig_view(rig: CutRig) -> RivetHeldView:
	var held: RivetHeldView = add_child_autofree(RivetHeldView.new())
	held.set_process(false)
	held.rigs = add_child_autofree(CharacterRigs.new())
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	held.rigs.setup(World.build_context(bus, data, 7))
	held.rigs._by_actor[held.rivet_id] = rig
	return held


func test_drawn_endpoints_follow_the_moving_pivot_in_all_eight_facings() -> void:
	MeleeHit.plasma_wide = true
	var rig: CutRig = add_child_autofree(CutRig.new())
	var held: RivetHeldView = _rig_view(rig)
	var v: MeleeSmearView = MeleeSmearView.new()
	held.add_child(v)
	v.tint = MeleeSmearView.tint_of(RivetSwipe.PLASMA)
	held._sweep_arc = deg_to_rad(101.0)
	for o: int in 8:
		v.clear()
		rig.face_to = o * PI / 4.0
		rig.position = Vector2(120.0 + 5.0 * o, -92.0)
		var grip: Vector2 = rig.position + RivetSwipe.CLAW_AT[o]
		v.feed(grip, rig.face_to + 0.8, 50.0, true)
		var start: float = v.fan()[0]
		rig.position += Vector2(2.0, -1.0)
		v.feed(grip, rig.face_to - held._sweep_arc, 50.0, true)
		var end: float = v.fan()[-1]
		var band: PackedVector2Array = PlasmaCrescent.band(v._grip, v._len, start, end, 0.0)
		var at: Vector2 = grip
		assert_almost_eq(
			angle_difference(rig.face_to, at.angle_to_point(v.to_global(band[0]))),
			held._sweep_arc,
			0.001
		)
		assert_almost_eq(
			angle_difference(rig.face_to, at.angle_to_point(v.to_global(band[1]))),
			-held._sweep_arc,
			0.001
		)
		assert_almost_eq(v.to_global(v._grip), grip, Vector2.ONE * 0.01)


func test_flag_off_and_other_blades_keep_the_old_fan() -> void:
	for c: Array in [[false, &"plasma_sword"], [true, &"katana"], [true, &"electro_baton"]]:
		var wide: bool = c[0]
		var weapon: StringName = c[1]
		var v: MeleeSmearView = _cut(wide, weapon, _sweep())
		assert_false(v.plasma(), str(c))
		assert_eq(v.steps(), MeleeSmearView.KEEP, str(c))
		assert_almost_eq(_span(v), 60.6, 0.01, str(c))
	assert_eq(MeleeSmearView.KEEP, 4)
	assert_eq(MeleeSmearView.LINGER, 4)
	assert_almost_eq(MeleeSmearView.MAX_SPAN, deg_to_rad(150.0), 0.0001)


func _ops(fade_frames: int) -> Array[Dictionary]:
	var v: MeleeSmearView = _cut(true, &"plasma_sword", _sweep())
	for f: int in fade_frames:
		v.feed(Vector2.ZERO, deg_to_rad(101.0), 40.0, f == 0)
	return v.plasma_ops(v.fan())


func _col(op: Dictionary, key: String) -> Color:
	var c: Color = op[key]
	return c


func test_ink_rim_is_on_the_outer_edge_and_as_strong_as_the_fill_head() -> void:
	var ops: Array[Dictionary] = _ops(0)
	assert_gt(ops.size(), 20)
	var head: Dictionary = ops[-1]
	var band: PackedVector2Array = head["band"]
	assert_eq(band.size(), 4)
	var rim: Color = head["rim"]
	assert_eq(Color(rim, 1.0), Ink.INK)
	assert_almost_eq(rim.a, MeleeSmearView.BOLD_RIM_A, 0.02)
	assert_eq(MeleeSmearView.EDGE_PX, 2.0)
	assert_almost_eq(band[0].length(), 40.0, 0.01)  # the rim edge is the tip path


func test_fill_is_amber_and_tapers_to_a_tenth_at_the_tail() -> void:
	var ops: Array[Dictionary] = _ops(0)
	var head: Color = ops[-1]["fill"]
	var tail: Color = ops[0]["fill"]
	assert_eq(Color(head, 1.0), Color(MeleeSmearView.PLASMA_AMBER, 1.0))
	assert_almost_eq(head.a / MeleeSmearView.PLASMA_AMBER.a, 1.0, 0.03)
	assert_almost_eq(tail.a / MeleeSmearView.PLASMA_AMBER.a, MeleeSmearView.PLASMA_TAIL_A, 0.02)
	assert_eq(MeleeSmearView.PLASMA_TAIL_A, 0.1)
	var mid: Color = ops[ops.size() / 2]["fill"]
	assert_lt(mid.a, head.a)
	assert_gt(mid.a, tail.a)
	var rim_tail: Color = ops[0]["rim"]
	assert_almost_eq(rim_tail.a / MeleeSmearView.BOLD_RIM_A, MeleeSmearView.PLASMA_TAIL_A, 0.02)


func test_fill_and_rim_fade_with_the_linger_frames() -> void:
	var full: Color = _ops(0)[-1]["fill"]
	var rim_full: Color = _ops(0)[-1]["rim"]
	var held: Array[Dictionary] = _ops(2)
	assert_almost_eq(_col(held[-1], "fill").a, full.a / 3.0, 0.005)
	assert_almost_eq(_col(held[-1], "rim").a, rim_full.a / 3.0, 0.005)


func test_chords_are_at_most_six_degrees_and_chain_without_gaps() -> void:
	var ops: Array[Dictionary] = _ops(0)
	for i: int in range(1, ops.size()):
		var a: PackedVector2Array = ops[i - 1]["band"]
		var b: PackedVector2Array = ops[i]["band"]
		assert_lt(absf(angle_difference(a[0].angle(), a[1].angle())), deg_to_rad(6.0) + 0.001)
		assert_almost_eq(a[1], b[0], Vector2.ONE * 0.01)
