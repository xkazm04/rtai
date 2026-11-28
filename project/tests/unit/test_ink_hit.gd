extends GutTest
## The contact tick presses the line. The flash keeps its own window and restores the card.

var _rig: CutRig
var _card: Sprite2D
var _view_px: float = PartMaterials.view_px


func before_each() -> void:
	InkHit.reset()
	PartMaterials.view_px = InkHit.REF_VIEW_PX  # the ring's own view (64 px/m)
	_rig = CutRig.new()
	_card = Sprite2D.new()
	_card.hframes = 5
	_card.vframes = 8
	_rig.head_card = _card


func after_each() -> void:
	InkHit.reset()
	PartMaterials.view_px = _view_px
	_card.free()
	_rig.free()


func test_every_class_has_a_line_and_a_window() -> void:
	for cls: StringName in [&"light", &"medium", &"heavy", &"blast", &"melee"]:
		var row: Vector2i = InkHit.row_of(cls)
		assert_gt(row.x, 0, "%s draws a heavier line" % cls)
		assert_gt(row.y, 0, "%s has a window" % cls)
	assert_gt(InkHit.row_of(&"blast").x, InkHit.row_of(&"light").x, "a blast presses harder")


func test_the_ring_is_drawn_on_plus_zero_only() -> void:
	InkHit.hit(_rig, &"light", 10)
	InkHit.step(9)
	assert_null(_card.material)
	_rig.set("_tint", true)
	InkHit.hit(_rig, &"light", 10)
	for age: int in [0, 0, 1, 2, 3]:
		InkHit.step(10 + age)
		var m: ShaderMaterial = _card.material as ShaderMaterial
		assert_eq(_param(m, "hit_edge"), 1.0 if age == 0 else 0.0)
		assert_eq(_param(m, "flash"), InkHit.FLASH_LIFT, "flash lasts through +3")
	InkHit.step(14)
	assert_null(_card.material)


func test_the_struck_card_wears_the_line_then_gets_its_own_back() -> void:
	var own: ShaderMaterial = ShaderMaterial.new()
	_card.material = own
	InkHit.hit(_rig, &"heavy", 100)
	InkHit.step(100)
	assert_ne(_card.material, own, "the line material while struck")
	var edge: float = (_card.material as ShaderMaterial).get_shader_parameter("hit_edge")
	assert_gt(edge, 0.0)
	var cells: Vector2 = (_card.material as ShaderMaterial).get_shader_parameter("cells")
	assert_eq(cells, Vector2(5, 8), "the ring stays inside the card's own frame")
	InkHit.step(100 + InkHit.row_of(&"heavy").y)
	assert_eq(_card.material, own, "its own material back")
	assert_eq(InkHit.live(), 0)


func test_a_raw_card_goes_back_to_no_material() -> void:
	_card.material = null
	InkHit.hit(_rig, &"light", 10)
	InkHit.step(10)
	assert_not_null(_card.material)
	InkHit.step(10 + InkHit.row_of(&"light").y)
	assert_null(_card.material)


func test_a_class_with_no_line_dresses_nothing() -> void:
	InkHit.hit(_rig, &"no_such_class", 10)
	InkHit.step(10)
	assert_null(_card.material)
	assert_eq(InkHit.live(), 0)


func test_one_shared_material_per_level_and_grid() -> void:
	assert_same(InkHit.material(3, Vector2i(5, 8)), InkHit.material(3, Vector2i(5, 8)))
	assert_ne(InkHit.material(3, Vector2i(5, 8)), InkHit.material(3, Vector2i(5, 1)))


func test_the_warm_draws_the_line_material_once_behind_the_load() -> void:
	var parent: Node2D = Node2D.new()
	add_child_autofree(parent)
	InkHit.warm(parent)
	assert_eq(parent.get_child_count(), 1)
	var s: Sprite2D = parent.get_child(0) as Sprite2D
	assert_same(
		s.material, InkHit.material(1), "the line's own material, so its shader compiles now"
	)
	assert_lt(s.modulate.a, 0.05, "and nobody sees it")


func test_levels_and_px_follow_the_table_exactly() -> void:
	assert_eq(
		InkHit.row_of(&"light"), Vector2i(2, 4), "1 px over 4 ticks: level 2 at 0.5 px a level"
	)
	assert_eq(InkHit.row_of(&"blast").x, 5, "2.5 px")
	assert_eq(InkHit.px_of(2), 1.0)
	assert_eq(InkHit.px_of(99), InkHit.px_of(InkHit.MAX_LEVEL), "capped")
	assert_eq(InkHit.px_of(-3), 0.0)


func test_a_restored_card_keeps_no_trace_and_reset_forgets_the_pulses() -> void:
	InkHit.hit(_rig, &"light", 10)
	InkHit.step(10)
	assert_true(_card.has_meta(InkHit.META))
	InkHit.step(14)
	assert_false(_card.has_meta(InkHit.META), "no leftover meta")
	InkHit.hit(_rig, &"light", 20)
	assert_eq(InkHit.live(), 1)
	InkHit.reset()
	assert_eq(InkHit.live(), 0)
	assert_eq(InkHit.row_of(&"light").x, 2, "the table re-reads after a reset")


