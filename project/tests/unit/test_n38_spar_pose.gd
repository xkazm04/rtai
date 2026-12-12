extends GutTest
## The generated carrier reads the simulation. No pose may steer or shorten a blow.

var _fight: BossFight
var _spec: BossSpec


func before_each() -> void:
	_spec = SparHook.spec_of()
	var rng: RandomNumberGenerator = RngRegistry.new(1).stream(_spec.rng)
	_fight = BossFight.new(_spec, rng, Vector2.ZERO)
	_fight.moves = SparMoves.new()
	_fight.start()


func test_the_door_rises_during_the_last_twelve_ticks_even_after_a_finisher() -> void:
	assert_true(_fight.knock_down(72, 1.0))
	_fight.t = 60
	assert_eq(SparBody.fold(_fight), 1.0)
	assert_almost_eq(SparBody.turn(_fight), PI * 0.72, 0.00001)
	_fight.t = 66
	assert_almost_eq(SparBody.fold(_fight), 0.5, 0.00001)
	_fight.down_ticks = 30
	_fight.t = 24
	assert_almost_eq(SparBody.turn(_fight), PI * 0.36, 0.00001)
	_fight.t = 30
	assert_eq(SparBody.fold(_fight), 0.0)
	assert_eq(_fight.state, BossFight.State.DOWN)
	assert_eq(_fight.down_ticks, 30)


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


## Count from the plant in the paired drill. Input is sampled before the boss steps.
func test_knock_needs_a_fresh_guard_after_the_plant() -> void:
	var at: Vector2 = Vector2.RIGHT * 1.8
	_fight.begin(_spec.attacks[SparMoves.KNOCK], at)
	var on_plant: ParryTiming = ParryTiming.new(StanceTable.shipped())
	var after: ParryTiming = ParryTiming.new(StanceTable.shipped())
	for t: int in range(1, 35):
		on_plant.step(t >= 24)
		after.step(t >= 27)
		var damage: float = _fight.step(t, at, 0.5)
		assert_eq(_fight.locked, t >= 24)
		assert_eq(damage > 0.0, t == 34)
	assert_false(on_plant.open())
	assert_true(after.open())


func test_catch_drop_leaves_time_to_roll_after_the_plant() -> void:
	var at: Vector2 = Vector2.RIGHT * 1.8
	_fight.begin(_spec.attacks[SparMoves.HOLD], at)
	var motion: PlayerMotion = PlayerMotion.shipped()
	var actions: PlayerActions = PlayerActions.shipped()
	var c: PlayerCommand = PlayerCommand.new()
	c.move = Vector2.DOWN
	for t: int in range(1, 62):
		c.pressed = (1 << actions.bit(&"roll")) if t == 59 else 0
		c.held = c.pressed
		at += motion.step(c, 0.0, actions)
		var damage: float = _fight.step(t, at, 0.5, not motion.invulnerable())
		assert_eq(_fight.locked, t >= 48)
		assert_eq(motion.invulnerable(), t == 61)
		assert_eq(damage, 0.0)
	assert_true(_fight.met)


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
