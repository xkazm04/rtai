extends GutTest
## n45 (--yard-shut-n45): the edge of a boss's floor holds Rivet, the yard's upper wall is whole,
## no boss gets through a high wall, and the hut in the pit is not there.

const RIVET_R: float = 0.4


func _props() -> Array[ArenaStation.Prop]:
	return YardShut.props_for(ArenaStations.shipped().by_id("pit").props)


func _boxes(props: Array[ArenaStation.Prop]) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for p: ArenaStation.Prop in props:
		if p.kind == "wall_high":
			out.append(Rect2(p.at - p.size * 0.5, p.size))
	return out


func _yard(boxes: Array[Rect2] = []) -> YardShut:
	var hook: BossHook = BossHook.new()
	hook.bounds = ArenaPlan.shipped().area("pit").rect
	var spec: BossSpec = BossSpec.shipped(&"servo")
	hook.fight = BossFight.new(spec, RngRegistry.new(4).stream(spec.rng), hook.bounds.get_center())
	var walls: ArenaWalls = ArenaWalls.new()
	for b: Rect2 in boxes:
		walls.boxes.append(b)
		walls.kinds.append("wall_high")
	return YardShut.new(hook, walls)


func test_the_edge_holds_a_step_on_every_side() -> void:
	var y: YardShut = _yard()
	var c: Vector2 = y.edge.get_center()
	for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT] as Array[Vector2]:
		var p: Vector2 = c
		for i: int in 400:
			p = y.inside(p + way * 0.25, RIVET_R)
		assert_true(y.edge.grow(-RIVET_R + 0.001).has_point(p), "held going %s" % way)
	assert_eq(y.inside(c, RIVET_R), c, "nothing happens to him inside")


func test_far_outside_he_is_walked_in_not_moved_at_once() -> void:
	var y: YardShut = _yard()
	var out: Vector2 = Vector2(y.edge.end.x + 6.0, y.edge.get_center().y)
	assert_almost_eq(y.inside(out, RIVET_R).distance_to(out), YardShut.EASE_M, 0.001)


func test_the_upper_wall_has_no_gap() -> void:
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes = _boxes(_props())
	var rect: Rect2 = ArenaPlan.shipped().area("pit").rect
	var x: float = rect.position.x + 0.1
	while x < rect.end.x:
		assert_true(walls.blocks(Vector2(x, 9.0), Vector2(x, 5.0)), "shut at x %.1f" % x)
		x += 0.5


func test_no_wall_is_left_inside_the_yard() -> void:
	var inner: Rect2 = ArenaPlan.shipped().area("pit").rect.grow(-2.0)
	for b: Rect2 in _boxes(_props()):
		assert_false(b.intersects(inner), "%s stands in the yard" % b)


## Servo, seed 4, ticks 1672 to 1673: the last steps of a swipe aimed into the hut.
func test_a_wide_boss_does_not_lunge_through_a_door() -> void:
	var hut: Array[Rect2] = [Rect2(25.0, 23.8, 2.0, 0.4), Rect2(29.0, 23.8, 2.0, 0.4)]
	var y: YardShut = _yard(hut)
	var before: Vector2 = Vector2(28.0, 22.55)
	var lunge: Vector2 = Vector2(28.0, 24.6)
	assert_false(y.high.blocks(before, lunge), "no wall is crossed: that is why it went through")
	assert_lt(y.kept(before, lunge, 1.6).y, 23.8, "he stays outside")
	assert_gt(y.kept(before, lunge, 0.5).y, 24.4, "a narrow one goes in")


func test_a_long_step_of_a_flight_ends_at_the_wall() -> void:
	var y: YardShut = _yard([Rect2(20.0, 20.0, 8.0, 0.4)] as Array[Rect2])
	var at: Vector2 = y.kept(Vector2(24.0, 18.2), Vector2(24.0, 22.4), 1.6)
	assert_lt(at.y, 20.0, "on his own side")
	var clear: Vector2 = Vector2(24.0, 14.0)
	assert_eq(y.kept(Vector2(22.0, 14.0), clear, 1.6), clear, "a free step is his own")


func test_the_switch_off_changes_nothing() -> void:
	if LaunchArgs.on(YardShut.FLAG):
		pass_test("the night is on")
		return
	var options: ArenaArgs = ArenaArgs.new()
	options.values["--boss"] = "servo"
	var stage: ArenaStage = ArenaStage.new(ArenaPlan.shipped(), ArenaStations.shipped(), options)
	assert_eq(stage.stations.by_id("pit").props.size(), 20)
	assert_null(YardShut.enrol(stage))
