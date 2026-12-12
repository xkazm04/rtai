extends GutTest
## The medal shield turns a blade at the suit's front (KrumpMedal, n38 gap 4): up front, nothing of
## Rivet's lands; his recoveries, a reel and his back are the openings.

var _fight: BossFight
var _medal: KrumpMedal
var _rivet: Fighter


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"krump")
	var rng: RngRegistry = RngRegistry.new(3)
	_fight = BossFight.new(spec, rng.stream(spec.rng), Vector2.ZERO)
	_fight.moves.bind(_fight, rng)
	_fight.brain = BossBrain.new(_fight, rng.stream(spec.rng))
	_fight.start(0)
	_fight.body.pos = Vector2.ZERO
	_fight.body.facing = Vector2.RIGHT
	_medal = (_fight.moves as KrumpMoves).suit.medal
	_rivet = Fighter.make(Fighter.Kind.RIVET, 1, Vector2(2.5, 0), 100.0)


func test_set_up_from_the_table_under_the_brain() -> void:
	assert_true(_medal.on())
	var plain: BossFight = BossFight.new(_fight.spec, RngRegistry.new(3).stream(&"t"), Vector2.ZERO)
	plain.start(0)
	assert_false((plain.moves as KrumpMoves).suit.medal.on(), "never without the brain")


func test_a_blade_at_his_front_clangs() -> void:
	_fight.begin(_fight.spec.attacks[&"fist_jab"], _rivet.pos)
	assert_true(_medal.step(_fight, _rivet, false, true, false))
	assert_eq(_medal.clangs, 1)
	assert_true(_medal.step(_fight, _rivet, false, false, false), "covered while he stands there")
	assert_eq(_medal.clangs, 1, "a clang per swing begun")


func test_his_back_and_his_flank_are_open() -> void:
	_fight.begin(_fight.spec.attacks[&"fist_jab"], _rivet.pos)
	_fight.body.facing = Vector2.RIGHT
	_rivet.pos = Vector2(-2.5, 0)
	assert_false(_medal.step(_fight, _rivet, false, true, false), "his back")
	_rivet.pos = Vector2(0, 2.5)
	assert_false(_medal.step(_fight, _rivet, false, true, false), "his flank, outside the arc")


func test_the_openings() -> void:
	_fight.begin(_fight.spec.attacks[&"fist_jab"], _rivet.pos)
	_fight.state = BossFight.State.RECOVER
	assert_false(
		_medal.step(_fight, _rivet, false, true, false), "the punish window: the medal drops"
	)
	_fight.state = BossFight.State.DOWN
	assert_false(_medal.step(_fight, _rivet, false, true, false), "a reel or a broken stance")
	_fight.state = BossFight.State.WINDUP
	assert_true(_medal.step(_fight, _rivet, false, true, false), "through his tell he is covered")
	assert_false(_medal.step(_fight, _rivet, false, true, true), "a breath: he vents, Rivet's turn")
	_fight.state = BossFight.State.IDLE
	assert_false(_medal.step(_fight, _rivet, false, true, false), "between his blows: open")
	_fight.state = BossFight.State.WINDUP
	assert_false(_medal.step(_fight, _rivet, true, true, false), "never once he has ejected")


func test_out_of_reach_is_not_covered() -> void:
	_fight.begin(_fight.spec.attacks[&"fist_jab"], _rivet.pos)
	_rivet.pos = Vector2(8, 0)
	assert_false(_medal.step(_fight, _rivet, false, true, false))
