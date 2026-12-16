extends GutTest


func test_pursuit_follows_body_clear_bend_then_heads_for_goal() -> void:
	var boxes: Array[Rect2] = [Rect2(4, -2, 2, 4)]
	var map: GuardRouteMap = GuardRouteMap.new(Rect2(-4, -7, 18, 14), boxes, null, 0.45)
	var path: BotStreetPath = BotStreetPath.new()
	var at: Vector2 = Vector2.ZERO
	var goal: Vector2 = Vector2(10, 0)
	for tick: int in 300:
		var step: Vector2 = path.toward(map, at, goal, tick)
		var next: Vector2 = at + step * 0.08
		assert_true(map.clear_line(at, next))
		at = next
		if at.distance_to(goal) < 0.1:
			break
	assert_lt(at.distance_to(goal), 0.1)
	assert_gt(map.searches, 0)


func test_no_progress_for_two_seconds_commits_a_sidestep() -> void:
	var map: GuardRouteMap = GuardRouteMap.new(Rect2(-5, -5, 20, 10), [], null, 0.45)
	var path: BotStreetPath = BotStreetPath.new()
	var goal: Vector2 = Vector2(8, 0)
	for tick: int in BotStreetPath.STUCK_TICKS:
		assert_eq(path.toward(map, Vector2.ZERO, goal, tick), Vector2.RIGHT)
	var tick: int = BotStreetPath.STUCK_TICKS
	var side: Vector2 = path.toward(map, Vector2.ZERO, goal, tick)
	assert_lt(absf(side.x), 0.1)
	assert_gt(absf(side.y), 0.9)
	assert_eq(path.toward(map, side * 0.1, goal, tick + 1), side)
	assert_eq(path.toward(map, Vector2.ZERO, goal, tick + 60), Vector2.RIGHT)


func test_player_backs_out_of_the_guard_width_kiosk_gap() -> void:
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes = [Rect2(0, 6, 34, 1), Rect2(16, 1, 4, 4), Rect2(0, -7, 34, 1)]
	var map: GuardRouteMap = GuardRouteMap.new(Rect2(0, -7, 34, 14), walls.boxes, null, 0.45)
	var path: BotStreetPath = BotStreetPath.new()
	path.clearance(map, walls.boxes, 0.6, 0.45)
	var at: Vector2 = Vector2(15.627, 5.47)
	var goal: Vector2 = Vector2(33, 0)
	for tick: int in 900:
		var move: Vector2 = path.toward(map, at, goal, tick)
		at = walls.push_out(at + move * 0.09, 0.6)
		if at.distance_to(goal) < 0.2:
			break
	assert_lt(at.distance_to(goal), 0.2)


func test_wedged_player_backs_out_when_neither_side_is_open() -> void:
	var walls: Array[Rect2] = [Rect2(-4, 0.8, 9, 2), Rect2(-4, -2.8, 9, 2)]
	var map: GuardRouteMap = GuardRouteMap.new(Rect2(-5, -5, 20, 10), walls, null, 0.45)
	var path: BotStreetPath = BotStreetPath.new()
	var move: Vector2
	for tick: int in BotStreetPath.STUCK_TICKS + 1:
		move = path.toward(map, Vector2.ZERO, Vector2(8, 0), tick)
	assert_lt(move.x, 0.0)


func test_player_leaves_loading_bay_gap_to_reach_gunner_across_cover() -> void:
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes = [Rect2(918, -7, 28, 1), Rect2(931, -5, 4, 2)]
	var map: GuardRouteMap = GuardRouteMap.new(Rect2(918, -7, 28, 14), walls.boxes, null, 0.45)
	var path: BotStreetPath = BotStreetPath.new()
	path.clearance(map, walls.boxes, 0.6, 0.45)
	var at: Vector2 = Vector2(932.5037, -5.6)
	var gunner: Vector2 = Vector2(932.5024, -2.55)
	for tick: int in 900:
		var move: Vector2 = path.toward(map, at, gunner, tick)
		at = walls.push_out(at + move * 0.09, 0.6)
		if not walls.blocks(at, gunner):
			break
	assert_false(walls.blocks(at, gunner), "Rivet must recover a firing line")


## Seed 8 wave two: a live pilot searched toward the next pickup, evicting the
## guards' route. Playback skipped that query. The third member then won a route
## slot on playback only. Exercise both eviction and a spurious cache hit.
func test_a_pilot_preview_cannot_evict_or_seed_the_squad_route_cache() -> void:
	var boxes: Array[Rect2] = [Rect2(4, -2, 2, 4)]
	var map: GuardRouteMap = GuardRouteMap.new(Rect2(-4, -7, 18, 14), boxes, null, 0.45)
	var pilot: BotStreetPath = BotStreetPath.new()
	var goal: Vector2 = Vector2(10, 0)
	var guard: PackedVector2Array = map.route(Vector2.ZERO, goal)
	var used: int = map.searches
	var aim: Vector2 = pilot.toward(map, goal, Vector2.ZERO, 1, true)
	assert_false(aim.is_zero_approx())
	assert_eq(map.searches, used)
	assert_eq(map.route(Vector2.ZERO, goal), guard)
	assert_eq(map.searches, used, "the bot's destination cannot evict a squad route")
	var another: Vector2 = Vector2(0, 1)
	assert_false(pilot.toward(map, another, goal, 2, true).is_zero_approx())
	assert_eq(map.searches, used)
	assert_false(map.route(another, goal).is_empty())
	assert_eq(map.searches, used + 1, "the bot cannot grant an extra free route")


func test_the_preview_uses_the_same_visible_bends_as_the_metered_path() -> void:
	var boxes: Array[Rect2] = [Rect2(4, -2, 2, 4)]
	var map: GuardRouteMap = GuardRouteMap.new(Rect2(-4, -7, 18, 14), boxes, null, 0.45)
	for to: Vector2 in [Vector2(12, -3), Vector2(11, 0), Vector2(1, 1), Vector2(99, 99)]:
		assert_eq(map.route(Vector2.ZERO, to, true), map.route(Vector2.ZERO, to))
