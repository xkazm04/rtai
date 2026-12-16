extends GutTest

const Inspector := preload("res://dev/field/shift/pilot.gd")


func test_shift_interviews_the_crew_and_proves_the_forgery_without_debt() -> void:
	var c := ShiftCase01.new()
	var inspector := Inspector.new()
	while c.outcome.is_empty() and c.tick < 10800:
		c.advance(inspector.read(c))
	assert_eq(c.outcome, &"win")
	assert_gte(c.tick, 3600)
	assert_eq(c.count, 3)
	assert_true(c.quay.open)
	assert_false(c.debt)
	assert_gte(c.signer, 0)
	assert_gt(c.quay.travelled, 0.)


func test_a_second_false_statement_locks_the_gate_after_a_warning() -> void:
	var c := ShiftCase01.new()
	_reply(c, 0)
	_reply(c, 1)
	assert_true(c.warned)
	assert_true(c.outcome.is_empty())
	_reply(c, 1)
	_reply(c, 0)
	assert_false(c.quay.open)
	assert_eq(c.outcome, &"loss")


func _reply(c: ShiftCase01, row: int) -> void:
	var input := ShiftCommand01.new()
	for i: int in 10:
		c.advance(input)
	input.row = row
	input.press = true
	c.advance(input)


func test_linking_each_party_member_three_times_frees_daystar() -> void:
	var battle := CloudBattle03.new()
	var pilot := CloudPilot03.new()
	while battle.outcome.is_empty() and battle.tick < 10800:
		pilot.decide(battle)
		battle.advance(pilot.option, pilot.tap)
	assert_eq(battle.outcome, &"win")
	assert_gte(battle.tick, 3600)
	assert_true(battle.healed)
	for link: int in battle.tuned:
		assert_eq(link, 3)
	assert_gt(battle.hp[battle.FOE], 0)
	assert_gt(battle.guards, 0)
	assert_gt(battle.strikes, 0)
	assert_gt(battle.volleys, 0)


func test_waiting_in_the_command_menu_preserves_initiative() -> void:
	var battle := CloudBattle03.new()
	var actor: int = battle.actor
	var order: Array[int] = battle.watch.order.duplicate()
	for i: int in 1000:
		battle.advance(-1, false)
	assert_eq(battle.actor, actor)
	assert_eq(battle.watch.order, order)
	assert_eq(battle.volleys, 0)
	assert_true(battle.outcome.is_empty())


func test_air_mail_pilot_flies_alternate_gates_and_finishes_cleanly() -> void:
	var f := MailFlight.new()
	var pilot := MailPilot.new()
	var input := MailControls.new()
	while f.outcome.is_empty() and f.tick <= f.DEADLINE:
		pilot.steer(f, input)
		f.advance(input)
	assert_eq(f.outcome, &"win")
	assert_gte(f.tick, 3600)
	assert_eq(f.hits, MailChart.STOPS.size())
	assert_gt(f.express, 0)
	assert_gt(f.burned, 0)
	assert_gt(f.slowed, 0)


func test_air_mail_requires_steering() -> void:
	var f := MailFlight.new()
	var input := MailControls.new()
	while f.outcome.is_empty() and f.tick <= f.DEADLINE:
		f.advance(input)
	assert_eq(f.outcome, &"loss")
	assert_gt(f.missed, 0)


func test_a_nearer_gold_fork_cannot_cancel_a_valid_blue_hit() -> void:
	var index: int = 2
	var point: Vector3 = MailChart.target(index).lerp(MailChart.target(index, true), .51)
	assert_false(MailChart.near(index, point))
	assert_true(MailChart.near(index, MailChart.target(index, true)))


func test_a_single_timed_roll_earns_bonus_and_costs_no_ring() -> void:
	var pilot := MailPilot.new()
	var input := MailControls.new()
	var normal := MailFlight.new()
	var trick := MailFlight.new()
	while normal.index == 0 and normal.tick < 600:
		pilot.steer(normal, input)
		var frames: float = (normal.p.z - MailChart.STOPS[0].z) / normal.speed * 60.
		normal.advance(input)
		input.roll = frames < 28.
		trick.advance(input)
	assert_eq(normal.index, 1)
	assert_eq(trick.index, 1)
	assert_eq(trick.roll.attempts, 1)
	assert_eq(trick.roll.landed, 1)
	assert_eq(trick.score, normal.score + MailRoll.BONUS)
	assert_gte(trick.energy, normal.energy)


func test_flare_changes_the_battle_forecast_only_before_the_first_cast() -> void:
	var battle := CloudBattle03.new()
	assert_eq(battle.tell(), CloudBattle03.Action.DIVE)
	battle.advance(-1, false, true)
	assert_false(battle.flight.active)
	for i: int in CloudFlight03.ASK:
		battle.advance(-1, false)
	battle.advance(-1, false, true)
	assert_true(battle.flight.active)
	assert_eq(battle.tell(), CloudBattle03.Action.LANCE)
	battle.advance(CloudBattle03.Action.LINK, true)
	assert_eq(battle.stage, CloudBattle03.Stage.CAST)
	battle.advance(-1, false, true)
	assert_true(battle.flight.active)
