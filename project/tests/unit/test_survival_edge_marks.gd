extends GutTest


func test_bearings_follow_the_projected_origin_on_each_border() -> void:
	var screen: Rect2 = Rect2(10, 20, 200, 100)
	var origin: Vector2 = Vector2(90, 60)
	for direction: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN, Vector2.ONE]:
		var tip: Vector2 = SurvivalEdgeMarks.border_point(screen, origin, origin + direction * 300)
		assert_true(origin.direction_to(tip).is_equal_approx(direction.normalized()))
		var margin: Vector2 = (tip - screen.position).min(screen.end - tip)
		assert_almost_eq(minf(margin.x, margin.y), 10.0, 0.001)
	assert_eq(SurvivalEdgeMarks.border_point(screen, origin, origin), origin)


func test_opacity_fades_across_the_actual_view_edge() -> void:
	var screen: Rect2 = Rect2(0, 0, 400, 200)
	for x: float in [-30.0, 0.0, 400.0, 420.0]:
		assert_eq(SurvivalEdgeMarks.opacity(screen, Vector2(x, 100)), 1.0)
	assert_eq(SurvivalEdgeMarks.opacity(screen, Vector2(14, 100)), 0.5)
	assert_eq(SurvivalEdgeMarks.opacity(screen, Vector2(160, 186)), 0.5)
	assert_eq(SurvivalEdgeMarks.opacity(screen, Vector2(30, 100)), 0.0)


func test_approaching_and_aimed_threats_only() -> void:
	var foe: Fighter = Fighter.new()
	foe.pos = Vector2(12, 0)
	var agent: EnemyAgent = EnemyAgent.new()
	agent.arch = EnemyRoster.Archetype.new()
	agent.arch.weapon = EnemyRoster.Weapon.new()
	agent.vel = Vector2.LEFT
	assert_true(SurvivalEdgeMarks.threatens(foe, agent, Vector2.ZERO))
	agent.vel = Vector2.RIGHT
	assert_false(SurvivalEdgeMarks.threatens(foe, agent, Vector2.ZERO))
	agent.vel = Vector2.ZERO
	foe.tell_left = 3
	agent.aim = Vector2.LEFT
	assert_true(SurvivalEdgeMarks.threatens(foe, agent, Vector2.ZERO))
	agent.aim = Vector2.RIGHT
	assert_false(SurvivalEdgeMarks.threatens(foe, agent, Vector2.ZERO))
	foe.tell_left = 0
	agent.state = EnemyAgent.State.ENGAGE
	agent.sees = true
	foe.facing = Vector2.LEFT
	assert_true(SurvivalEdgeMarks.threatens(foe, agent, Vector2.ZERO))
	agent.arch.weapon.melee = true
	assert_false(SurvivalEdgeMarks.threatens(foe, agent, Vector2.ZERO))
	foe.hp = 0.0
	agent.vel = Vector2.LEFT
	assert_false(SurvivalEdgeMarks.threatens(foe, agent, Vector2.ZERO))
