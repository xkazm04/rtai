extends GutTest
## n35 types T3: the spark a typed hit draws on a robot (ping when resisted, bite when effective).

var arena: CombatArena
var squad: ArenaSquad
var sparks: TypeSparks


func before_each() -> void:
	DamageResist.mode = &"on"
	var rng: RandomNumberGenerator = RngRegistry.new(5).stream(&"combat")
	arena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad
	arena.tick = 50
	arena.rivet.pos = Vector2(-3, 0)
	arena.hit_at = Vector2(50, 50)  # far from every foe: the body fallback
	sparks = TypeSparks.attach(arena)
	sparks.enabled = true


func after_each() -> void:
	DamageResist.mode = &""


func _foe(kind: StringName) -> Fighter:
	var f: Fighter = squad.spawn_member(arena, Vector2.ZERO, kind)
	f.pos = Vector2.ZERO
	f.brain_owned = true
	return f


func test_ping_bite_and_nothing() -> void:
	var sentry: Fighter = _foe(&"sentry_turret")
	var thug: Fighter = _foe(&"robot_thug")
	assert_eq(sparks.on_hit(sentry, &"pistol"), -1)
	assert_eq(sparks.on_hit(thug, &"chainsaw"), 1)
	assert_eq(sparks.marks.size(), 2)
	var m: Vector4 = sparks.marks[1]
	assert_almost_eq(m.x, -thug.radius_m * TypeSparks.BODY_K, 1e-5)
	assert_almost_eq(absf(m.z), PI, 1e-5)
	assert_eq(sparks.reads, [-1, 1] as Array[int])


func test_one_spark_per_gap_per_victim() -> void:
	var thug: Fighter = _foe(&"robot_thug")
	assert_eq(sparks.on_hit(thug, &"chainsaw"), 1)
	arena.tick += TypeSparks.GAP_TICKS - 1
	assert_eq(sparks.on_hit(thug, &"chainsaw"), 0)
	arena.tick += 1
	assert_eq(sparks.on_hit(thug, &"chainsaw"), 1)


func test_plain_off_and_humans_draw_nothing() -> void:
	var thug: Fighter = _foe(&"robot_thug")
	var cop: Fighter = _foe(&"patrol_cop")
	assert_eq(sparks.on_hit(thug, &"katana"), 0)
	assert_eq(sparks.on_hit(cop, &"chainsaw"), 0)
	assert_eq(sparks.on_hit(arena.rivet, &"chainsaw"), 0)
	DamageResist.mode = &"off"
	assert_eq(sparks.on_hit(thug, &"chainsaw"), 0)
	assert_true(sparks.marks.is_empty())


func test_the_arena_signals_reach_it() -> void:
	var thug: Fighter = _foe(&"robot_thug")
	arena.hit_dir = Vector2.RIGHT
	arena.damage(thug, 0.34, arena.rivet.id, &"chainsaw")
	assert_eq(sparks.marks.size(), 1)
	assert_true(thug.alive())


func test_draw_runs_on_a_canvas() -> void:
	var thug: Fighter = _foe(&"robot_thug")
	var sentry: Fighter = _foe(&"sentry_turret")
	assert_eq(sparks.on_hit(thug, &"chainsaw"), 1)
	assert_eq(sparks.on_hit(sentry, &"pistol"), -1)
	var node: Node2D = Node2D.new()
	var drawn: Array[int] = []
	@warning_ignore("return_value_discarded")
	node.draw.connect(
		func() -> void:
			sparks.draw(node, arena.tick + 2)
			drawn.append(1)
	)
	add_child_autofree(node)
	node.queue_redraw()
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(drawn.size(), 1)


func test_ping_geometry() -> void:
	var seg: Array[Vector2] = TypeSparks.ping_segments(Vector2(1, 2), 0.0, 0.0)
	var up: Vector2 = Vector2.from_angle(deg_to_rad(-55.0))
	assert_eq(seg.size(), 4)
	assert_almost_eq(seg[0], Vector2(1, 2), Vector2.ONE * 1e-5)
	assert_almost_eq(seg[1], Vector2(1, 2) + up * 0.4 * 0.35, Vector2.ONE * 1e-5)
	var late: Array[Vector2] = TypeSparks.ping_segments(Vector2.ZERO, 0.0, 0.5)
	var down: Vector2 = Vector2.from_angle(deg_to_rad(55.0))
	assert_almost_eq(late[2], down * 0.2, Vector2.ONE * 1e-5)
	assert_almost_eq(late[3], down * 0.4, Vector2.ONE * 1e-5)  # min(1, 0.35 + 0.65)
	assert_almost_eq(TypeSparks.fade(0.5), 0.75, 1e-6)


