extends GutTest
## n39 --squad-tactics, round 2: a guard that loses sight searches the last seen spot
## (GuardSearch) instead of walking at Rivet's true position.

## A wall across the middle: x 0..1, y -6..6. Rivet hides on the east side of it.
var wall: Rect2 = Rect2(0, -6, 1, 12)
var map: GuardRouteMap = GuardRouteMap.new(Rect2(-20, -20, 40, 40), [wall], null, 0.45)


func before_each() -> void:
	LaunchArgs.parse([])


func after_each() -> void:
	LaunchArgs.parse()


func _guard(at: Vector2) -> Fighter:
	var rng: RandomNumberGenerator = RngRegistry.new(3).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = map
	var g: Fighter = arena.spawn_guard(at)
	g.pos = at
	g.pursuit = GuardPursuit.new(map)
	return g


func _blind(g: Fighter, rivet: Vector2, ticks: int) -> Vector2:
	var out: Vector2 = rivet
	for i: int in ticks:
		out = GuardSearch.target(g, rivet)
	return out


func test_a_guard_that_sees_him_knows_where_he_is() -> void:
	var g: Fighter = _guard(Vector2(-8, 0))
	assert_eq(GuardSearch.target(g, Vector2(-3, 0)), Vector2(-3, 0))
	assert_false(GuardSearch.searching(g))


func test_a_moment_behind_a_wall_changes_nothing() -> void:
	var g: Fighter = _guard(Vector2(-8, 0))
	assert_eq(GuardSearch.target(g, Vector2(-3, 0)), Vector2(-3, 0))
	var hidden: Vector2 = Vector2(5, 0)
	assert_eq(_blind(g, hidden, GuardSearch.LOST_TICKS), hidden, "he still hears the steps")
	assert_false(GuardSearch.searching(g))


func test_sight_lost_sends_him_to_the_last_seen_spot_then_on_along_the_heading() -> void:
	var g: Fighter = _guard(Vector2(-8, 0))
	assert_eq(GuardSearch.target(g, Vector2(-10, 5)), Vector2(-10, 5))
	assert_eq(GuardSearch.target(g, Vector2(-9, 5)), Vector2(-9, 5), "seen heading east")
	var hidden: Vector2 = Vector2(5, 3)
	var spot: Vector2 = _blind(g, hidden, GuardSearch.LOST_TICKS + 1)
	assert_eq(spot, Vector2(-9, 5), "the last seen spot, not where he is")
	assert_true(GuardSearch.searching(g))
	g.pos = Vector2(-9, 4.5)
	var next: Vector2 = GuardSearch.target(g, hidden)
	assert_almost_eq(next, Vector2(-9 + GuardSearch.LOOK_M, 5), Vector2(0.01, 0.01), "on, east")
	g.pos = next
	var side: Vector2 = GuardSearch.target(g, hidden)
	assert_almost_eq(absf(side.y - 5.0), GuardSearch.LOOK_M, 0.01, "then to his side")
	assert_almost_eq(side.x, -9.0, 0.01)
	g.pos = side
	assert_eq(GuardSearch.target(g, hidden), hidden, "nothing found: he hears him again")
	assert_false(GuardSearch.searching(g))
	assert_eq(GuardSearch.target(g, hidden), hidden, "and keeps coming, as before")


func test_no_look_spot_lies_behind_a_wall() -> void:
	var g: Fighter = _guard(Vector2(-8, 0))
	assert_eq(GuardSearch.target(g, Vector2(-4, 0)), Vector2(-4, 0))
	assert_eq(
		GuardSearch.target(g, Vector2(-3, 0)), Vector2(-3, 0), "seen heading east, at the wall"
	)
	var hidden: Vector2 = Vector2(5, 3)
	assert_eq(_blind(g, hidden, GuardSearch.LOST_TICKS + 1), Vector2(-3, 0))
	g.pos = Vector2(-3, 0)
	assert_eq(GuardSearch.target(g, hidden), Vector2(-3, 0), "5 m on is through the wall: stay")


func test_seeing_him_ends_the_search() -> void:
	var g: Fighter = _guard(Vector2(-8, 0))
	assert_eq(GuardSearch.target(g, Vector2(-3, 0)), Vector2(-3, 0))
	assert_eq(_blind(g, Vector2(5, 0), GuardSearch.LOST_TICKS + 1), Vector2(-3, 0))
	assert_eq(GuardSearch.target(g, Vector2(-5, 2)), Vector2(-5, 2), "he steps out")
	assert_false(GuardSearch.searching(g))


func test_a_search_gives_up_after_its_time() -> void:
	var g: Fighter = _guard(Vector2(-8, 0))
	assert_eq(GuardSearch.target(g, Vector2(-3, 0)), Vector2(-3, 0))
	var hidden: Vector2 = Vector2(5, 0)
	assert_eq(_blind(g, hidden, GuardSearch.GIVE_UP_TICKS), Vector2(-3, 0), "still walking there")
	assert_eq(GuardSearch.target(g, hidden), hidden)


func test_the_guard_walks_to_the_spot_and_fires_at_nothing() -> void:
	LaunchArgs.parse(["--squad-tactics=on"])
	var g: Fighter = _guard(Vector2(-8, 0))
	var tuning: CombatTuning = CombatTuning.shipped()
	var rng: RandomNumberGenerator = RngRegistry.new(3).stream(&"combat")
	assert_eq(GuardSearch.target(g, Vector2(-3, 0)), Vector2(-3, 0))
	var hidden: Vector2 = Vector2(5, 0)
	assert_eq(_blind(g, hidden, GuardSearch.LOST_TICKS), hidden)
	var shots: int = 0
	var searched: bool = false
	for i: int in 100:
		shots += int(GuardBrain.step(g, hidden, tuning, rng) != null)
		searched = searched or GuardSearch.searching(g)
	assert_true(searched)
	assert_eq(shots, 0, "no round at a spot nobody stands on")
	assert_lt(g.pos.x, 0.0, "it did not walk round the wall to where he really is")
	assert_lt(g.pos.distance_to(Vector2(-3, 0)), GuardSearch.LOOK_M + 2.0, "it went there")


func test_flag_off_the_guard_walks_at_his_true_position() -> void:
	var g: Fighter = _guard(Vector2(-8, 0))
	var tuning: CombatTuning = CombatTuning.shipped()
	var rng: RandomNumberGenerator = RngRegistry.new(3).stream(&"combat")
	for i: int in 600:
		@warning_ignore("return_value_discarded")
		GuardBrain.step(g, Vector2(5, 0), tuning, rng)
	assert_false(g.has_meta(GuardSearch.KEY), "no memory with the flag off")
	assert_gt(g.pos.x, 0.0, "round the wall, to him")
