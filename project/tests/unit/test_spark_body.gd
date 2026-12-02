extends GutTest
## n35 types2 Y1: a typed spark draws on the robot as drawn (the card's chest toward Rivet) and
## grows with the drawn figure; --spark-body=off keeps the n35 T3 contact point.


class FakeBody:
	extends SparkBody
	var at: Vector3 = Vector3(4.0, -1.5, 2.4)

	func locate(_h: Fighter, _rivet_at: Vector2) -> Vector3:
		return at

	func plate(_h: Fighter) -> Vector3:
		return at


var arena: CombatArena
var squad: ArenaSquad
var sparks: TypeSparks


func before_each() -> void:
	DamageResist.mode = &"on"
	SparkBody.mode = &"on"
	var rng: RandomNumberGenerator = RngRegistry.new(5).stream(&"combat")
	arena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad
	arena.tick = 50
	arena.rivet.pos = Vector2(-3, 0)
	arena.hit_at = Vector2(0.4, 0.3)
	sparks = TypeSparks.attach(arena)
	sparks.enabled = true
	sparks.body = FakeBody.new()


func after_each() -> void:
	DamageResist.mode = &""
	SparkBody.mode = &""


func _foe(kind: StringName) -> Fighter:
	var f: Fighter = squad.spawn_member(arena, Vector2.ZERO, kind)
	f.pos = Vector2.ZERO
	f.brain_owned = true
	return f


func test_anchor_is_the_chest_toward_rivet() -> void:
	var a: Vector3 = SparkBody.anchor(Vector2(10, 5), 2.0, Vector2(-3, 1))
	assert_almost_eq(a, Vector3(10.0 - 2.0 * 0.1, 5.0 - 2.0 * 0.55, 2.0), Vector3.ONE * 1e-6)
	var right: Vector3 = SparkBody.anchor(Vector2.ZERO, 3.0, Vector2(2, 0))
	assert_almost_eq(right.x, 3.0 * 0.1, 1e-6)
	var straight: Vector3 = SparkBody.anchor(Vector2(1, 1), 2.0, Vector2(0, -4))
	assert_almost_eq(straight, Vector3(1.0, 1.0 - 1.1, 2.0), Vector3.ONE * 1e-6)


func test_height_of_a_card_follows_its_scale() -> void:
	var card: Sprite2D = autofree(Sprite2D.new())
	card.offset = Vector2(-50, -160)
	card.scale = Vector2(0.5, 0.5)
	assert_almost_eq(SparkBody.height_of(card), 80.0 / SimConst.PX_PER_M * 0.85, 1e-5)
	card.position = Vector2(300, 200)  # the placement does not change the height
	assert_almost_eq(SparkBody.height_of(card), 80.0 / SimConst.PX_PER_M * 0.85, 1e-5)


func test_a_tall_gunner_cell_measures_the_figure_not_its_barrel_room() -> void:
	var card: Sprite2D = autofree(Sprite2D.new())
	card.texture = load("res://features/characters/art/view/p70/robot_gunner_hit.png")
	card.offset = Vector2(-112, -288)  # 320-texel cell, boot at 0.9
	card.scale = Vector2(0.5, 0.5)
	assert_almost_eq(SparkBody.height_of(card), 112.0 / SimConst.PX_PER_M * 0.85, 1e-5)


func test_card_of_finds_the_shown_card() -> void:
	var rig: CutRig = autofree(CutRig.new())
	assert_null(SparkBody.card_of(rig))
	var card: CastFarCard = autofree(CastFarCard.new())
	rig.set_meta(&"robot_thug_card", card)
	assert_eq(SparkBody.card_of(rig), card)
	card.visible = false
	assert_null(SparkBody.card_of(rig))


func test_no_robots_layer_locates_nothing() -> void:
	var b: SparkBody = SparkBody.new()
	assert_eq(b.locate(_foe(&"robot_thug"), Vector2.LEFT), Vector3.ZERO)


func test_a_bite_and_a_ping_draw_on_the_drawn_body() -> void:
	var thug: Fighter = _foe(&"robot_thug")
	var sentry: Fighter = _foe(&"sentry_turret")
	assert_eq(sparks.on_hit(thug, &"chainsaw"), 1)
	assert_eq(sparks.on_hit(sentry, &"pistol"), -1)
	assert_almost_eq(
		Vector2(sparks.marks[0].x, sparks.marks[0].y), Vector2(4.0, -1.5), Vector2.ONE * 1e-6
	)
	assert_almost_eq(sparks.sizes[0], 1.3 * 2.4 / 2.0, 1e-6)
	assert_almost_eq(sparks.sizes[1], 1.9 * 2.4 / 2.0, 1e-6)


func test_off_keeps_the_contact_point_and_size() -> void:
	SparkBody.mode = &"off"
	var thug: Fighter = _foe(&"robot_thug")
	assert_eq(sparks.on_hit(thug, &"chainsaw"), 1)
	assert_almost_eq(
		Vector2(sparks.marks[0].x, sparks.marks[0].y), Vector2(0.4, 0.3), Vector2.ONE * 1e-6
	)
	assert_eq(sparks.sizes[0], 1.0)


