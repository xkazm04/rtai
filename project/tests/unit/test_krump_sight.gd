extends GutTest
## A Rivet he cannot see (KrumpSight, n37): no blow through cover but the ones that go over it,
## and after a second out of sight he falls back to the middle of the floor.

var _fight: BossFight
var _brain: BossBrain
var _sight: KrumpSight


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"krump")
	var rng: RngRegistry = RngRegistry.new(3)
	_fight = BossFight.new(spec, rng.stream(spec.rng), Vector2(10, 0))
	_brain = BossBrain.new(_fight, rng.stream(spec.rng))
	_fight.brain = _brain
	_fight.start(0)
	_sight = (_fight.moves as KrumpMoves).sight
	_sight.home = Vector2(0, 10)
	_brain.feed(_fight, Vector2(10, -4))


func test_in_sight_nothing_is_held() -> void:
	_brain.seen.los_blocked = false
	assert_false(_sight.step(_fight, _brain))
	assert_true(_fight.ready_at.is_empty())


func test_no_blow_starts_through_cover_but_the_ones_that_go_over_it() -> void:
	_brain.seen.los_blocked = true
	assert_false(_sight.step(_fight, _brain), "the first second he still rounds the cover")
	assert_eq(_fight.ready_at[&"fist_jab"], _fight.now() + 2)
	assert_eq(_fight.ready_at[&"shield_charge"], _fight.now() + 2)
	assert_false(_fight.ready_at.has(&"airstrike"), "the strike comes over cover")
	assert_false(_fight.ready_at.has(&"megaphone"))


func test_after_a_second_out_of_sight_he_falls_back_to_the_middle() -> void:
	_brain.seen.los_blocked = true
	for i: int in KrumpSight.BLIND_TICKS:
		assert_false(_sight.step(_fight, _brain))
	var from: Vector2 = _fight.body.pos
	assert_true(_sight.step(_fight, _brain))
	assert_eq(_sight.fallbacks, 1)
	var step: float = 4.6 * SimClock.TICK_DT  # the row's brain.move_mps
	assert_almost_eq(
		_fight.body.pos, from + from.direction_to(_sight.home) * step, Vector2(0.0001, 0.0001)
	)
	for i: int in 600:
		@warning_ignore("return_value_discarded")
		_sight.step(_fight, _brain)
	assert_almost_eq(
		_fight.body.pos.distance_to(_sight.home), KrumpSight.HOME_M, 0.1, "and waits there"
	)
	assert_eq(_sight.fallbacks, 1)
	_brain.seen.los_blocked = false
	assert_false(_sight.step(_fight, _brain), "he sees him again: the fight is on")
	assert_eq(_sight.blind, 0)


func test_without_a_floor_he_only_holds_his_blows() -> void:
	_sight.home = Vector2.INF
	_brain.seen.los_blocked = true
	for i: int in KrumpSight.BLIND_TICKS + 5:
		assert_false(_sight.step(_fight, _brain))


func test_the_way_round_a_wall_is_its_nearer_end_then_the_goal() -> void:
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes.append(Rect2(5, 6.7, 14, 0.6))  # the hub's wall: x 5..19 at y 7
	var hub: Vector2 = Vector2(15, 6.1)
	var middle: Vector2 = Vector2(15, 19)
	var way: Vector2 = KrumpSight.route(walls, hub, middle, 0.6)
	var east_end: Vector2 = Vector2(19 + 0.6 + KrumpSight.ROUND_M, 7.0)
	assert_almost_eq(
		way, hub.direction_to(east_end), Vector2(0.0001, 0.0001), "east: the nearer end"
	)
	assert_eq(KrumpSight.route(walls, Vector2(8, 6.1), middle, 0.6).x < 0.0, true, "west from x 8")
	var at_end: Vector2 = east_end + Vector2(0.2, -0.3)
	assert_eq(
		KrumpSight.route(walls, at_end, middle, 0.6),
		Vector2.ZERO,
		"past the end: he sees the middle"
	)
	assert_eq(
		KrumpSight.route(walls, Vector2(15, 10), middle, 0.6), Vector2.ZERO, "nothing between"
	)


func test_a_rivet_off_the_floor_is_not_shelled_and_is_waited_for_at_once() -> void:
	_brain.seen.los_blocked = true
	_sight.way = Vector2.RIGHT
	assert_true(_sight.step(_fight, _brain), "no second of hunting along the hub's wall")
	assert_eq(_fight.ready_at[&"airstrike"], _fight.now() + 2)
	assert_eq(_fight.ready_at[&"megaphone"], _fight.now() + 2)
	assert_eq(
		(_fight.moves as KrumpMoves).threat_away(Vector2.ZERO, 0.6),
		Vector2.RIGHT,
		"the bots are shown the way"
	)
