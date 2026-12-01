extends GutTest

var _view: ViewMode
var _clock: SignatureKills
var _styles: KillStyles
var _pool: RigPool


func before_each() -> void:
	_view = ViewMode.shared()
	ViewMode.select("tilt70")
	_clock = SignatureKills.new(
		SignatureKillTable.load_table(), RngRegistry.new(1).stream(&"brutality")
	)
	_clock.tick = 47
	_styles = KillStyles.new()
	add_child_autoqfree(_styles)
	_styles.bind(_clock, 32.0, false)
	_pool = RigPool.new()
	add_child_autoqfree(_pool)
	@warning_ignore("return_value_discarded")
	_pool.prewarm(BodyPlan.Kind.COP, 1)


func after_each() -> void:
	ViewMode._shared = _view


func _cut(dir: Vector2, row: SignatureKill = null) -> KillBlowback:
	var rig: CutRig = _pool.acquire(BodyPlan.Kind.COP, RigVariant.crowd(5), Vector2.ZERO, 0.0)
	rig.drive(SimClock.TICK_DT)
	if row == null:
		row = _clock.table.for_weapon(&"hand_cannon")
	var parts: Array[Node2D] = _styles.parts(rig, 0, row, Vector2.ZERO, dir)
	for part: Node2D in parts:
		if part != null:
			add_child_autoqfree(part)
	return parts[SignatureKill.BODY] as KillBlowback


func test_rifle_rocks_back_steps_and_lands_facing_the_shooter() -> void:
	_clock.table.human_ranged = true
	var rifle: SignatureKill = _clock.table.for_human(&"assault-rifle", &"patrol_cop")
	var thrown: KillBlowback = _cut(Vector2.RIGHT, rifle)
	var cells: Sprite2D = thrown.cells
	assert_true(KillDeathCells.owns(cells))
	assert_true(cells.flip_h)
	assert_eq(cells.frame_coords.x, 2)
	var frames: Array[int] = [0, 0, 1, 1, 2, 2, 3, 3]
	var ages: Array[int] = [0, 3, 4, 9, 10, 18, 19, 90]
	for i: int in ages.size():
		_clock.tick = 47 + ages[i]
		thrown._process(0.0)
		assert_true(cells.visible)
		assert_eq(cells.frame_coords.y, frames[i])
		assert_eq(thrown.is_processing(), ages[i] < 19)


func test_hand_cannon_plays_the_victims_fall_and_keeps_the_lying_cell() -> void:
	var dir: Vector2 = Vector2.LEFT
	var thrown: KillBlowback = _cut(dir)
	assert_not_null(thrown, "hand-cannon style owns the thrown figure")
	if thrown == null:
		return
	var cells: Sprite2D = thrown.cells
	assert_not_null(cells, "the patrol cop carries his own fall sheet")
	if cells == null:
		return
	assert_eq(thrown.body.get_parent(), thrown, "the visible body rides the simulated piece")
	var expected: String = StreetWalkerFall.path_of("p70", "cop/head_cap")
	assert_eq(cells.texture.resource_path, StreetWalkerCards.DIR + expected)
	var oct: Vector2i = RigHeadCard.frame_of(dir.angle())
	assert_eq(cells.frame_coords.x, oct.x)
	assert_eq(cells.flip_h, oct.y == 1)
	thrown._process(0.0)
	assert_false(cells.visible, "keep the impact drawing at the kill tick")
	for age: int in [1, 3, 6, 15, 50, 110]:
		_clock.tick = 47 + age
		thrown._process(0.0)
		assert_true(cells.visible)
		var frame: int = cells.frame_coords.y
		if age == 1:
			assert_eq(frame, 0, "buckles at launch")
		elif age == 3:
			assert_between(frame, 1, cells.vframes - 2, "airborne mid-fall")
		else:
			assert_eq(frame, cells.vframes - 1, "stays down while the body slides")
		assert_eq(thrown.is_processing(), age < 6)
		for child: CanvasItem in thrown.body.get_children():
			assert_eq(child.visible, child == cells or child == thrown.wound)
		assert_eq(thrown.wound.position, cells.transform * KillCellBody.centroid(cells))


func test_a_parts_rig_topples_around_its_feet_along_the_shot() -> void:
	ViewMode.select("top")
	var thrown: KillBlowback = _cut(Vector2.RIGHT)
	assert_not_null(thrown)
	if thrown == null:
		return
	assert_null(thrown.cells)
	assert_eq(thrown.body.transform, Transform2D.IDENTITY)
	var feet: Vector2 = KillTrack.measure(thrown.body, 32.0)[0]
	_clock.tick += 3
	thrown._process(0.0)
	assert_almost_eq(
		thrown.body.transform.basis_xform(Vector2.UP),
		Vector2(1, -1).normalized(),
		Vector2.ONE * 0.001
	)
	_clock.tick += 3
	thrown._process(0.0)
	assert_almost_eq(thrown.body.transform * feet, feet, Vector2.ONE * 0.001)
	assert_almost_eq(
		thrown.body.transform.basis_xform(Vector2.UP), Vector2.RIGHT, Vector2.ONE * 0.001
	)


func test_the_fallen_card_still_draws_with_the_exit_wound_disabled() -> void:
	var previous: int = KillExitWound._off
	KillExitWound._off = 1
	var thrown: KillBlowback = _cut(Vector2.RIGHT)
	KillExitWound._off = previous
	assert_not_null(thrown)
	if thrown == null:
		return
	assert_null(thrown.wound)
	_clock.tick += 6
	thrown._process(0.0)
	assert_true(thrown.cells.visible)
	assert_eq(thrown.cells.frame_coords.y, thrown.cells.vframes - 1)
