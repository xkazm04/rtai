extends GutTest


func _foe(id: int, pos: Vector2, busy: bool = false, hp: float = 1.0) -> PlayWatchRules.Foe:
	var f: PlayWatchRules.Foe = PlayWatchRules.Foe.new()
	f.id = id
	f.kind = "brawler"
	f.pos = pos
	f.hp = hp
	f.busy = busy
	return f


func _of(rules: PlayWatchRules, kind: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for e: Dictionary in rules.episodes:
		if e["kind"] == kind:
			out.append(e)
	return out


func _run(
	rules: PlayWatchRules, from: int, to: int, foes: Array[PlayWatchRules.Foe], hp: float = 10.0
) -> void:
	for t: int in range(from, to):
		rules.step(t, Vector2.ZERO, hp, foes, 0)


func test_a_foe_standing_in_reach_doing_nothing_is_one_idle_episode() -> void:
	var rules: PlayWatchRules = PlayWatchRules.new()
	_run(rules, 0, 400, [_foe(1, Vector2(1.5, 0.0))])
	var idle: Array[Dictionary] = _of(rules, "idle_in_reach")
	assert_eq(idle.size(), 1, "one episode for one stretch")
	var ticks: int = idle[0]["ticks"]
	var foe: String = idle[0]["foe"]
	assert_eq(ticks, 399, "it grows while the foe stays idle")
	assert_eq(foe, "brawler")


func test_a_foe_that_swings_or_moves_is_never_idle() -> void:
	var rules: PlayWatchRules = PlayWatchRules.new()
	for t: int in range(0, 400):
		var busy: bool = t % 120 == 0
		rules.step(t, Vector2.ZERO, 10.0, [_foe(1, Vector2(1.5, 0.0), busy)], 0)
	var walker: PlayWatchRules = PlayWatchRules.new()
	for t: int in range(0, 400):
		walker.step(t, Vector2.ZERO, 10.0, [_foe(1, Vector2(1.0 + 0.002 * t, 0.0))], 0)
	assert_eq(_of(rules, "idle_in_reach").size(), 0)
	assert_eq(_of(walker, "idle_in_reach").size(), 0)


func test_rivet_losing_health_resets_the_foes_in_reach() -> void:
	var rules: PlayWatchRules = PlayWatchRules.new()
	for t: int in range(0, 400):
		var hp: float = 10.0 - floorf(t / 100.0)
		rules.step(t, Vector2.ZERO, hp, [_foe(1, Vector2(1.2, 0.0))], 0)
	assert_eq(
		_of(rules, "idle_in_reach").size(), 0, "a foe that hurts Rivet without a timer is not idle"
	)


func test_a_far_foe_standing_by_a_wall_is_stuck_at_the_wall() -> void:
	var rules: PlayWatchRules = PlayWatchRules.new()
	rules.solids = [Rect2(Vector2(9.6, -2.0), Vector2(1.0, 4.0))]
	_run(rules, 0, 360, [_foe(2, Vector2(9.0, 0.0))])
	var stuck: Array[Dictionary] = _of(rules, "still_out_of_reach")
	assert_eq(stuck.size(), 1)
	var at_wall: bool = stuck[0]["at_wall"]
	assert_true(at_wall)


func test_ten_seconds_of_nothing_is_quiet_and_a_shot_breaks_it() -> void:
	var rules: PlayWatchRules = PlayWatchRules.new()
	var none: Array[PlayWatchRules.Foe] = []
	_run(rules, 0, 700, none)
	assert_eq(_of(rules, "quiet").size(), 1)
	var row: Dictionary = rules.summary()["quiet"]
	var count: int = row["count"]
	assert_eq(count, 1, "the summary counts it")
	var busy: PlayWatchRules = PlayWatchRules.new()
	for t: int in range(0, 700):
		busy.step(t, Vector2.ZERO, 10.0, none, 1 if t % 300 == 0 else 0)
	assert_false(busy.summary().has("quiet"))


func test_episodes_are_capped() -> void:
	var rules: PlayWatchRules = PlayWatchRules.new()
	for i: int in range(PlayWatchRules.MAX_EPISODES + 5):
		rules.episodes.append({"kind": "quiet", "ticks": 1})
	var none: Array[PlayWatchRules.Foe] = []
	_run(rules, 0, 700, none)
	assert_eq(rules.episodes.size(), PlayWatchRules.MAX_EPISODES + 5, "nothing past the cap")
	assert_eq(rules.dropped, 1, "the quiet stretch is counted as dropped")


func test_a_foe_pressed_to_a_wall_just_out_of_reach_is_stuck_but_one_standing_free_is_not() -> void:
	var walled: PlayWatchRules = PlayWatchRules.new()
	walled.solids = [Rect2(Vector2(2.9, -2.0), Vector2(1.0, 4.0))]
	_run(walled, 0, 360, [_foe(3, Vector2(2.7, 0.0))])
	assert_eq(_of(walled, "still_out_of_reach").size(), 1, "2.7 m away (1.8 m gap), at a wall")
	var free: PlayWatchRules = PlayWatchRules.new()
	_run(free, 0, 360, [_foe(3, Vector2(2.7, 0.0))])
	assert_eq(
		_of(free, "still_out_of_reach").size(), 0, "the same gap in the open: a foe may hold there"
	)


func test_the_longest_stretch_is_kept_below_the_line_too() -> void:
	var rules: PlayWatchRules = PlayWatchRules.new()
	_run(rules, 0, 100, [_foe(1, Vector2(1.5, 0.0))])
	assert_eq(_of(rules, "idle_in_reach").size(), 0, "100 ticks is no episode")
	assert_eq(rules.longest["idle_in_reach"], 99, "but it is the longest idle seen")
	assert_eq(rules.longest["quiet"], 99)


func test_foes_walking_about_without_a_blow_for_ten_seconds_is_quiet() -> void:
	var rules: PlayWatchRules = PlayWatchRules.new()
	for t: int in range(0, 700):
		var x: float = 6.0 + 2.0 * sin(t * 0.05)
		rules.step(t, Vector2.ZERO, 10.0 + t * 0.01, [_foe(1, Vector2(x, 0.0))], 0)
	assert_eq(_of(rules, "quiet").size(), 1, "a walk and Rivet's regen are not the fight")
	assert_eq(_of(rules, "still_out_of_reach").size(), 0, "but the foe is not still")
