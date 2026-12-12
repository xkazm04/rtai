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
	_brain.feed(_fight, Vector2.RIGHT * 5.0)
	_moves.brain_step(_fight, _brain)
	assert_eq(_fight.attack.id, SparMoves.DRIVE)
	_fight.landed = true
	_fight.state = BossFight.State.IDLE
	var mark: Vector2 = _fight.body.pos + Vector2.RIGHT * 2.8
	_brain.feed(_fight, mark)
	_brain.seen.closing = -4.5
	_moves.brain_step(_fight, _brain)
	assert_eq(_fight.state, BossFight.State.IDLE)
	_brain.feed(_fight, mark)
	_moves.brain_step(_fight, _brain)
	assert_eq(_fight.state, BossFight.State.WINDUP)
	assert_eq(_brain.chains, 1)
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


func test_pursuit_crosses_the_training_rect_but_respects_real_cover() -> void:
	var hook: SparHook = SparHook.new()
	var rng: RandomNumberGenerator = RngRegistry.new(1).stream(&"combat")
	hook._arena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	hook._arena.walls = ArenaWalls.new()
	hook.bounds = Rect2(-4.0, -4.0, 8.0, 8.0)
	_fight.body.pos = Vector2(0.0, 4.0)
	var goal: Vector2 = Vector2(0.0, 18.0)
	for t: int in range(1, 21):
		_brain.feed(_fight, goal)
		_step(t, goal)
		hook._keep_in(_fight)
	assert_almost_eq(_fight.body.pos.y, 8.0, 0.00001)
	hook._arena.walls.boxes.append(Rect2(-1.0, 8.25, 2.0, 1.0))
	hook._keep_in(_fight)
	assert_almost_eq(_fight.body.pos.y, 7.7, 0.00001)


func test_runner_holds_sprint_for_four_seconds_then_stops() -> void:
	const SparScene = preload("res://dev/n38_spar/spar.gd")
	var actions: PlayerActions = PlayerActions.shipped()
	var runner: InputSource = SparScene.Runner.new(actions)
	assert_true(runner.sample(1).is_pressed(actions.bit(&"sprint")))
	assert_eq(runner.sample(240).move_y, 127)
	assert_eq(runner.sample(241).pack(), TickInput.new().pack())


func test_drive_budgets_the_outward_step_over_the_plant_only() -> void:
	var a: BossAttack = _spec.attacks[SparMoves.DRIVE]
	assert_almost_eq(SparMoves.run_length(a, 3.5, 9.3), 4.6, 0.00001)
	assert_almost_eq(SparMoves.run_length(a, 3.5, -9.3), 5.995, 0.00001)
	assert_eq(SparMoves.run_length(a, 6.5, -9.3), 8.0)


func test_catch_starts_like_knock_then_rises_and_drops_on_the_plant() -> void:
	var at: Vector2 = Vector2.RIGHT * 1.8
	_fight.begin(_spec.attacks[SparMoves.KNOCK], at)
	var check: int = SparBody.row(_fight)
	_fight.begin(_spec.attacks[SparMoves.HOLD], at)
	_fight.t = 10
	assert_eq(SparBody.row(_fight), check)
	assert_eq(SparBody.lift(_fight), 0.0)
	_fight.t = 19
	assert_almost_eq(SparBody.lift(_fight), 0.5, 0.00001)
	for t: int in range(28, 49):
		_fight.t = t
		assert_eq(SparBody.lift(_fight), 1.0)
		assert_eq(SparBody.row(_fight), 0)
	_fight.locked = true
	_fight.t = 54
	assert_almost_eq(SparBody.lift(_fight), 0.5, 0.00001)
	assert_eq(SparBody.row(_fight), check)
	_fight.t = 60
	assert_eq(SparBody.lift(_fight), 0.0)
	assert_eq(_fight.aim, Vector2.RIGHT)
	assert_eq(_fight.body.pos, Vector2.ZERO)


func test_diagonal_step_pivots_about_the_inked_boot_in_both_pitches() -> void:
	var card: SparBody.GateCard = autofree(SparBody.GateCard.new())
	var pose: CastCardPose = CastCardPose.new()
	for pitch: String in ["p55", "p70"]:
		pose.sheets = CastCards.shipped().lookup(SparBody.CARD_ID, pitch)
		card._configure(pose, pose.sheets.walk)
		var walk: StreetCopWalk.Contact = card._contact
		assert_true(walk.registered.plants(3))
		var ppm: float = SimConst.PX_PER_M
		var face: Vector2i = Vector2i(3, 1)
		var start: Transform2D = walk.place(Vector2.ZERO, face, card._base_scale, ppm)
		var ink: Vector4 = walk.registered.marks[3 * walk.drawings]
		var boot: Vector2 = Vector2(-ink.x, ink.y)
		var to: Vector2 = Vector2.DOWN * 0.05 * ppm
		var step: Transform2D = walk.place(to, face, card._base_scale, ppm)
		assert_eq(walk.cell, 0)
		assert_almost_eq((start * boot).distance_to(step * boot), 0.0, 0.00001)
