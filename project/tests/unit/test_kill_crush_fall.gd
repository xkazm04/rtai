extends GutTest
## n44 impact: a body under Tonnage's press ends flat on the road in the lifted views.

var _view: ViewMode
var _clock: SignatureKills
var _styles: KillStyles
var _pool: RigPool


func before_each() -> void:
	_view = ViewMode.shared()
	KillCrushFx.set_falls(1)
	_clock = SignatureKills.new(
		SignatureKillTable.load_table(), RngRegistry.new(1).stream(&"brutality")
	)
	_clock.tick = 47
	_clock.hold = 4
	ViewMode.select("tilt70")
	_styles = KillStyles.new()
	add_child_autoqfree(_styles)
	_styles.bind(_clock, 32.0, false)
	_pool = RigPool.new()
	add_child_autoqfree(_pool)


func after_each() -> void:
	ViewMode._shared = _view
	KillCrushFx.set_falls(-1)


func _crushed(dir: Vector2) -> Node2D:
	@warning_ignore("return_value_discarded")
	_pool.prewarm(BodyPlan.Kind.COP, 1)
	var rig: CutRig = _pool.acquire(BodyPlan.Kind.COP, RigVariant.crowd(5), Vector2.ZERO, 0.0)
	rig.drive(SimClock.TICK_DT)
	var row: SignatureKill = _clock.table.for_weapon(&"stomp")
	var parts: Array[Node2D] = _styles.parts(rig, 0, row, Vector2.ZERO, dir)
	for part: Node2D in parts:
		if part != null:
			add_child_autoqfree(part)
	var body: Node2D = parts[SignatureKill.BODY]
	_styles.take(0, body, row, Vector2.ZERO, dir)
	return body


func _pose(body: Node2D, age: int) -> void:
	_clock.tick = 47 + age
	body.scale = Vector2.ONE  # KillView places the piece before the styles pose it
	_styles.crush_fx.pose()


func test_he_lies_flat_before_the_press_lifts() -> void:
	var body: Node2D = _crushed(Vector2.LEFT)
	var cells: Sprite2D = KillFallCells.of(body)
	assert_not_null(cells)
	if cells == null:
		return
	_pose(body, 0)
	for child: CanvasItem in body.get_children():
		assert_eq(child.visible, child == cells, "no upright copy beside the fall")
	_pose(body, 2)
	assert_lt(cells.frame_coords.y, cells.vframes - 1)
	for age: int in [KillCrushFx.FALL_TICKS, 30, 300]:
		_pose(body, age)
		assert_eq(cells.frame_coords.y, cells.vframes - 1, "lying at %d" % age)
		assert_eq(body.scale, Vector2.ONE, "a pressed man is not a bigger man")
	var width: float = cells.scale.x
	_pose(body, 301)
	assert_eq(cells.scale.x, width, "the press does not add up")


func test_he_falls_away_from_the_press_head() -> void:
	for dir: Vector2 in [Vector2.LEFT, Vector2.DOWN, Vector2.RIGHT]:
		var cells: Sprite2D = KillFallCells.of(_crushed(dir))
		var oct: Vector2i = RigHeadCard.frame_of(dir.angle())
		assert_eq(cells.frame_coords.x, oct.x)
		assert_eq(cells.flip_h, oct.y == 1)


func test_reduced_motion_is_flat_at_once() -> void:
	_styles.crush_fx.reduced_motion = true
	var body: Node2D = _crushed(Vector2.RIGHT)
	_pose(body, 0)
	var cells: Sprite2D = KillFallCells.of(body)
	assert_eq(cells.frame_coords.y, cells.vframes - 1)


func test_without_the_flag_he_is_widened_where_he_stands() -> void:
	KillCrushFx.set_falls(0)
	var body: Node2D = _crushed(Vector2.RIGHT)
	assert_null(KillFallCells.of(body))
	_pose(body, 60)
	assert_eq(body.scale, KillCrushFx.SPREAD)


func test_a_robot_goes_flat_and_a_bolted_sentry_keeps_its_own_end() -> void:
	var e: KillEvent = KillEvent.make(9, Vector2(4, 5), Vector2.LEFT, &"stomp")
	for actor: StringName in FinaleCue.MACHINES:
		e.archetype = actor
		var cue: FinaleCue = FinaleCue.capture(e, Vector2.ZERO, 71)
		if actor == &"sentry_turret":
			assert_null(cue)
			continue
		assert_eq(cue.family, &"crush", actor)
		assert_eq(FinaleMotion.sample(cue, KillCrushFx.FALL_TICKS).fold, 1.0)
	e.archetype = &"patrol_cop"
	assert_null(FinaleCue.capture(e, Vector2.ZERO, 71), "a man's press death is KillCrushFx")
	KillCrushFx.set_falls(0)
	e.archetype = &"robot_thug"
	assert_null(FinaleCue.capture(e, Vector2.ZERO, 71))
