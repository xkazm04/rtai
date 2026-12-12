extends GutTest
## Dev-only spar. The engine is real, only the opponent's positions and actions are scripted.

var _fight: BossFight
var _moves: SparMoves
var _brain: BossBrain
var _spec: BossSpec


func before_each() -> void:
	_spec = SparHook.spec_of()
	var rng: RandomNumberGenerator = RngRegistry.new(1).stream(_spec.rng)
	_fight = BossFight.new(_spec, rng, Vector2.ZERO)
	_moves = SparMoves.new()
	_fight.moves = _moves
	_brain = BossBrain.new(_fight, rng)
	_fight.brain = _brain
	_fight.start()
	_brain.feed(_fight, Vector2.RIGHT * 2.0)


func test_outside_step_is_tangential_and_ends_before_lock() -> void:
	assert_eq(SparFootwork.outside(Vector2.DOWN, -1.0), Vector2.LEFT)
	assert_eq(SparFootwork.outside(Vector2.RIGHT * 1.6, 1.0), Vector2.ZERO)
	var at: Vector2 = Vector2(0.3, 1.6)
	var step: Vector2 = SparFootwork.outside(at, 1.0)
	assert_lt(step.x, 0.0)
	assert_almost_eq(step.dot(at), 0.0, 0.00001)
	_fight.begin(_spec.attacks[SparMoves.KNOCK], at)
	for t: int in range(1, 25):
		_step(t, at)
	assert_lt(_fight.body.pos.x, -0.85)
	assert_eq(_fight.aim, _fight.body.pos.direction_to(at))
	var plant: Vector2 = _fight.body.pos
	_step(25, Vector2.UP)
	assert_eq(_fight.body.pos, plant)


func _step(t: int, pos: Vector2) -> void:
	@warning_ignore("return_value_discarded")
	_fight.step(t, pos, 0.5)


func test_removed_cover_is_not_an_invisible_wall_or_a_global_edit() -> void:
	var plan: ArenaPlan = ArenaPlan.shipped()
	var sites: ArenaStations = ArenaStations.shipped()
	var stage: ArenaStage = ArenaStage.new(plan, sites)
	var walls: ArenaWalls = stage.walls
	var count: int = walls.boxes.size()
	var pit: Rect2 = plan.area("pit").rect
	SparHook.clear_pit(stage)
	assert_same(walls, stage.walls)
	assert_gt(count, walls.boxes.size())
	assert_eq(walls.kinds.size(), walls.boxes.size())
	for box: Rect2 in walls.boxes:
		assert_false(pit.has_point(box.get_center()))
	var fresh: ArenaWalls = ArenaWalls.from_stations(ArenaStations.shipped(), plan.base)
	assert_eq(fresh.boxes.size(), count)


func test_drive_spent_on_contact_steps_after_rivet_on_the_next_tick() -> void:
	_fight.begin(_spec.attacks[SparMoves.DRIVE], Vector2.RIGHT * 6.0)
	_fight.state = BossFight.State.ACTIVE
	_fight.locked = true
	_step(1, Vector2.RIGHT * 1.6)
	assert_true(_fight.landed)
	assert_eq(_fight.hits, 1)
	assert_eq(_fight.state, BossFight.State.ACTIVE)
	var plant: Vector2 = _fight.origin
	_step(2, Vector2.DOWN * 3.2)
	assert_eq(_fight.state, BossFight.State.RECOVER)
	assert_eq(_fight.t, 0)
	assert_eq(_fight.origin, plant)
	assert_eq(_fight.aim, Vector2.RIGHT)
	assert_gt(_fight.body.pos.y, 0.0)
	assert_eq(_fight.hits, 1)


func test_no_second_drive_across_a_knock_sized_gap() -> void:
	_fight.t = 39
	_brain.feed(_fight, Vector2.RIGHT * 2.7)
	_moves.brain_step(_fight, _brain)
	assert_eq(_fight.state, BossFight.State.WINDUP)
	assert_gt(_fight.body.pos.x, 0.0)
	assert_eq(_fight.attack.id, SparMoves.KNOCK)


func test_closing_step_accelerates_as_rivet_runs_away() -> void:
	_brain.feed(_fight, Vector2.RIGHT * 4.0)
	_brain.seen.closing = -5.0
	_brain.seen.vel = Vector2.RIGHT * 5.0
	_moves.brain_step(_fight, _brain)
	assert_almost_eq(_fight.body.pos.x, 0.2, 0.00001)
	assert_eq(_fight.body.pos.y, 0.0)
	assert_eq(_fight.attack.id, SparMoves.DRIVE)


func test_a_missed_drive_brakes_one_shove_past_the_locked_mark() -> void:
	var a: BossAttack = _spec.attacks[SparMoves.DRIVE]
	_fight.begin(a, Vector2.RIGHT * 6.0)
	for t: int in range(1, 28):
		_step(t, Vector2.RIGHT * 6.0)
	assert_true(_fight.locked)
	assert_almost_eq(_fight.origin.x, 3.375, 0.00001)
	for t: int in range(28, 47):
		_step(t, Vector2.DOWN * 6.0)
	assert_eq(_fight.hits, 0)
	assert_almost_eq(_fight.body.pos.x, 7.1, 0.00001)
	assert_eq(_fight.body.pos.y, 0.0)
	_step(47, Vector2.DOWN * 6.0)
	assert_eq(_fight.state, BossFight.State.RECOVER)
	assert_gt(_fight.body.pos.y, 0.0)
