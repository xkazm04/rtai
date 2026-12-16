extends GutTest

const Courier := preload("res://dev/field/silent/pilot.gd")


func test_manifest_cannot_skip_papers_across_decks() -> void:
	var run := SilentRun06.new()
	var courier := Courier.new()
	var seen: Array[int] = [0]
	while run.outcome.is_empty() and run.tick < 10800:
		run.advance(courier.read(run))
		if not seen.has(run.sector):
			seen.append(run.sector)
			if run.sector == 2:
				assert_eq(run.papers, 2)
	assert_eq(run.outcome, &"win")
	assert_gte(run.tick, 3600)
	assert_eq(seen, [0, 1, 2])
	assert_gte(run.total, 5)
	assert_gt(run.runner.travelled, 0.)


func test_chime_has_a_range_and_a_cooldown() -> void:
	var run := SilentRun06.new()
	var here: Vector2 = run.runner.at
	assert_false(run.watch.throw_beacon(run.roof, here, here + Vector2.UP * 100.))
	assert_eq(run.watch.shouts, 0)
	assert_true(run.watch.throw_beacon(run.roof, here, here))
	assert_false(run.watch.throw_beacon(run.roof, here, here))
	assert_eq(run.watch.shouts, 1)
	assert_gt(run.watch.charge, 0)


func test_switchyard_route_crosses_cranes_and_springs() -> void:
	var run := YardRunner.new()
	var cmd := YardControl.new()
	var pilot := YardPilot.new()
	while run.outcome.is_empty() and run.tick < YardRunner.LIMIT:
		pilot.command(run, cmd)
		run.advance(cmd)
	assert_eq(run.outcome, &"win")
	assert_gte(run.tick, 3600)
	assert_gte(run.p.x, run.map.stop)
	assert_gt(run.line.swings, 0)
	assert_gt(run.springs, 0)
	assert_gt(run.jumps, 0)


func test_missing_a_platform_costs_one_heart_and_returns_to_a_checkpoint() -> void:
	var run := YardRunner.new()
	var cmd := YardControl.new()
	cmd.dir = 1.
	var hearts: int = run.hearts
	while run.tick < 600 and run.respawn == 0:
		run.advance(cmd)
	assert_gt(run.respawn, 0)
	assert_eq(run.hearts, hearts - 1)
	cmd.dir = 0.
	for i: int in run.respawn:
		run.advance(cmd)
	assert_eq(run.floor_id, run.checkpoint)
	assert_eq(run.hearts, hearts - 1)
	assert_false(run.line.enabled)
	assert_gt(run.immunity, 0)


func test_rewire_drafts_more_than_once_and_finishes_a_real_game() -> void:
	var d := RewireClock09.new()
	var pilot := RewirePilot09.new()
	while d.outcome.is_empty() and d.tick < 10800:
		pilot.read(d)
		d.advance(pilot.option, pilot.tap)
	assert_eq(d.outcome, &"win")
	assert_gte(d.tick, 3600)
	assert_gt(d.shoe.additions.size(), 1)
	assert_gt(d.plays, d.turn)
	assert_gt(d.hp, 0)
	assert_true(d.dealer <= 0 or d.vault >= 3)


func test_insufficient_energy_rejects_card_without_advancing_the_dealer() -> void:
	var d := RewireClock09.new()
	var slot: int = d.cards().find(RewireShoe09.Card.PUNCH)
	assert_gte(slot, 0)
	d.advance(slot, true)
	for i: int in RewireClock09.PLAY_TIME:
		d.advance(-1, false)
	assert_eq(d.energy, 2)
	var first: Array[int] = d.cards().duplicate()
	var played: int = d.plays
	var costly: int = first.find(RewireShoe09.Card.REWIRE)
	assert_gte(costly, 0)
	d.advance(costly, true)
	assert_eq(d.cards(), first)
	assert_eq(d.turn, 1)
	assert_eq(d.plays, played)
	assert_gt(d.error, 0)


func test_switchyard_early_jump_preserves_cells_only_when_about_to_land() -> void:
	for height: float in [14., 200.]:
		var run := YardRunner.new()
		var cmd := YardControl.new()
		run.floor_id = -1
		run.p.y = run.map.at(0).place(0).y - height
		run.v.y = 390.
		run.coins.charge = 3
		cmd.jump = true
		for i: int in YardRunner.WAIT:
			run.advance(cmd)
		assert_eq(run.jumps, 1)
		assert_lt(run.v.y, 0.)
		assert_eq(run.spent, 0 if height < 20. else 1)
		assert_eq(run.coins.charge, 3 if height < 20. else 0)


func test_closing_rewire_deck_never_plays_a_card_on_the_next_tick() -> void:
	var game := RewireClock09.new()
	var control := RewireInput09.new()
	control.inspect = true
	var accept := InputEventAction.new()
	accept.action = &"ui_accept"
	accept.pressed = true
	Input.action_press(accept.action)
	control.listen(accept)
	# No pointer events are present, so the layout and hand are never queried.
	control.read(game, null, null)
	assert_false(control.inspect)
	assert_false(control.tap)
	control.read(game, null, null)
	assert_false(control.tap, "The same press cannot confirm a second time")
	Input.action_release(accept.action)
	control.listen(accept)
	control.read(game, null, null)
	assert_true(control.tap)
