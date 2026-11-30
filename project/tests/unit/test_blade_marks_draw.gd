extends GutTest
## n34 chores C4: BladeMarks' drawn geometry, read through a DrawRecorder (headless draws nothing,
## so these pin the strokes' ends, widths, alphas and order from the shipped melee_marks.json rows).

const AT: Vector2 = Vector2(2.0, -1.0)
const BLOW: float = 0.7


func _row(id: StringName) -> BladeMarks:
	var bus: EventBus = autofree(EventBus.new())
	var reg: RngRegistry = RngRegistry.new(3)
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), bus, reg.stream(&"combat"))
	return ClawMarks.attach(arena).blades[id]


func _drawn(b: BladeMarks, age: int, human: bool) -> DrawRecorder:
	var rec: DrawRecorder = DrawRecorder.new()
	b.draw_to(rec, AT, BLOW, age, human)
	return rec


func _across(b: BladeMarks) -> Vector2:
	return Vector2.from_angle(BLOW + PI * 0.5 + b.tilt)


func _same(a: Color, b: Color) -> bool:
	return a.to_html(false) == b.to_html(false)


func test_cut_is_an_ink_line_under_a_cream_core_along_the_tilted_tangent() -> void:
	var b: BladeMarks = _row(&"katana")
	var lines: Array[DrawRecorder.Op] = _drawn(b, 0, false).of_kind(&"line")
	assert_eq(lines.size(), 2, "ink edge, then cream core; no beads off a human")
	var p0: Vector2 = Ink.px(AT - _across(b) * b.cut_m * 0.5)
	var p1: Vector2 = Ink.px(AT + _across(b) * b.cut_m * 0.5)
	for op: DrawRecorder.Op in lines:
		assert_almost_eq(op.from.distance_to(p0), 0.0, 0.001)
		assert_almost_eq(op.to.distance_to(p1), 0.0, 0.001)
		assert_true(op.aa)
	assert_true(_same(lines[0].color, Ink.INK))
	assert_true(_same(lines[1].color, Ink.CREAM))
	assert_almost_eq(lines[0].width, b.edge_px, 0.001)
	assert_almost_eq(lines[1].width, b.core_px, 0.001)
	assert_almost_eq(lines[0].color.a, 1.0, 0.001)


func test_cut_thins_and_fades_with_age() -> void:
	var b: BladeMarks = _row(&"katana")
	var age: int = b.flash_ticks / 2
	var t: float = float(age) / float(b.flash_ticks)
	var lines: Array[DrawRecorder.Op] = _drawn(b, age, false).of_kind(&"line")
	assert_almost_eq(lines[0].width, b.edge_px * (1.0 - 0.4 * t), 0.001)
	assert_almost_eq(lines[1].width, b.core_px * (1.0 - 0.4 * t), 0.001)
	assert_almost_eq(lines[0].color.a, 1.0 - t * t, 0.001)
	assert_almost_eq(lines[1].color.a, 1.0 - t * t, 0.001)


func test_a_human_cut_wells_up_five_red_beads_along_the_line() -> void:
	var b: BladeMarks = _row(&"katana")
	var age: int = 3
	var t: float = float(age) / float(b.flash_ticks)
	var beads: Array[DrawRecorder.Op] = _drawn(b, age, true).of_kind(&"circle")
	assert_eq(beads.size(), BladeMarks.BEADS)
	var below: Vector2 = Vector2.from_angle(BLOW) * 0.03
	var grow: float = minf(t * 3.0, 1.0)
	for i: int in BladeMarks.BEADS:
		var k: float = (float(i) / float(BladeMarks.BEADS - 1) - 0.5) * b.blood_m
		var want: Vector2 = Ink.px(AT + below + _across(b) * k)
		assert_almost_eq(beads[i].at.distance_to(want), 0.0, 0.001, "bead %d" % i)
		var radius: float = (1.2 + 1.3 * grow) * (0.7 + 0.3 * float((i * 7) % 3))
		assert_almost_eq(beads[i].radius, radius, 0.001, "bead %d size" % i)
		assert_almost_eq(beads[i].color.a, 1.0 - t * t * t, 0.001)
		assert_true(_same(beads[i].color, KillMarkArt.BLOOD))


