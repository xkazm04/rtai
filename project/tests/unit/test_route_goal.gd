extends GutTest
## n43 run: when a goal lets the next group in, and what a wave does to the bots' eyes.


class Body:
	extends Fighter

	func _init(hp_left: float) -> void:
		hp = hp_left
		max_hp = 10.0


func _wave(goal_id: StringName, size: int) -> RouteLiveWave:
	var block: RouteBlock = RouteBlock.new()
	block.wave = 7
	block.crowd = RouteTable.shared().crowd(&"beat")
	block.goal = RouteTable.shared().goal(goal_id)
	var roster: Array[StringName] = []
	for i: int in size:
		roster.append(&"patrol_cop")
	return RouteLiveWave.new(roster, size, RouteGoal.new(block))


func _enter(wave: RouteLiveWave, tick: int, alive: int) -> int:
	var count: int = wave.goal.release(wave, tick)
	wave.start_tick = tick
	wave.members.clear()
	for i: int in count:
		wave.members.append(Body.new(10.0 if i < alive else 0.0))
	return count


func test_a_clear_wave_comes_at_once() -> void:
	var wave: RouteLiveWave = _wave(&"clear", 12)
	assert_eq(_enter(wave, 100, 12), 12)


func test_a_group_comes_on_its_clock() -> void:
	var wave: RouteLiveWave = _wave(&"caller", 12)
	var gap: int = wave.goal.rule().gap_ticks
	assert_eq(_enter(wave, 100, 6), 6)
	assert_eq(wave.goal.release(wave, 100 + gap - 1), 0)
	assert_eq(wave.goal.release(wave, 100 + gap), wave.goal.rule().group)
	assert_eq(wave.goal.groups, 1)
	assert_eq(wave.goal.release(wave, 101 + gap), 0)


func test_a_lull_calls_the_next_group_early() -> void:
	var wave: RouteLiveWave = _wave(&"caller", 12)
	assert_eq(_enter(wave, 100, RouteGoal.LULL), 6)
	assert_eq(wave.goal.release(wave, 110), wave.goal.rule().group)
	assert_eq(wave.goal.release(wave, 111), 0, "one breath between two groups")


func test_nobody_comes_once_it_is_met() -> void:
	var wave: RouteLiveWave = _wave(&"hold", 12)
	assert_eq(_enter(wave, 0, 6), 6)
	assert_true(wave.goal.endless())
	var time: int = wave.goal.rule().seconds * SimClock.TICK_RATE
	assert_false(wave.goal.step(wave, time - 1))
	assert_true(wave.goal.step(wave, time))
	assert_false(wave.goal.endless())
	assert_eq(wave.goal.release(wave, time + 1000), 0)
	assert_true(wave.goal.won())


func test_the_guns_are_silent_when_both_are_wrecks() -> void:
	var wave: RouteLiveWave = _wave(&"guns", 12)
	assert_gt(_enter(wave, 0, 7), 0)
	wave.goal.marked.assign(wave.members.slice(0, 2))
	assert_eq(wave.goal.marks_left(), 2)
	wave.goal.marked[0].hp = 0.0
	assert_false(wave.goal.step(wave, 5))
	wave.goal.marked[1].hp = 0.0
	assert_true(wave.goal.step(wave, 6))
