extends GutTest
## n36 testmenu: one range post's readout (RangePost settle / due / stand) and its text (RangeRead).


func before_all() -> void:
	TranslationServer.add_translation(preload("res://data/loc/en.po"))


func test_lines_read_the_post() -> void:
	var post: RangePost = RangePost.new(&"robot_thug", Vector2.ZERO)
	assert_eq(Array(RangeRead.lines(post)), ["Robot thug"])
	post.last_damage = 2.4
	post.last_type = &"rend"
	post.last_rating = TypeHint.EFFECTIVE
	post.last_bearing = -1.0
	post.last_ttk_s = 1.25
	post.last_kill_hits = 4
	post.rear = true
	assert_eq(
		Array(RangeRead.lines(post)),
		[
			"Robot thug  (back turned)",
			"2.40 rend, rear",
			"EFFECTIVE",
			"killed in 1.25 s, 4 hits",
		]
	)
	post.last_kill_hits = 1
	post.last_lethal = true
	assert_eq(RangeRead.lines(post)[1], "2.40+ rend, rear")
	assert_eq(RangeRead.lines(post)[3], "killed by one hit")


func test_a_pause_in_the_hits_restarts_the_kill_clock() -> void:
	var post: RangePost = RangePost.new(&"robot_thug", Vector2.ZERO)
	var h: Fighter = Fighter.make(Fighter.Kind.GUARD, 1, Vector2.ZERO, 3.0)
	post.stand(h)
	var read: Callable = func(_f: Fighter, _w: StringName, _d: Vector2) -> int: return 0
	post.note(&"pistol", Vector2.UP)
	h.hp = 2.0
	assert_false(post.settle(10, read))
	post.note(&"pistol", Vector2.UP)
	h.hp = 1.0
	assert_false(post.settle(10 + RangePost.GAP_TICKS + 1, read))
	post.note(&"plasma_sword", Vector2.UP)
	h.hp = 0.0
	assert_true(post.settle(10 + RangePost.GAP_TICKS + 31, read))
	assert_almost_eq(post.last_ttk_s, 30.0 * SimClock.TICK_DT, 0.0001)
	assert_eq(post.last_kill_hits, 2)
	assert_eq(post.last_damage, 1.0)
	assert_eq(post.last_type, &"plasma")
	assert_true(post.last_lethal)
	assert_true(post.due(10 + RangePost.GAP_TICKS + 31 + 150, 150))


func test_post_edges_settle_once_and_keep_the_clock_at_the_gap() -> void:
	var read: Callable = func(_f: Fighter, _w: StringName, _d: Vector2) -> int: return 0
	var empty: RangePost = RangePost.new(&"swat", Vector2.ZERO)
	assert_false(empty.settle(0, read), "no fighter yet")
	var post: RangePost = RangePost.new(&"swat", Vector2.ZERO)
	var h: Fighter = Fighter.make(Fighter.Kind.GUARD, 1, Vector2.ZERO, 3.0)
	post.stand(h)
	post.note(&"pistol", Vector2.ZERO)
	h.hp = 2.0
	assert_false(post.settle(0, read))
	assert_eq(post.last_bearing, 1.0, "a directionless hit reads as frontal")
	post.note(&"pistol", Vector2.UP)
	h.hp = 1.0
	assert_false(post.settle(RangePost.GAP_TICKS, read), "exactly the gap: same engagement")
	post.note(&"pistol", Vector2.UP)
	h.hp = 0.0
	assert_true(post.settle(RangePost.GAP_TICKS + 6, read))
	assert_almost_eq(post.last_ttk_s, float(RangePost.GAP_TICKS + 6) * SimClock.TICK_DT, 0.0001)
	assert_eq(post.last_kill_hits, 3)
	assert_false(post.settle(RangePost.GAP_TICKS + 7, read), "a death settles once")
	var died: int = post.died_tick
	assert_false(post.due(died + 9, 10))
	assert_true(post.due(died + 10, 10))
	var kill_at_zero: RangePost = RangePost.new(&"swat", Vector2.ZERO)
	var g: Fighter = Fighter.make(Fighter.Kind.GUARD, 2, Vector2.ZERO, 1.0)
	kill_at_zero.stand(g)
	g.hp = 0.0
	assert_true(kill_at_zero.settle(0, read), "an unhit death (a burn tick) settles too")
	assert_true(kill_at_zero.due(10, 10), "died at tick 0 is due 10 ticks later")
	post.stand(Fighter.make(Fighter.Kind.GUARD, 3, Vector2.ZERO, 3.0))
	assert_eq(post.struck_tick, -1, "a fresh dummy is unstruck (it turns to face Rivet)")
	assert_eq(post.life_hits, 0)
	assert_eq(post.last_kill_hits, 3, "the readout survives the respawn")