func test_bite_geometry() -> void:
	var star: PackedVector2Array = TypeSparks.bite_star(Vector2(1, 0), 0.0, 0.0)
	assert_eq(star.size(), TypeSparks.RAYS * 2)
	assert_almost_eq(star[0], Vector2(1.5, 0.0), Vector2.ONE * 1e-5)
	var short: Vector2 = Vector2.from_angle(TAU / 14.0) * 0.5 * 0.42
	assert_almost_eq(star[1], Vector2(1, 0) + short, Vector2.ONE * 1e-5)
	var shrunk: PackedVector2Array = TypeSparks.bite_star(Vector2.ZERO, 0.0, 1.0)
	assert_almost_eq(shrunk[0].x, 0.5 * 0.55, 1e-5)
	var chips: Array[Vector2] = TypeSparks.bite_chips(Vector2.ZERO, 0.0, 0.0)
	assert_eq(chips.size(), 3)
	assert_almost_eq(chips[1], Vector2(1.0 * 0.45, 0.0), Vector2.ONE * 1e-5)
	assert_almost_eq(chips[0], Vector2.from_angle(deg_to_rad(-40.0)) * 0.45, Vector2.ONE * 1e-5)
	var flung: Array[Vector2] = TypeSparks.bite_chips(Vector2.ZERO, 0.0, 1.0)
	assert_almost_eq(
		flung[2], Vector2.from_angle(deg_to_rad(40.0)) * 1.0 * 1.35, Vector2.ONE * 1e-5
	)


func test_a_victim_on_rivet_and_disabled() -> void:
	assert_true(TypeSparks.attach(arena).enabled)  # no --feel=off in the test run
	var thug: Fighter = _foe(&"robot_thug")
	thug.pos = arena.rivet.pos
	thug.facing = Vector2.UP
	assert_eq(sparks.on_hit(thug, &"chainsaw"), 1)
	var m: Vector4 = sparks.marks[0]
	assert_almost_eq(
		Vector2(m.x, m.y),
		arena.rivet.pos + Vector2.UP * thug.radius_m * TypeSparks.BODY_K,
		Vector2.ONE * 1e-5
	)
	sparks.enabled = false
	assert_eq(sparks.on_hit(thug, &"chainsaw"), 0)


func test_progress_windows_and_the_keep_cap() -> void:
	var thug: Fighter = _foe(&"robot_thug")
	var sentry: Fighter = _foe(&"sentry_turret")
	assert_eq(sparks.on_hit(sentry, &"pistol"), -1)
	assert_eq(sparks.on_hit(thug, &"chainsaw"), 1)
	assert_eq(sparks.progress(0, 49), -1.0)
	assert_eq(sparks.progress(0, 50), 0.0)
	assert_almost_eq(sparks.progress(0, 56), 6.0 / 7.0, 1e-6)
	assert_eq(sparks.progress(0, 57), -1.0)
	assert_almost_eq(sparks.progress(1, 60), 10.0 / 11.0, 1e-6)
	assert_eq(sparks.progress(1, 61), -1.0)
	for i: int in TypeSparks.KEEP + 3:
		arena.tick += TypeSparks.GAP_TICKS
		assert_eq(sparks.on_hit(thug, &"chainsaw"), 1)
	assert_eq(sparks.marks.size(), TypeSparks.KEEP)
	assert_eq(sparks.reads.size(), TypeSparks.KEEP)
	assert_eq(int(sparks.marks[-1].w), arena.tick)


func test_a_near_contact_point_anchors_the_spark() -> void:
	var thug: Fighter = _foe(&"robot_thug")
	arena.hit_at = Vector2(0.4, 0.3)
	assert_eq(sparks.on_hit(thug, &"chainsaw"), 1)
	assert_almost_eq(
		Vector2(sparks.marks[0].x, sparks.marks[0].y), Vector2(0.4, 0.3), Vector2.ONE * 1e-5
	)
	arena.tick += TypeSparks.GAP_TICKS
	arena.hit_at = Vector2(thug.radius_m * TypeSparks.HIT_AT_RADII + 0.01, 0.0)
	assert_eq(sparks.on_hit(thug, &"chainsaw"), 1)
	assert_almost_eq(sparks.marks[1].x, -thug.radius_m * TypeSparks.BODY_K, 1e-5)
