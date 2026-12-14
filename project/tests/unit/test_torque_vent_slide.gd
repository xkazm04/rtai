extends GutTest
## n40 duel: in his vent Torque backs out of his steam; pinned at the floor's edge he staggers
## back and round, to the middle's side first, instead of standing flat (TorqueVentWalk.slide).

const FLOOR: Rect2 = Rect2(0.0, 0.0, 20.0, 20.0)


func after_each() -> void:
	LaunchArgs.parse()


func _fight(flags: PackedStringArray) -> BossFight:
	LaunchArgs.parse(flags)
	var spec: BossSpec = BossSpec.shipped(&"torque")
	var rng: RngRegistry = RngRegistry.new(5)
	var f: BossFight = BossFight.new(spec, rng.stream(spec.rng), Vector2(10.0, 19.0))
	f.moves.bind(f, rng)
	f.brain = BossBrain.enrol(f, rng.stream(spec.rng))
	f.start()
	f.brain.feed(f, Vector2(10.0, 17.0))
	f.track.walk.observe(f, null, FLOOR)
	return f


func test_room_straight_back_is_taken_as_it_is() -> void:
	var f: BossFight = _fight(["--duel-stack=on", "--duel-n40=on"])
	f.body.pos = Vector2(10.0, 10.0)
	var back: Vector2 = Vector2(0.0, 0.1)
	assert_eq(TorqueVentWalk.slide(f, back), back)


func test_at_the_edge_he_bends_toward_the_middle() -> void:
	var f: BossFight = _fight(["--duel-stack=on", "--duel-n40=on"])
	f.body.pos = Vector2(6.0, FLOOR.end.y - f.body.radius_m - 0.01)
	var step: Vector2 = TorqueVentWalk.slide(f, Vector2(0.0, 0.1))
	assert_ne(step, Vector2.ZERO, "room along the edge")
	assert_gt(step.x, 0.0, "to the middle's side (x 10)")
	assert_true(f.track.walk.route().has_room(f.body.pos + step, f.body.radius_m))
	assert_almost_eq(step.length(), 0.1, 0.0001, "the same pace")


func test_a_corner_holds_him() -> void:
	var f: BossFight = _fight(["--duel-stack=on", "--duel-n40=on"])
	var r: float = f.body.radius_m
	f.body.pos = Vector2(r + 0.01, FLOOR.end.y - r - 0.01)
	assert_eq(TorqueVentWalk.slide(f, Vector2(-0.07, 0.07)), Vector2.ZERO)


func test_without_the_flag_the_vent_walk_is_main() -> void:
	var f: BossFight = _fight(["--duel-stack=on"])
	assert_false(DuelN40.on())
	f.body.pos = Vector2(6.0, FLOOR.end.y - f.body.radius_m - 0.01)
	var m: TorqueMoves = f.moves as TorqueMoves
	m.heat.state = TorqueHeat.State.VENT
	f.dazed = 30
	f.brain.seen.rel = Vector2(0.0, -2.0)
	f.brain.seen.dist = 2.0
	var before: Vector2 = f.body.pos
	assert_true(TorqueVentWalk.step(m, f))
	assert_almost_eq(f.body.pos.y - before.y, TorqueVentWalk.MPS * SimClock.TICK_DT, 0.0001)
	assert_eq(f.body.pos.x, before.x, "straight back, as on main")
