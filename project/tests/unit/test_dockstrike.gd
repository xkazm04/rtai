extends GutTest

const R = DockPiece08.Role
const C = DockOrders08.Card
const Input08 = preload("res://dev/field/dock/input.gd")


func test_spending_reserves_capacity_and_only_pays_for_successful_orders() -> void:
	var s := DockFront08.new()
	s.money = 1000
	for i: int in 4:
		s.ops.action(s, C.PAIR)
	var rest: int = s.money
	assert_eq(rest, 1000 - 4 * s.PRICE[C.PAIR])
	s.ops.action(s, C.CANNON)
	assert_eq(s.money, rest)
	assert_eq(s.bench.size(), 4)
	for i: int in DockOrders08.TIME[C.PAIR]:
		s.ops.produce(s)
	assert_eq(s.force_size(), 9)
	assert_eq(s.bench.size(), 3)
	s.ops.action(s, C.GUN)
	s.ops.place(s, s.units[0].at)
	assert_eq(s.money, rest)
	assert_eq(s.shelters, 0)
	s.ops.place(s, Vector2(184, 250))
	assert_eq(s.money, rest - s.PRICE[C.GUN])
	assert_eq(s.shelters, 1)
	assert_false(s.grid.allowed(Vector2(184, 250)))


func test_capture_extends_territory_and_held_pump_pays_over_time() -> void:
	var s := DockFront08.new()
	var site := Vector2(561, 203)
	assert_false(s.ops.buildable(s, site))
	for p: DockPiece08 in s.units:
		if p.mobile():
			p.hp = 0
	var scout: DockPiece08 = s.put(R.SCOUT, Vector2(608, 236))
	for i: int in 180:
		s.advance()
	assert_eq(s.pumps[0], 1)
	assert_eq(s.money, 125 + 3 * 3 + 4)
	assert_true(s.ops.buildable(s, site))
	scout.hp = 0
	for i: int in 60:
		s.advance()
	assert_eq(s.pumps[0], 1)
	assert_eq(s.money, 145)


func test_emp_does_not_stun_allies_or_spend_twice() -> void:
	var s := DockFront08.new()
	var blue: DockPiece08 = s.put(R.SCOUT, Vector2(641, 265))
	var red: DockPiece08 = s.put(R.MARINE, Vector2(642, 295))
	s.ops.action(s, C.EMP)
	s.ops.place(s, blue.at)
	assert_eq(blue.stun, 0)
	assert_eq(red.stun, 238)
	s.ops.action(s, C.EMP)
	s.ops.place(s, s.units[1].at)
	assert_eq(s.pulses, 1)
	assert_eq(s.units[1].stun, 0)
	assert_eq(s.ops.cost(s, C.EMP), &"DOCK__RECHARGE")
	s.tick = DockOrders08.REBOOT
	assert_eq(s.ops.cost(s, C.EMP), &"")


func test_cover_intercepts_frontal_rounds_but_not_flanking_fire() -> void:
	var s := DockFront08.new()
	var bot: DockPiece08 = s.units[3]
	var wall: DockPiece08 = s.units[2]
	var start := Vector2(499, 224)
	assert_eq(s.grid.intercept(start, bot, s.units), wall)
	assert_eq(s.grid.intercept(Vector2(277, 350), bot, s.units), bot)
	wall.hp = 0
	assert_eq(s.grid.intercept(start, bot, s.units), bot)


func test_artillery_can_be_dodged_and_outlives_the_shooter() -> void:
	var s := DockFront08.new()
	var enemy := s.put(R.TRUCK, Vector2(555, 228))
	var bot := s.put(R.SCOUT, Vector2(436, 219))
	var slow := s.put(R.BREACH, Vector2(446, 209))
	enemy.focus = bot.id
	s.fire.attack(s, enemy)
	bot.at += Vector2(0, 142)
	enemy.hp = 0
	for i: int in 60:
		s.tick += 1
		s.fire.step(s)
	assert_eq(bot.fraction(), 1.)
	assert_lt(slow.fraction(), 1.)


func test_navigation_takes_both_scouts_around_their_wall_to_the_north_pump() -> void:
	var s := DockFront08.new()
	for p: DockPiece08 in s.units:
		if p.hostile() and p.mobile():
			p.hp = 0
	assert_eq(s.ops.choose(s, Rect2(344, 285, -120, -130)), 2)
	var group := s.ops.group(s)
	s.ops.issue(s, Vector2(599, 230))
	var clipped: int = 0
	for i: int in 238:
		s.advance()
		for p: DockPiece08 in group:
			if not s.grid.allowed(p.at):
				clipped += 1
	assert_eq(clipped, 0)
	for p: DockPiece08 in group:
		assert_gt(p.at.x, 565.)


func test_zoom_anchor_and_live_pointer_selection_agree_at_widescreen() -> void:
	var s := DockFront08.new()
	var ui := Input08.new()
	var target: DockPiece08 = s.units[3]
	var world: Vector2 = target.center()
	ui.scope.wheel(1., world)
	for i: int in 15:
		ui.scope.manual(world, false)
	assert_true(ui.scope.project(world).is_equal_approx(world))
	var display: Vector2 = world * 1.35 + Vector2(96, 0)
	var pos: Vector2 = ui.local(display, Vector2(1920, 1080))
	assert_true(pos.is_equal_approx(world))
	ui._down(s, pos)
	ui._up(s, pos)
	var chosen: Array[DockPiece08] = s.ops.group(s)
	assert_eq(chosen.size(), 1)
	assert_eq(chosen[0], target)


func test_commanding_the_radio_or_losing_the_forge_finishes_once() -> void:
	var s := DockFront08.new()
	s.ops.all(s)
	s.ops.issue(s, s.units[1].at, 1)
	assert_eq(s.units[3].focus, 1)
	s.units[1].hp = 0
	s.advance()
	assert_eq(s.outcome, &"win")
	s.units[0].hp = 0
	s.advance()
	assert_eq(s.tick, 1)
	assert_eq(s.outcome, &"win")
	s = DockFront08.new()
	s.units[0].hp = 0
	s.advance()
	assert_eq(s.outcome, &"loss")


func test_pilot_fights_with_standard_orders_and_reaches_the_radio() -> void:
	var s := DockFront08.new()
	var bot := DockPilot08.new()
	while s.outcome.is_empty() and s.tick < s.END:
		bot.play(s)
		s.advance()
	assert_eq(s.outcome, &"win")
	assert_between(s.tick, 3600, s.END)
	assert_gt(s.shelters, 0)
	assert_gt(s.pulses, 1)
	assert_gt(s.prevented, 0)
	assert_gt(s.scraps, 60)
	assert_gt(s.losses, 0)
	var radio: int = s.report()["radio"]
	assert_eq(radio, 0)


func test_a_column_steers_around_the_pier_without_stacking_on_one_point() -> void:
	var s := DockFront08.new()
	for p: DockPiece08 in s.units:
		if p.mobile() and p.hostile():
			p.hp = 0
	s.ops.all(s)
	s.ops.issue(s, Vector2(649, 386))
	var blocked := 0
	var stacked := 0
	for i: int in 410:
		s.advance()
		for a: DockPiece08 in s.ops.group(s):
			if not s.grid.allowed(a.at):
				blocked += 1
			for b: DockPiece08 in s.ops.group(s):
				if a.id < b.id and a.at.distance_to(b.at) < (a.radius() + b.radius()) * .65:
					stacked += 1
	assert_eq(blocked, 0)
	assert_lt(stacked, 8)
	for unit: DockPiece08 in s.ops.group(s):
		assert_gt(unit.at.x, 494.)
