extends GutTest
## An assisted swing can leave people behind. Surviving workers and their
## changes to machinery persist if Rivet has to restart from a checkpoint.


func _on_pier(id: int) -> YardRunner:
	var f := YardRunner.new()
	f.latest = id
	f.floor_id = id
	f.p = f.map.at(id).place(f.tick) + Vector2(102., 0.)
	return f


func test_sabotage_waits_for_movement_and_survives_a_restore() -> void:
	var f := YardRunner.new()
	var c := YardControl.new()
	for i: int in 120:
		f.advance(c)
	assert_eq(f.rescue.start, -1)
	assert_eq(f.rescue.blast, -1)
	c.dir = 1.
	c.hook = true
	while f.p.x < f.rescue.pickup(f).x and f.tick < 300:
		f.advance(c)
	assert_gt(f.rescue.start, 120)
	assert_gt(f.rescue.blast, f.rescue.start)
	assert_gt(f.rescue.key, f.rescue.blast)
	assert_eq(f.rescue.count(), 1)
	var initial := f.rescue.key
	f.wipe(false)
	f.restore()
	assert_eq(f.rescue.count(), 1)
	assert_eq(f.rescue.key, initial)


func test_remote_rescue_needs_a_key_and_a_gold_throw() -> void:
	for case: int in 3:
		var f := _on_pier(4)
		var deck := f.map.at(4)
		f.p.x = deck.origin.x + deck.width - 74.
		f.v.x = f.SPEED
		var c := YardControl.new()
		c.hook = true
		c.dir = 1.
		if case > 0:
			f.rescue.key = 0
		for i: int in 128:
			c.jump = case != 1 and f.line.enabled and f.line.angle >= f.line.SNAP
			f.advance(c)
			if f.thrust > 0:
				break
		assert_eq(f.line.swings, 1)
		assert_eq(f.rescue.remote, int(case == 2))
		assert_true(f.coins.sealed.is_empty())
		assert_eq(f.rescue.count(), int(case == 2))


func test_lower_rescue_after_a_gold_throw_cannot_duplicate_a_survivor() -> void:
	var f := _on_pier(4)
	f.rescue.key = 0
	f.line.at = 4
	f.line.release = f.tick
	f.rescue.advance(f)
	assert_eq(f.rescue.remote, 1)
	f.floor_id = -1
	f.p = f.map.at(4).lower()
	f.advance(YardControl.new())
	assert_eq(f.coins.sealed.size(), 1)
	assert_eq(f.rescue.count(), 1)
	assert_eq(f.rescue.saved[4], 0)


func test_final_train_crew_only_isolates_the_last_press_and_the_cut_holds_on_restore() -> void:
	var f := _on_pier(33)
	var r := f.rescue
	f.tick = 59
	f.p.x = f.map.at(33).press()
	r.saved[17] = 4
	r.signal_breaker(f)
	assert_eq(r.relay, -1)
	r.saved[30] = 15
	r.signal_breaker(f)
	assert_eq(r.relay, 59)
	assert_false(r.isolated(33, 100))
	f.tick = 101
	assert_true(r.isolated(33, 101))
	assert_false(r.isolated(26, 101))
	YardFooting.hit(f)
	assert_eq(f.hearts, 3)
	f.checkpoint = 33
	f.restore()
	assert_true(r.isolated(33, f.tick))


func test_abandoning_the_last_train_leaves_the_live_press_in_the_way() -> void:
	var f := _on_pier(33)
	f.tick = 101
	f.p.x = f.map.at(33).press()
	f.rescue.signal_breaker(f)
	YardFooting.hit(f)
	assert_eq(f.hearts, 2)
	assert_eq(f.presses, 1)
