extends GutTest
## n40 --squad-n40: the rocket trooper holds his launch while a mate is in the rocket's flight
## (SquadRocketHold), and calls it off when the hold runs out.

var map: GuardRouteMap = GuardRouteMap.new(Rect2(-40, -30, 80, 60), [], null, 0.45)


func _pit() -> EnemyPit:
	var pit: EnemyPit = ArenaSquad.new(map).pit
	pit.tactics = SquadTactics.new()
	pit.tactics.n40 = SquadN40.new()
	return pit


func _agent(id: int, kind: StringName, at: Vector2) -> EnemyAgent:
	var e: EnemyAgent = EnemyAgent.make(id, EnemyRoster.shipped().archetype(kind), at)
	return e


func test_a_mate_in_the_flight_holds_the_launch_then_calls_it_off() -> void:
	var pit: EnemyPit = _pit()
	var trooper: EnemyAgent = _agent(1, &"rocket_trooper", Vector2.ZERO)
	var mate: EnemyAgent = _agent(2, &"patrol_cop", Vector2(6, 0.2))
	pit.agents = [trooper, mate]
	var h: Fighter = Fighter.make(Fighter.Kind.GUARD, 1, Vector2.ZERO, 100.0)
	var target: Vector2 = Vector2(14, 0)
	for i: int in SquadRocketHold.MAX_HOLD:
		assert_true(SquadN40.holds_rocket(trooper, h, pit, target))
		assert_eq(h.tell_left, 1, "he keeps aiming")
	trooper.token = true
	assert_true(SquadN40.holds_rocket(trooper, h, pit, target), "the hold ran out: no round")
	assert_false(trooper.token)
	assert_eq(pit.tactics.n40.rocket.dropped, 1)


func test_a_clear_flight_launches_and_off_changes_nothing() -> void:
	var pit: EnemyPit = _pit()
	var trooper: EnemyAgent = _agent(1, &"rocket_trooper", Vector2.ZERO)
	var mate: EnemyAgent = _agent(2, &"patrol_cop", Vector2(6, 5))
	pit.agents = [trooper, mate]
	var h: Fighter = Fighter.make(Fighter.Kind.GUARD, 1, Vector2.ZERO, 100.0)
	assert_false(SquadN40.holds_rocket(trooper, h, pit, Vector2(14, 0)))
	mate.pos = Vector2(6, 0.2)
	pit.tactics.n40 = null
	assert_false(SquadN40.holds_rocket(trooper, h, pit, Vector2(14, 0)))