func test_beads_stop_growing_after_a_third_of_the_life() -> void:
	var late: Array[DrawRecorder.Op] = _drawn(_row(&"katana"), 12, true).of_kind(&"circle")
	assert_almost_eq(late[2].radius, 2.5 * 1.3, 0.001, "grow is capped at 1")


func test_the_plasma_cut_draws_no_beads() -> void:
	assert_eq(_drawn(_row(&"plasma_sword"), 0, true).of_kind(&"circle").size(), 0)


func test_sear_is_an_ember_rim_a_char_line_and_an_ember_core_while_hot() -> void:
	var b: BladeMarks = _row(&"plasma_sword")
	var lines: Array[DrawRecorder.Op] = _drawn(b, 0, true).of_kind(&"line")
	assert_eq(lines.size(), 3, "rim, char, core")
	assert_true(lines[0].aa and lines[1].aa and lines[2].aa, "every sear stroke is antialiased")
	assert_almost_eq(lines[0].width, b.edge_px + BladeMarks.SEAR_RIM_PX * 2.0, 0.001)
	assert_eq(lines[0].color.to_html(), KillHoleFx.EMBER.to_html())
	assert_almost_eq(lines[1].width, b.edge_px, 0.001)
	assert_true(_same(lines[1].color, PlasmaScorchView.CHAR))
	assert_almost_eq(lines[2].width, b.core_px, 0.001)
	assert_eq(lines[2].color.to_html(), KillHoleFx.EMBER.to_html())


func test_sear_drops_its_rim_then_its_core_as_it_cools() -> void:
	var b: BladeMarks = _row(&"plasma_sword")
	var after_rim: int = ceili(BladeMarks.SEAR_RIM_T * float(b.flash_ticks)) + 1
	assert_eq(_drawn(b, after_rim, true).of_kind(&"line").size(), 2, "no rim past SEAR_RIM_T")
	var cold: int = ceili(BladeMarks.SEAR_COOL_T * float(b.flash_ticks)) + 1
	var lines: Array[DrawRecorder.Op] = _drawn(b, cold, true).of_kind(&"line")
	assert_eq(lines.size(), 1, "only the char line once the core is gone")
	var t: float = float(cold) / float(b.flash_ticks)
	assert_almost_eq(lines[0].color.a, 1.0 - t * t * t, 0.001)


func test_a_thin_core_keeps_one_pixel() -> void:
	var b: BladeMarks = _row(&"plasma_sword")
	var age: int = int(BladeMarks.SEAR_COOL_T * float(b.flash_ticks)) - 1
	var t: float = float(age) / float(b.flash_ticks)
	var core: DrawRecorder.Op = _drawn(b, age, true).of_kind(&"line").back()
	var want: float = maxf(b.core_px * BladeMarks.sear_core_k(t), 1.0)
	assert_almost_eq(core.width, want, 0.001)


func test_the_bite_is_a_jagged_seven_point_kerf_behind_the_contact() -> void:
	var b: BladeMarks = _row(&"chainsaw")
	var age: int = 4
	var cuts: Array[DrawRecorder.Op] = _drawn(b, age, true).of_kind(&"polyline")
	assert_eq(cuts.size(), 2, "ink edge then cream core")
	var pts: PackedVector2Array = cuts[0].points
	assert_eq(pts.size(), BladeMarks.TEETH)
	var along: Vector2 = Vector2.from_angle(BLOW)
	var bite: Vector2 = AT - along * BladeMarks.BITE_M
	for i: int in BladeMarks.TEETH:
		var k: float = float(i) / float(BladeMarks.TEETH - 1) - 0.5
		var jag: float = 0.04 * (1.0 if (i + age / 3) % 2 == 0 else -1.0)
		var want: Vector2 = Ink.px(bite + _across(b) * k * b.cut_m + along * jag)
		assert_almost_eq(pts[i].distance_to(want), 0.0, 0.001, "tooth %d" % i)
	var a: float = 1.0 - 0.6 * float(age) / float(b.flash_ticks)
	assert_almost_eq(cuts[0].color.a, a, 0.001)
	assert_almost_eq(cuts[0].width, b.edge_px, 0.001)
	assert_almost_eq(cuts[1].width, b.core_px, 0.001)


