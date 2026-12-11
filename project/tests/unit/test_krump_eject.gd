extends GutTest
## The eject as the view shows it (KrumpEject, n37): the shudder grows through the transition,
## the general's arc starts at the cockpit and ends on his landing spot.

var _fight: BossFight
var _moves: KrumpMoves


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"krump")
	_fight = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), Vector2(4, 4))
	_fight.start(1)
	_moves = _fight.moves as KrumpMoves


func test_the_transition_is_running_only_into_the_last_stand() -> void:
	assert_false(KrumpEject.running(_fight))
	_fight.state = BossFight.State.TRANSITION
	assert_true(KrumpEject.running(_fight))
	_fight.phase = 0
	assert_false(KrumpEject.running(_fight), "parade to barrage is not the eject")


func test_the_shudder_grows() -> void:
	_fight.state = BossFight.State.TRANSITION
	var whole: int = _fight.spec.phases[2].transition
	_fight.t = 0
	assert_eq(KrumpEject.progress(_fight), 0.0)
	var early: float = absf(KrumpEject.shaken(_fight).pos.x - _fight.body.pos.x)
	assert_almost_eq(early, KrumpEject.SHAKE_M.x, 0.0001)
	_fight.t = whole
	assert_eq(KrumpEject.progress(_fight), 1.0)
	var late: float = absf(KrumpEject.shaken(_fight).pos.x - _fight.body.pos.x)
	assert_almost_eq(late, KrumpEject.SHAKE_M.y, 0.0001)
	assert_eq(KrumpEject.shaken(_fight).radius_m, _fight.body.radius_m)


func test_he_flies_from_the_cockpit_to_his_landing_spot() -> void:
	_fight.start(2)
	var first: Vector2 = KrumpEject.lift(_fight, _moves, 0)
	assert_almost_eq(
		_fight.body.pos + first,
		_moves.wreck_at + Vector2(0, -KrumpEject.UP_M),
		Vector2(0.001, 0.001)
	)
	assert_eq(KrumpEject.lift(_fight, _moves, KrumpEject.FRAMES), Vector2.ZERO, "down")
	var mid: Vector2 = KrumpEject.lift(_fight, _moves, KrumpEject.FRAMES / 2)
	assert_lt(mid.y, 0.0, "in the air")
