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
	assert_almost_eq(m.x, -thug.radius_m * 0.8, 1e-5)  # the near side, toward Rivet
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
