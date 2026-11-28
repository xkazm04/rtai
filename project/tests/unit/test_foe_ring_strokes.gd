extends GutTest


func test_ring_strokes_are_ink_then_vermilion_core_at_the_scaled_centre() -> void:
	var centre: Vector2 = Vector2(3.0, -2.0)
	var strokes: Array[Dictionary] = FoeWalkerView.ring_strokes(centre, 4.5)
	assert_eq(strokes.size(), 2)
	var ink: Dictionary = strokes[0]
	var core: Dictionary = strokes[1]
	var ink_colour: Color = ink.colour
	var core_colour: Color = core.colour
	var ink_width: float = ink.width
	var core_width: float = core.width
	assert_eq(ink_colour, Ink.INK)
	assert_eq(core_colour, Ink.VERMILION)
	assert_eq(ink_width, 11.0)
	assert_eq(core_width, 7.0)
	assert_gt(ink_width, core_width)
	for s: Dictionary in strokes:
		var at: Vector2 = s.at
		var radius: float = s.radius
		assert_eq(at, Ink.px(centre))
		assert_almost_eq(radius, 4.5 * Ink.PX_PER_M, 0.0001)