func test_no_pulse_for_a_missing_rig() -> void:
	InkHit.hit(null, &"blast", 10)
	assert_eq(InkHit.live(), 0)


func test_the_warm_needs_a_parent_in_the_tree_and_cleans_up() -> void:
	InkHit.warm(null)
	var loose: Node2D = Node2D.new()
	InkHit.warm(loose)
	assert_eq(loose.get_child_count(), 0, "not in the tree: nothing")
	loose.free()
	var parent: Node2D = Node2D.new()
	add_child_autofree(parent)
	InkHit.warm(parent)
	assert_eq(parent.get_child_count(), 1)
	await wait_seconds(0.3)
	assert_eq(parent.get_child_count(), 0, "the warm sprite is gone after its tenth of a second")


func test_the_press_scales_with_the_view_and_64_px_per_m_keeps_the_table() -> void:
	assert_eq(InkHit.at_view(2, InkHit.REF_VIEW_PX), 2, "64 px/m: light as written")
	assert_eq(InkHit.at_view(5, InkHit.REF_VIEW_PX), 5, "64 px/m: blast as written")
	assert_eq(InkHit.at_view(4, 0.1), 2, "32 px/m: heavy at half")
	assert_eq(InkHit.at_view(2, 0.1), 1, "32 px/m: light at half")
	assert_eq(InkHit.at_view(5, 0.1), 3, "32 px/m: blast 2.5 levels rounds up")
	assert_eq(InkHit.at_view(1, 0.01), 1, "a hit always presses")
	assert_eq(InkHit.at_view(0, 0.2), 0, "no line stays no line")
	assert_eq(InkHit.at_view(3, -1.0), 3, "an unknown view keeps the level")
	assert_eq(InkHit.at_view(6, 0.8), InkHit.MAX_LEVEL, "capped")


func test_a_hit_at_32_px_per_m_flashes_and_at_64_presses_the_line() -> void:
	PartMaterials.view_px = 0.1
	InkHit.hit(_rig, &"heavy", 10)
	InkHit.step(10)
	var at_32: float = (_card.material as ShaderMaterial).get_shader_parameter("hit_edge")
	assert_eq(_param(_card.material as ShaderMaterial, "flash"), InkHit.FLASH_LIFT, "32: lit")
	InkHit.step(10 + InkHit.row_of(&"heavy").y)
	assert_null(_card.material, "its own material back after the flash")
	InkHit.reset()
	PartMaterials.view_px = 0.2
	InkHit.hit(_rig, &"heavy", 10)
	InkHit.step(10)
	var at_64: float = (_card.material as ShaderMaterial).get_shader_parameter("hit_edge")
	assert_eq(at_64, 2.0, "heavy: 2 px at 64 px/m, today's look")
	assert_eq(_param(_card.material as ShaderMaterial, "flash"), 0.0, "64: the line alone")
	assert_eq(at_32, 0.0, "32 px/m: no ink ring (it inked a black halo), the flash instead")
	assert_true(InkHit.lifts(0.1))
	assert_false(InkHit.lifts(InkHit.REF_VIEW_PX * InkHit.RING_FROM), "48 px/m presses")
	assert_false(InkHit.lifts(0.2))
	assert_false(InkHit.lifts(-1.0), "an unknown view presses as before")


func test_the_flash_lifts_the_real_drawing_and_never_draws_a_line() -> void:
	var lit: ShaderMaterial = InkHit.flash_material()
	assert_same(lit, InkHit.flash_material(), "one shared flash material")
	assert_eq(_param(lit, "hit_edge"), 0.0, "the flash alone: no ring")
	assert_eq(_param(lit, "flash"), InkHit.FLASH_LIFT)
	assert_gt(InkHit.FLASH_LIFT, 0.3, "it reads as a flash")
	assert_lt(InkHit.FLASH_LIFT, 0.9, "and the drawing stays under it")
	assert_eq(_param(InkHit.material(2, Vector2i(5, 8)), "flash"), 0.0)
	assert_ne(InkHit.material(2, Vector2i(5, 8), true), InkHit.material(2, Vector2i(5, 8)))


func test_tint_and_line_can_end_independently() -> void:
	InkHit.hit(_rig, &"heavy", 10)
	_rig.set("_tint", true)
	InkHit.step(10)
	var m: ShaderMaterial = _card.material as ShaderMaterial
	assert_eq(_param(m, "flash"), InkHit.FLASH_LIFT, "lit while tinted")
	assert_gt(_param(m, "hit_edge"), 0.0, "with its line")
	_rig.set("_tint", false)
	InkHit.step(11)
	m = _card.material as ShaderMaterial
	assert_eq(_param(m, "flash"), 0.0, "the tint ended")
	assert_eq(_param(m, "hit_edge"), 0.0, "the opening tick ended")


func _param(m: ShaderMaterial, key: String) -> float:
	var v: float = m.get_shader_parameter(key)
	return v
