extends GutTest


func _pilot() -> DodgePilot:
	var p: DodgePilot = DodgePilot.new()
	p.target = Vector2(5, 0)
	p.aim = Vector2(-1, 0)
	return p


func test_walks_in_then_stands() -> void:
	var p: DodgePilot = _pilot()
	assert_eq(p.plan(Vector2.ZERO), Vector2.RIGHT)
	assert_eq(p.plan(Vector2(4, 0)), Vector2.ZERO)


func test_dodge_waits_for_the_react_window() -> void:
	var p: DodgePilot = _pilot()
	p.swing_left = DodgePilot.REACT_TICKS + 1
	assert_eq(p.plan(Vector2(4, 0)), Vector2.ZERO)
	assert_eq(p.dodges, 0)


func test_dodge_goes_sideways_for_dodge_ticks_then_back_in() -> void:
	var p: DodgePilot = _pilot()
	p.swing_left = DodgePilot.REACT_TICKS
	var first: Vector2 = p.plan(Vector2(4, 0))
	assert_almost_eq(absf(first.y), 1.0, 0.001)
	assert_almost_eq(first.x, 0.0, 0.001)
	p.swing_left = 0
	for i: int in DodgePilot.DODGE_TICKS - 1:
		assert_eq(p.plan(Vector2(4, 0)), first)
	assert_eq(p.dodges, 1)
	assert_eq(p.plan(Vector2(4, 3)).x > 0.0, true)
