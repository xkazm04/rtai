extends GutTest

var _f: BossFight
var _pose: TorquePose


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	var rng: RngRegistry = RngRegistry.new(11)
	_f = BossFight.new(spec, rng.stream(spec.rng), Vector2.ZERO)
	_f.brain = BossBrain.new(_f, rng.stream(&"pose"))
	_f.start()
	_pose = TorquePose.new()


func _wind(id: StringName, t: int, face: Vector2 = Vector2.RIGHT) -> void:
	_f.body.facing = face
	_f.begin(_f.spec.attacks[id], face * 2.0)
	_f.t = t
	_pose.read(_f)


func test_two_opposite_answers_load_opposite_shoulders_by_seven_ticks() -> void:
	_wind(&"jab", 7)
	assert_eq(_pose.row, TorqueCard.TUCK)
	var k: float = 0.8 + 0.2 * 7.0 / 27.0
	assert_almost_eq(_pose.lean, 0.12 * k, 0.0001)
	assert_almost_eq(_pose.height, 1.0 + 0.07 * k, 0.0001)
	_wind(&"cross", 7)
	assert_eq(_pose.row, TorqueCard.REAR)
	assert_almost_eq(_pose.lean, -0.22 * k, 0.0001)
	assert_almost_eq(_pose.width, 1.0 + 0.1 * k * 0.52, 0.0001)
	_wind(&"cross", 7, Vector2.LEFT)
	assert_almost_eq(_pose.lean, 0.22 * k, 0.0001)


func test_either_foot_stays_on_the_floor_and_the_body_winds_against_the_spin() -> void:
	_wind(TorqueMoves.SPIN, 15)
	assert_almost_eq(_pose.turn, -PI * 0.735, 0.0001)
	assert_eq(_f.aim, Vector2.RIGHT)
	for x: int in [-18, 18]:
		assert_eq((_pose.bend() * Vector2(x, 0)).y, 0.0)


func test_feint_starts_tucked_but_drops_the_arm_before_a_parry() -> void:
	_wind(&"feint", 4)
	assert_eq(_pose.row, TorqueCard.TUCK)
	_wind(&"feint", 5)
	assert_eq(_pose.row, TorquePose.LOW)
	assert_lt(_pose.lean, 0.0)


func test_a_hit_just_before_the_tell_cannot_replace_its_first_frame() -> void:
	var card: TorqueCard = autofree(TorqueCard.new())
	card.pose.sheets = TorqueWardrobe.dressed(CastCards.shipped().lookup(TorqueCard.ID, "p55"))
	_f.body.hurt_tick = _f.now()
	card.update_boss(_f, _f.moves as TorqueMoves)
	assert_eq(card.texture.resource_path, card.pose.sheets.hit)
	_wind(&"cross", 0)
	card.update_boss(_f, _f.moves as TorqueMoves)
	assert_eq(card.texture.resource_path, card.pose.sheets.attack)
	assert_eq(card.frame_coords.y, TorqueCard.REAR)


func test_the_pose_does_not_leak_into_a_break_or_a_legacy_fight() -> void:
	_wind(&"hook", 9)
	assert_ne(_pose.turn, 0.0)
	_f.state = BossFight.State.DOWN
	_pose.read(_f)
	assert_eq(_pose.row, -1)
	assert_eq(_pose.turn, 0.0)
	assert_eq(_pose.bend(), Transform2D.IDENTITY)
	_f.brain = null
	_wind(&"cross", 9)
	assert_eq(_pose.row, -1)
	assert_eq(_pose.bend(), Transform2D.IDENTITY)


func test_the_plant_is_on_the_lock_and_the_arm_releases_into_contact() -> void:
	_wind(&"cross", 10)
	var high: float = _pose.height
	var lean: float = _pose.lean
	_f.locked = true
	_pose.read(_f)
	assert_almost_eq(_pose.height, high - 0.09, 0.0001)
	assert_almost_eq(_pose.lean, lean - 0.06, 0.0001)
	_f.t = _f.attack.windup - 4
	_pose.read(_f)
	assert_eq(_pose.row, TorquePose.LOW)
	_f.t = 0
	_f.state = BossFight.State.ACTIVE
	_pose.read(_f)
	assert_eq(_pose.row, TorqueCard.REACH)
	assert_eq(_pose.lean, 0.23)


