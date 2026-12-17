extends GutTest

const R = DockPiece08.Role


func test_capture_and_emp_have_independent_duration_and_mitigation() -> void:
	var s := DockFront08.new()
	assert_eq(s.battery.shell(s, 100), 18)
	s.pumps[1] = 1
	assert_eq(s.battery.shell(s, 100), 59)
	s.ops.action(s, DockOrders08.Card.EMP)
	s.ops.place(s, s.units[1].at)
	assert_eq(s.battery.shell(s, 100), 100)
	s.tick = s.units[1].stun
	assert_eq(s.battery.shell(s, 100), 59)
	s.pumps[0] = 1
	assert_eq(s.battery.shell(s, 100), 100)
	s.pumps[1] = -1
	assert_eq(s.battery.shell(s, 100), 59)


func test_one_blind_order_cannot_bypass_the_radio_garrison() -> void:
	var s := DockFront08.new()
	s.ops.all(s)
	s.ops.issue(s, s.units[1].center(), 1)
	while not s.outcome and s.tick < s.END:
		s.advance()
	assert_eq(s.outcome, &"loss")
	assert_gt(s.battery.salvos, 1)
	assert_gt(s.battery.absorbed, 0)
	assert_gt(s.units[1].hp, 0)


func test_mortar_aim_is_locked_and_capture_stops_further_fire() -> void:
	var s := DockFront08.new()
	var scout := s.put(R.SCOUT, Vector2(996, 269))
	s.tick = 100
	s.battery.guard(s)
	assert_eq(s.fire.traces.size(), 2)
	var hp := scout.hp
	scout.at += Vector2(0, 160)
	s.pumps.fill(1)
	for i: int in 228:
		s.tick += 1
		s.fire.step(s)
		s.battery.guard(s)
	assert_eq(s.battery.salvos, 2)
	assert_eq(scout.hp, hp)
	assert_true(s.fire.traces.is_empty())


func test_both_mortar_crews_belong_to_the_live_radio() -> void:
	var s := DockFront08.new()
	for i: int in 2:
		var sight := s.battery.post(s, i) - Vector2(0, 24)
		assert_eq(s.ops.pick(s, sight, false), 1)
		assert_ne(s.ops.pick(s, sight, true), 1)
	s.units[1].hp = 0
	for i: int in 2:
		var sight := s.battery.post(s, i) - Vector2(0, 24)
		assert_ne(s.ops.pick(s, sight, false), 1)
		assert_false(s.battery.live(s, i))


func test_a_column_accepts_identical_paths_only_up_to_the_waypoint_cap() -> void:
	var s := DockFront08.new()
	s.ops.issue(s, Vector2(450, 269))
	for i: int in s.ops.WAYPOINTS + 2:
		s.ops.issue(s, Vector2(545, 251 + i * 19), -1, true)
	assert_eq(s.order_count, 1 + s.ops.WAYPOINTS)
	assert_eq(s.banner, &"DOCK__PLAN_FULL")
	for p: DockPiece08 in s.ops.group(s):
		assert_eq(p.queued.size(), s.ops.WAYPOINTS)
	s.ops.issue(s, Vector2(185, 225))
	for p: DockPiece08 in s.ops.group(s):
		assert_true(p.queued.is_empty())


func test_a_queued_target_moves_then_dies_and_the_next_move_takes_over() -> void:
	var s := DockFront08.new()
	var scout := s.units[3]
	var enemy := s.units[5]
	s.ops.select_one(s, scout.id)
	s.ops.issue(s, Vector2(460, 147))
	var mark := scout.goal
	s.ops.issue(s, enemy.at, enemy.id, true)
	s.ops.issue(s, Vector2(596, 204), -1, true)
	scout.resume_orders(s)
	assert_eq(scout.goal, mark)
	scout.at = mark
	enemy.at += Vector2(140, 62)
	scout.resume_orders(s)
	assert_eq(scout.focus, enemy.id)
	assert_lt(scout.goal.distance_to(enemy.at), 30.)
	scout.resume_orders(s)
	assert_eq(scout.queued.size(), 1)
	enemy.hp = 0
	scout.resume_orders(s)
	assert_eq(scout.focus, -1)
	assert_lt(scout.goal.distance_to(Vector2(596, 204)), 15.)
	assert_true(scout.queued.is_empty())


func test_dead_mark_is_skipped_when_order_comes_due() -> void:
	var s := DockFront08.new()
	var scout := s.units[3]
	s.ops.select_one(s, scout.id)
	s.ops.issue(s, Vector2(472, 170))
	s.ops.issue(s, s.units[5].at, 5, true)
	s.ops.issue(s, Vector2(550, 265), -1, true)
	s.units[5].hp = 0
	for i: int in 186:
		s.advance()
	assert_true(scout.queued.is_empty())
	assert_eq(scout.focus, -1)
	assert_lt(scout.at.distance_to(Vector2(550, 265)), 45.)


func test_forge_routes_a_pair_without_interrupting_a_raid() -> void:
	var s := DockFront08.new()
	s.ops.select_one(s, 3)
	var north := DockLanes08.PUMPS[0]
	s.ops.action(s, DockOrders08.Card.PAIR)
	s.ops.forge.set_flag(s, north)
	assert_true(s.grid.allowed(s.ops.forge.flag))
	for tick: int in DockOrders08.TIME[0]:
		s.ops.produce(s)
	assert_eq(s.recruits, 2)
	assert_eq(s.ops.group(s), [s.units[3]])
	var a := s.units[-1]
	var b := s.units[-2]
	assert_lt(a.goal.distance_to(north), 75.)
	assert_lt(b.goal.distance_to(north), 75.)
	assert_gt(a.goal.distance_to(b.goal), 25.)
	assert_false(a.path.is_empty())
	assert_false(b.path.is_empty())
