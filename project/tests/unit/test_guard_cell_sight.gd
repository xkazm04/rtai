extends GutTest
## wk 04 AI-16: quest 1's guards under --city-cover see through StageCells.first_solid
## (GuardCellSight): a wall between a guard and Rivet starts no tell and no burst, the guard
## routes round it to a clear line, and a clear line keeps today's timing.

const BOUNDS: Rect2 = Rect2(-30, -30, 60, 60)
const TARGET: Vector2 = Vector2(0.5, 8.5)

var tuning: CombatTuning = CombatTuning.shipped()


class Wall:
	extends PlantedCells

	var on: bool = true

	func solid(x: int, y: int) -> bool:
		return on and y == 3 and x >= -6 and x < 6


func _guard(cells: StageCells, at: Vector2) -> Fighter:
	var g: Fighter = Fighter.make(Fighter.Kind.GUARD, 1, at, tuning.human["hp"])
	g.radius_m = tuning.human["radius_m"]
	g.weapon = &"assault-rifle"
	if cells != null:
		g.pursuit = GuardPursuit.new(GuardCellSight.new(BOUNDS, cells, g.radius_m))
	return g


## Ticks of GuardBrain.step on which a round left, over `ticks`.
func _shots(g: Fighter, ticks: int) -> Array[int]:
	var rng: RandomNumberGenerator = RngRegistry.new(7).stream(&"combat")
	var out: Array[int] = []
	for t: int in ticks:
		if GuardBrain.step(g, TARGET, tuning, rng) != null:
			out.append(t)
	return out


func test_a_wall_between_starts_no_burst_and_the_guard_routes_to_a_clear_line() -> void:
	var cells: Wall = Wall.new(null)
	var g: Fighter = _guard(cells, Vector2(0.5, -2.5))
	var map: GuardCellSight = g.pursuit.route_map() as GuardCellSight
	assert_false(map.sees(g.pos, TARGET))
	var rng: RandomNumberGenerator = RngRegistry.new(3).stream(&"combat")
	var cleared: int = -1
	for t: int in 600:
		var blocked: bool = not map.sees(g.pos, TARGET)
		var burst_was: int = g.burst_left
		var shot: Shot = GuardBrain.step(g, TARGET, tuning, rng)
		if blocked:
			assert_null(shot, "no round while the line is blocked (tick %d)" % t)
			assert_true(g.burst_left <= burst_was, "no burst starts into the wall (tick %d)" % t)
		elif cleared < 0:
			cleared = t
	assert_between(cleared, 0, 599, "a clear line within 10 s by routing round the wall")


func test_a_wall_that_appears_between_pursuit_checks_starts_no_tell_or_burst() -> void:
	# GuardPursuit re-checks only every 15 ticks: the one first_solid check at the start of a tell
	# or burst is what holds fire in between.
	for told: bool in [true, false]:
		var cells: Wall = Wall.new(null)
		cells.on = false
		var g: Fighter = _guard(cells, Vector2(0.5, 1.5))
		var tell: GuardTell = GuardTell.new()
		var rng: RandomNumberGenerator = RngRegistry.new(3).stream(&"combat")
		g.cooldown = 1
		@warning_ignore("return_value_discarded")
		GuardBrain.approach(g, TARGET, tuning)  # tick 0: the pursuit sees a clear line
		cells.on = true
		g.cooldown = 0
		for t: int in 10:
			var shot: Shot = (
				tell.step(g, TARGET, tuning, rng)
				if told
				else GuardBrain.step(g, TARGET, tuning, rng)
			)
			assert_null(shot)
			assert_eq(g.tell_left, 0, "no tell into the wall (tick %d)" % t)
			assert_eq(g.burst_left, 0, "no burst into the wall (tick %d)" % t)
		cells.on = false
		var fired: Array[Shot] = []
		while fired.size() < 2:
			fired.append(
				(
					tell.step(g, TARGET, tuning, rng)
					if told
					else GuardBrain.step(g, TARGET, tuning, rng)
				)
			)
		assert_true(g.tell_left > 0 or g.burst_left > 0, "the wall gone, it fires at once")


func test_a_clear_line_keeps_todays_timing() -> void:
	var open: Wall = Wall.new(null)
	open.on = false
	var plain: Array[int] = _shots(_guard(null, Vector2(0.5, -2.5)), 600)
	var seen: Array[int] = _shots(_guard(open, Vector2(0.5, -2.5)), 600)
	assert_gt(plain.size(), 0)
	assert_eq(seen, plain)


func test_the_arena_map_blocks_wherever_first_solid_does() -> void:
	var grid: Dictionary[Vector2i, bool] = {
		Vector2i(2, 2): true, Vector2i(3, 3): true, Vector2i(-4, 1): true, Vector2i(0, -5): true
	}
	var cells: Planted = Planted.new(null)
	cells.grid = grid
	var arena_map: GuardRouteMap = GuardRouteMap.new(BOUNDS, [], cells, 0.45)
	var misses: int = 0
	for ax: int in range(-8, 9, 2):
		for by: int in range(-8, 9, 2):
			var a: Vector2 = Vector2(ax + 0.5, -7.5)
			var b: Vector2 = Vector2(by + 0.5, 7.5)
			for pair: Array in [[a, b], [Vector2(-7.5, ax + 0.5), Vector2(7.5, by + 0.5)]]:
				var p: Vector2 = pair[0]
				var q: Vector2 = pair[1]
				if cells.first_solid(p, q) != Vector2.INF and arena_map.sight_line(p, q):
					misses += 1
	# the diagonal pair (2,2)-(3,3) is the corner case: first_solid stops at the shared corner
	assert_true(cells.first_solid(Vector2(2.5, 3.5), Vector2(3.5, 2.5)) != Vector2.INF)
	assert_false(arena_map.sight_line(Vector2(2.5, 3.5), Vector2(3.5, 2.5)))
	assert_eq(misses, 0, "the body-wide arena line is never clearer than first_solid")


class Planted:
	extends PlantedCells

	var grid: Dictionary[Vector2i, bool] = {}

	func solid(x: int, y: int) -> bool:
		return grid.has(Vector2i(x, y))