func test_the_pull_never_extends_and_a_missed_heavy_folds_over() -> void:
	_wind(&"feint", 15)
	_f.state = BossFight.State.ACTIVE
	_f.t = 0
	_pose.read(_f)
	assert_eq(_pose.row, TorqueCard.TUCK)
	assert_eq(_pose.bend(), Transform2D.IDENTITY)
	_wind(&"rivet_punch", 20)
	_f.state = BossFight.State.RECOVER
	_pose.read(_f)
	assert_eq(_pose.row, TorquePose.LOW)
	assert_almost_eq(_pose.height, 0.79, 0.0001)
	assert_eq(_pose.lean, 0.23)
	_f.landed = true
	_pose.read(_f)
	assert_eq(_pose.lean, 0.12)
	_f.t = _f.attack.recovery - 1
	_pose.read(_f)
	assert_eq(_pose.row, TorqueCard.TUCK)
	assert_gt(_pose.height, 0.99)


func test_a_wall_redrawn_over_rivet_does_not_hide_torque_on_the_near_side() -> void:
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes.append(Rect2(5, 6.5, 14, 1))
	var near: Vector2 = Vector2(10, 8)
	var far: Vector2 = Vector2(11, 6)
	var front: int = TorqueBodyView.FRONT_Z
	assert_eq(TorqueBodyView.depth(near, far, walls), front + PropOcclusion.FRONT_DZ)
	assert_eq(TorqueBodyView.depth(far, near, walls), 0)
	assert_eq(TorqueBodyView.depth(near, far, null), front, "legacy order")
	assert_eq(TorqueBodyView.depth(near, Vector2(11, 7.9), walls), front)
	assert_eq(TorqueBodyView.depth(near, Vector2(22, 6), walls), front)
	assert_eq(TorqueBodyView.depth(Vector2(22, 8), far, walls), front)


func test_the_hold_shows_a_high_guard_and_eases_down_before_he_can_pick() -> void:
	var moves: TorqueMoves = _f.moves as TorqueMoves
	var rng: RngRegistry = RngRegistry.new(4)
	moves.phrase = TorquePhrase.new(moves.tuning, rng.stream(&"delay"))
	_f.body.facing = Vector2.LEFT
	moves.phrase.hold = 18
	_pose.read(_f)
	assert_eq(_pose.height, 1.0)
	_f.t = 2
	_pose.read(_f)
	assert_almost_eq(_pose.height, 1.095, 0.0001)
	_f.t = 4
	_pose.read(_f)
	assert_eq(_pose.row, TorqueCard.TUCK)
	assert_almost_eq(_pose.height, 1.19, 0.0001)
	assert_almost_eq(_pose.lean, 0.17, 0.0001)
	assert_eq(TorqueGlint.pulse(_f), 0.0)
	moves.phrase.hold = 3
	_pose.read(_f)
	assert_almost_eq(_pose.height, 1.095, 0.0001)
	assert_almost_eq(_pose.lean, 0.085, 0.0001)
	moves.phrase.hold = 0
	_pose.read(_f)
	assert_eq(_pose.row, -1)
	assert_eq(_pose.height, 1.0)


func test_the_hold_cannot_mask_a_transition_or_the_next_tell() -> void:
	var moves: TorqueMoves = _f.moves as TorqueMoves
	var rng: RngRegistry = RngRegistry.new(4)
	moves.phrase = TorquePhrase.new(moves.tuning, rng.stream(&"delay"))
	moves.phrase.hold = 20
	_f.state = BossFight.State.TRANSITION
	_pose.read(_f)
	assert_eq(_pose.row, -1)
	_f.state = BossFight.State.IDLE
	moves.heat.state = TorqueHeat.State.VENT
	_pose.read(_f)
	assert_eq(_pose.row, -1)
	_wind(&"jab", 7)
	assert_eq(_pose.row, TorqueCard.TUCK)


func test_whirl_brakes_into_the_opening_without_an_extra_hit_backwards() -> void:
	_wind(TorqueMoves.SPIN, 0)
	_f.state = BossFight.State.ACTIVE
	var previous_step: float = PI
	var drawn: Vector2 = _f.body.facing
	var total: float = 0.0
	for tick: int in _f.attack.active + 1:
		_f.t = tick
		if tick == _f.attack.active:
			_f.state = BossFight.State.RECOVER
		var next: Vector2 = TorqueCard.drawn_facing(_f)
		var sweep: float = TorqueStrikeFx.sweep_angle(_f, TorqueStrikeFx.progress(_f))
		assert_almost_eq(sweep, next.angle(), 0.0001)
		if tick > 0:
			var step: float = drawn.angle_to(next)
			assert_gt(step, 0.0)
			assert_lt(step, previous_step)
			previous_step = step
			total += step
		drawn = next
		if tick == 12:
			assert_almost_eq(total, TAU * 0.625, 0.0001)
	assert_eq(drawn, _f.body.facing)
	assert_almost_eq(total, TAU, 0.0001)
