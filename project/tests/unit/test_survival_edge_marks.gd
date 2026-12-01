extends GutTest


class Recorder:
	extends SurvivalEdgeMarks
	var tips: Array[Vector2] = []
	var heavy: Array[bool] = []

	func _arrow(tip: Vector2, _dir: Vector2, _alpha: float, boss: bool) -> void:
		tips.append(tip)
		heavy.append(boss)


func test_draw_marks_assigned_offscreen_threats_and_weights_the_boss() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	var yard: SurvivalYard = SurvivalYard.create(bus, data, GauntletRun.new(), null)
	var marks: Recorder = Recorder.new()
	marks.arena = yard.stage.arena
	marks.floor_view = Node2D.new()
	var viewport: SubViewport = SubViewport.new()
	viewport.size = Vector2i(400, 200)
	add_child(viewport)
	viewport.add_child(marks.floor_view)
	viewport.add_child(marks)
	var screen: Rect2 = marks.get_viewport_rect()
	marks.floor_view.position = screen.get_center()
	for id: StringName in [&"war_machine", &"patrol_cop", &"riot_cop", &"contractor"]:
		var foe: Fighter = marks.arena.squad_ai.spawn_member(marks.arena, Vector2.ZERO, id)
		foe.pos = Vector2.RIGHT * 100.0 if id == &"war_machine" else Vector2.LEFT * 100.0
		if id == &"riot_cop":
			foe.pos = Vector2.LEFT * 0.01
		if id != &"contractor":
			marks.arena.squad_ai.mind_for(foe).agent.vel = foe.pos.direction_to(Vector2.ZERO)
	marks._draw()
	assert_eq(marks.heavy, [true, false])
	assert_eq(marks.tips.size(), 2)
	if marks.tips.size() == 2:
		assert_eq(marks.tips[0], Vector2(screen.end.x - 10.0, screen.get_center().y))
		assert_eq(marks.tips[1], Vector2(screen.position.x + 10.0, screen.get_center().y))
	assert_eq(marks.arena.squad_ai.minds.size(), 3)
	viewport.free()
	yard.close()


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
	var shifted: Rect2 = Rect2(40, 20, 400, 200)
	assert_eq(SurvivalEdgeMarks.opacity(shifted, Vector2(54, 100)), 0.5)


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
