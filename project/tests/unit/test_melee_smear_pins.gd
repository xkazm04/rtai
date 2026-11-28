extends GutTest
## Pins for the smear's drawn pieces: ink rim, taper, fade, chord chaining and the old fan.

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
		out.append(-101.0 + 20.2 * i)
	return out


func _span(v: MeleeSmearView) -> float:
	var fan: PackedFloat32Array = v.fan()
	return rad_to_deg(absf(fan[-1] - fan[0]))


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


func _steel() -> MeleeSmearView:
	var v: MeleeSmearView = _cut(false, &"katana", [0.0, 10.0, 20.0, 30.0])
	assert_eq(v.steps(), MeleeSmearView.KEEP)
	return v


func test_old_fan_lingers_four_frames_then_drops_one_angle_a_frame() -> void:
	var v: MeleeSmearView = _steel()
	for f: int in MeleeSmearView.LINGER:
		v.feed(Vector2.ZERO, 0.5, 40.0, false)
		assert_eq(v.steps(), MeleeSmearView.KEEP, "linger frame %d" % f)
	v.feed(Vector2.ZERO, 0.5, 40.0, false)
	assert_eq(v.steps(), MeleeSmearView.KEEP - 1)


func test_old_fan_fade_runs_over_linger_plus_keep_plus_one() -> void:
	var v: MeleeSmearView = _steel()
	assert_eq(v.fade(), 1.0)
	v.feed(Vector2.ZERO, 0.5, 40.0, false)
	assert_almost_eq(v.fade(), 8.0 / 9.0, 0.0001)


func test_clear_resets_the_fade_and_the_fan() -> void:
	var v: MeleeSmearView = _steel()
	v.feed(Vector2.ZERO, 0.5, 40.0, false)
	v.clear()
	assert_eq(v.steps(), 0)
	assert_eq(v.fade(), 1.0)


func test_a_plasma_cut_starts_fresh_after_a_non_plasma_feed() -> void:
	var v: MeleeSmearView = _cut(true, &"plasma_sword", [0.0, 10.0, 20.0])
	assert_eq(v.steps(), 3)
	v.tint = MeleeSmearView.STEEL
	v.feed(Vector2.ZERO, 0.0, 40.0, true)
	v.tint = MeleeSmearView.PLASMA_AMBER
	v.feed(Vector2.ZERO, 0.3, 40.0, true)
	assert_eq(v.steps(), 1)


func test_the_default_fan_clips_to_the_span_cap_and_n7_keeps_the_raw_list() -> void:
	var v: MeleeSmearView = _cut(false, &"katana", [0.0, 100.0, 200.0, 300.0])
	assert_almost_eq(_span(v), 150.0, 0.01)
	v._n7 = 1
	assert_eq(v.fan().size(), 4)
	assert_almost_eq(rad_to_deg(v.fan()[0]), 0.0, 0.01)
	assert_almost_eq(rad_to_deg(v.fan()[3]), 300.0, 0.01)