func test_the_bite_burst_chatters_for_the_grind_then_stops() -> void:
	var b: BladeMarks = _row(&"chainsaw")
	var grind: int = int(float(b.flash_ticks) * BladeMarks.GRIND_FRAC)
	var in_grind: Array[DrawRecorder.Op] = _drawn(b, grind, true).of_kind(&"custom")
	assert_eq(in_grind.size(), 1)
	assert_eq(in_grind[0].name, &"burst")
	assert_eq(_drawn(b, grind + 1, true).of_kind(&"custom").size(), 0, "kerf only after the grind")
	var args: Array = _drawn(b, 2, true).of_kind(&"custom")[0].args
	var chatter: float = float(2 % 4) / 4.0
	var k: float = BladeMarks.BITE_BURST_K if MeleeWound.saw_stagger() else 1.0
	var want_r: float = b.burst_m * k * Ink.PX_PER_M * (0.8 + 0.2 * chatter)
	var r: float = args[1]
	var turn: float = args[2]
	var spread: float = args[3]
	assert_almost_eq(r, want_r, 0.001)
	assert_almost_eq(turn, 2.0 * 0.9, 0.001)
	assert_almost_eq(spread, 0.3 * chatter, 0.001)


func test_a_baton_slab_flick_is_an_ink_zigzag_under_amber() -> void:
	var rec: DrawRecorder = DrawRecorder.new()
	BladeMarks.slab_to(rec, AT, BLOW, 0.5, true)
	var lines: Array[DrawRecorder.Op] = rec.of_kind(&"polyline")
	assert_eq(lines.size(), 2)
	var pts: PackedVector2Array = lines[0].points
	assert_eq(pts.size(), 6)
	var back: Vector2 = Vector2.from_angle(BLOW + PI)
	var reach: float = 0.3 + 0.4 * 0.5
	assert_almost_eq(pts[0].distance_to(Ink.px(AT)), 0.0, 0.001, "starts on the shield face")
	var side: Vector2 = back.orthogonal() * 0.1
	var sign_k: float = 1.0 if (5 + int(0.5 * 9.0)) % 2 == 0 else -1.0
	var tip: Vector2 = Ink.px(AT + back * reach + side * sign_k)
	assert_almost_eq(pts[5].distance_to(tip), 0.0, 0.001, "ends one reach back toward Rivet")
	assert_almost_eq(lines[0].width, 6.0 * 0.7, 0.001)
	assert_almost_eq(lines[1].width, 3.0 * 0.7, 0.001)
	assert_eq(lines[1].color.to_html(), KillHoleFx.EMBER.to_html())


func test_a_plasma_slab_spit_is_four_fanned_strokes_back_toward_rivet() -> void:
	var rec: DrawRecorder = DrawRecorder.new()
	BladeMarks.slab_to(rec, AT, BLOW, 0.5, false)
	var lines: Array[DrawRecorder.Op] = rec.of_kind(&"line")
	assert_eq(lines.size(), 8, "ink then ember for each of four rays")
	var back: Vector2 = Vector2.from_angle(BLOW + PI)
	for i: int in 4:
		var d: Vector2 = back.rotated(deg_to_rad(-45.0 + 30.0 * float(i)))
		var from: Vector2 = lines[i * 2].from
		var to: Vector2 = lines[i * 2].to
		assert_almost_eq(from.distance_to(Ink.px(AT + d * 0.5 * 0.45)), 0.0, 0.001)
		assert_almost_eq(to.distance_to(Ink.px(AT + d * 0.5)), 0.0, 0.001)
		assert_almost_eq(lines[i * 2].width, 6.0 * 0.7, 0.001)
		assert_almost_eq(lines[i * 2 + 1].width, 3.0 * 0.7, 0.001)
