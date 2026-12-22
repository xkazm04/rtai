extends GutTest
## n43 run: the act map is one drawing per seed, every column asks three different things at three
## stakes, and a lane reaches its neighbours only.

const EVERY: int = 5
const ACTS: int = 4

var places: Array[StringName] = [&"a", &"b", &"c", &"d", &"e", &"f", &"g", &"h"]


func _map(seed_value: int) -> RouteMap:
	return RouteMap.new(RngRegistry.new(seed_value), places, EVERY, RouteTable.shared())


func _text(map: RouteMap, wave: int) -> String:
	var rows: Array[Dictionary] = []
	for block: RouteBlock in map.column(wave):
		rows.append(block.to_dict())
	return str(rows)


func test_a_seed_is_one_map_whatever_is_looked_at_first() -> void:
	var a: RouteMap = _map(7)
	var b: RouteMap = _map(7)
	var other: RouteMap = _map(8)
	var late: String = _text(b, 13)
	var differs: bool = false
	for wave: int in range(1, EVERY * ACTS + 1):
		assert_eq(_text(a, wave), _text(b, wave))
		differs = differs or _text(a, wave) != _text(other, wave)
	assert_eq(_text(a, 13), late)
	assert_true(differs)


func test_the_first_block_and_every_boss_stand_alone() -> void:
	var map: RouteMap = _map(3)
	for wave: int in range(1, EVERY * ACTS + 1):
		var column: Array[RouteBlock] = map.column(wave)
		var alone: bool = wave == 1 or wave % EVERY == 0
		assert_eq(column.size(), 1 if alone else 3)
		assert_eq(column[0].boss, wave % EVERY == 0)


func test_every_column_has_the_three_stakes_and_three_questions() -> void:
	for seed_value: int in range(1, 9):
		var map: RouteMap = _map(seed_value)
		for wave: int in range(2, EVERY * ACTS):
			if wave % EVERY == 0:
				continue
			var goals: Dictionary[StringName, bool] = {}
			var stakes: Dictionary[StringName, bool] = {}
			var where: Dictionary[StringName, bool] = {}
			for block: RouteBlock in map.column(wave):
				goals[block.goal.id] = true
				stakes[block.stake] = true
				where[block.place] = true
				assert_gte(wave, maxi(block.goal.from_wave, block.crowd.from_wave))
				_in_stake(block)
			assert_eq(stakes.size(), 3)
			assert_eq(where.size(), 3)
			assert_eq(goals.size(), 3, "seed %d wave %d" % [seed_value, wave])


func _in_stake(block: RouteBlock) -> void:
	for stake: RouteTable.Stake in RouteTable.shared().stakes:
		if stake.id == block.stake:
			assert_between(block.risk(), stake.risk_min, stake.risk_max)
			assert_true(stake.rewards.has(block.reward.id))


func test_a_lane_reaches_its_neighbours() -> void:
	var map: RouteMap = _map(5)
	assert_eq(map.reach(2, -1).size(), 3)
	assert_eq(map.reach(3, 0).size(), 2)
	assert_eq(map.reach(3, 1).size(), 3)
	assert_eq(map.reach(3, 2).size(), 2)
	assert_eq(map.reach(EVERY, 2).size(), 1)
	for block: RouteBlock in map.reach(3, 0):
		assert_lt(block.lane, 2)


func test_neighbouring_columns_never_share_a_place() -> void:
	var map: RouteMap = _map(11)
	for wave: int in range(2, EVERY * ACTS):
		for a: RouteBlock in map.column(wave):
			for b: RouteBlock in map.column(wave + 1):
				if (wave - 1) / EVERY == wave / EVERY:
					assert_ne(a.place, b.place)