func test_nothing_drawn_falls_back_to_the_contact_point() -> void:
	(sparks.body as FakeBody).at = Vector3.ZERO
	var thug: Fighter = _foe(&"robot_thug")
	assert_eq(sparks.on_hit(thug, &"chainsaw"), 1)
	assert_almost_eq(sparks.marks[0].x, 0.4, 1e-6)
	assert_eq(sparks.sizes[0], 1.0)


func test_sized_geometry_and_the_keep_cap() -> void:
	var star: PackedVector2Array = TypeSparks.bite_star(Vector2.ZERO, 0.0, 0.0, 2.0)
	assert_almost_eq(star[0], Vector2(1.0, 0.0), Vector2.ONE * 1e-5)
	var seg: Array[Vector2] = TypeSparks.ping_segments(Vector2.ZERO, 0.0, 1.0, 1.5)
	assert_almost_eq(seg[1].length(), 0.4 * 1.5, 1e-5)
	var chips: Array[Vector2] = TypeSparks.bite_chips(Vector2.ZERO, 0.0, 0.0, 2.0)
	assert_almost_eq(chips[1], Vector2(0.9, 0.0), Vector2.ONE * 1e-5)
	var thug: Fighter = _foe(&"robot_thug")
	for i: int in TypeSparks.KEEP + 2:
		arena.tick += TypeSparks.GAP_TICKS
		assert_eq(sparks.on_hit(thug, &"chainsaw"), 1)
	assert_eq(sparks.sizes.size(), TypeSparks.KEEP)


func test_the_flag_defaults_on() -> void:
	SparkBody.mode = &""
	assert_true(SparkBody.on())  # no --spark-body in the test run


func test_locate_reads_the_robot_layer() -> void:
	var robots: ArenaRobotRigs = autofree(ArenaRobotRigs.new())
	var b: SparkBody = SparkBody.new()
	b._robots = robots
	var thug: Fighter = _foe(&"robot_thug")
	assert_eq(b.locate(thug, Vector2.ZERO), Vector3.ZERO)  # no rig yet
	var rig: CutRig = autofree(CutRig.new())
	rig.position = Vector2(96, 64)  # 3 m, 2 m: no card, the rig and RIG_HEIGHT_M
	robots._by_id[thug.id] = rig
	var bare: Vector3 = b.locate(thug, Vector2(10, 2))
	assert_almost_eq(bare, Vector3(3.0 + 0.2, 2.0 - 1.1, 2.0), Vector3.ONE * 1e-5)
	var card: CastFarCard = autofree(CastFarCard.new())
	card.position = Vector2(160, 96)  # 5 m, 3 m
	card.offset = Vector2(-40, -128)
	card.scale = Vector2(0.5, 0.5)
	rig.set_meta(&"robot_thug_card", card)
	var h: float = 64.0 / SimConst.PX_PER_M * 0.85
	var drawn: Vector3 = b.locate(thug, Vector2(0, 3))  # Rivet left of the card's foot
	assert_almost_eq(drawn, Vector3(5.0 - h * 0.1, 3.0 - h * 0.55, h), Vector3.ONE * 1e-5)


func test_find_looks_beside_the_fx_and_waits_after_a_miss() -> void:
	var layer: Node2D = autofree(Node2D.new())
	add_child(layer)
	var fx: Node2D = Node2D.new()
	layer.add_child(fx)
	var b: SparkBody = SparkBody.new()
	b.find(fx)
	assert_null(b._robots)
	assert_eq(b._next_look, Engine.get_process_frames() + SparkBody.RETRY_FRAMES)
	var robots: ArenaRobotRigs = ArenaRobotRigs.new()
	layer.add_child(robots)
	b.find(fx)  # inside the wait: no look
	assert_null(b._robots)
	b._next_look = 0
	b.find(fx)
	assert_eq(b._robots, robots)
	var orphan: SparkBody = SparkBody.new()
	var lone: Node2D = autofree(Node2D.new())
	orphan.find(lone)  # no parent: nothing
	assert_null(orphan._robots)


func test_first_three_frames_follow_the_displaced_plate_then_release_the_chips() -> void:
	LaunchArgs.parse(["--hit-answer=on"])
	var h: Fighter = _foe(&"robot_thug")
	var body: FakeBody = sparks.body as FakeBody
	assert_eq(sparks.on_hit(h, &"chainsaw"), 1)
	body.at = Vector3(8, -2, 4)
	sparks.follow_plate(0, arena.tick)
	assert_eq(Vector2(sparks.marks[0].x, sparks.marks[0].y), Vector2(8, -2))
	assert_eq(sparks.sizes[0], 1.15)
	body.at = Vector3(6, -1, 0.6)
	sparks.follow_plate(0, arena.tick + 2)
	assert_eq(sparks.sizes[0], 0.65)
	body.at = Vector3(4, 1, 2)
	sparks.follow_plate(0, arena.tick + 3)
	assert_eq(Vector2(sparks.marks[0].x, sparks.marks[0].y), Vector2(6, -1))
	LaunchArgs.parse(["--hit-answer=off"])
	sparks.follow_plate(0, arena.tick + 1)
	assert_eq(sparks.marks[0].x, 6.0)
	LaunchArgs.parse()
