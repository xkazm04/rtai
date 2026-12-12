extends GutTest

var _f: BossFight
var _moves: TorqueMoves
var _card: TorqueCard


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	var rng: RngRegistry = RngRegistry.new(11)
	_f = BossFight.new(spec, rng.stream(spec.rng), Vector2.ZERO)
	_f.brain = BossBrain.new(_f, rng.stream(&"pose"))
	_f.start()
	_moves = _f.moves as TorqueMoves
	_moves.phrase = TorquePhrase.new(_moves.tuning, rng.stream(&"delay"))
	_card = autofree(TorqueCard.new())
	_card.pose.sheets = TorqueWardrobe.dressed(CastCards.shipped().lookup(TorqueCard.ID, "p55"))


func test_a_hit_rocks_the_open_arm_and_returns_in_six_ticks() -> void:
	_f.begin(_f.spec.attacks[&"rivet_punch"], Vector2.RIGHT * 2.0)
	_f.state = BossFight.State.RECOVER
	_f.t = 20
	_f.body.hurt_dir = Vector2.LEFT
	for age: int in [0, 3, 6]:
		_f.body.hurt_tick = _f.now() - age
		_card.update_boss(_f, _moves)
		assert_eq(_card.texture.resource_path, _card.pose.sheets.attack)
		assert_eq(_card.frame_coords.y, TorquePose.LOW)
		var k: float = 1.0 - float(age) / 6.0
		assert_almost_eq(_card.tell.lean, 0.23 - 0.14 * k, 0.0001)
		assert_almost_eq(_card.tell.height, 0.79 * (1.0 - 0.08 * k), 0.0001)


func test_the_reel_folds_then_straightens_and_gives_way_to_an_ordinary_hit() -> void:
	_moves.phrase.blow_done(0, false, true, true)
	_f.body.hurt_tick = _f.now() - 6
	_card.update_boss(_f, _moves)
	assert_eq(_card.texture.resource_path, _card.pose.sheets.walk)
	assert_almost_eq(_card.tell.height, 0.86, 0.0001)
	_moves.phrase.left = 6
	_card.update_boss(_f, _moves)
	assert_almost_eq(_card.tell.height, 0.93, 0.0001)
	_moves.phrase.press()
	_card.update_boss(_f, _moves)
	assert_eq(_card.texture.resource_path, _card.pose.sheets.hit)
	assert_eq(_card.tell.height, 1.0)


func test_no_change_to_legacy_hurt_or_a_broken_stance() -> void:
	_f.begin(_f.spec.attacks[&"cross"], Vector2.RIGHT * 2.0)
	_f.body.hurt_tick = _f.now()
	_f.state = BossFight.State.DOWN
	_card.update_boss(_f, _moves)
	assert_eq(_card.texture.resource_path, _card.pose.sheets.hit)
	_f.brain = null
	_f.state = BossFight.State.RECOVER
	_card.update_boss(_f, _moves)
	assert_eq(_card.texture.resource_path, _card.pose.sheets.hit)
	assert_false(_card.tell.showing_opening)
