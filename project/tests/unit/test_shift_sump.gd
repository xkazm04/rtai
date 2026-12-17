extends GutTest

const Pilot = preload("res://dev/field/shift/pilot.gd")


func _reply(c: ShiftCase01, row: int) -> void:
	var command := ShiftCommand01.new()
	for i: int in 10:
		c.advance(command)
	command.row = row
	command.press = true
	c.advance(command)


func _offers(solo: bool = false) -> ShiftCase01:
	var c := ShiftCase01.new()
	var pilot := Pilot.new()
	while c.aired < 100 and c.tick < 6000:
		var cmd := pilot.read(c)
		if solo and c.page == ShiftCase01.Page.JOB and c.site == ShiftQuay01.Site.TRAM:
			cmd.row = 1
			cmd.step = 0
		c.advance(cmd)
	assert_eq(c.page, ShiftCase01.Page.BLOWBACK)
	assert_true(c.leverage())
	return c


func test_backing_out_of_one_offer_leaves_the_other_open() -> void:
	var c := _offers()
	assert_eq(c.choices(), 2)
	_reply(c, 0)
	assert_eq(c.caller, ShiftCase01.Hire.FUSE)
	assert_false(c.freed())
	_reply(c, 1)
	assert_eq(c.page, ShiftCase01.Page.BLOWBACK)
	assert_eq(c.employer, ShiftCase01.Hire.NONE)
	_reply(c, 1)
	assert_eq(c.caller, ShiftCase01.Hire.GILT)
	_reply(c, 0)
	assert_eq(c.employer, ShiftCase01.Hire.GILT)
	assert_true(c.carries_gold())
	assert_false(c.freed())
	_reply(c, 0)
	assert_true(c.quay.open)


func test_clean_solo_job_can_buy_freedom_without_giving_up_the_advance() -> void:
	var c := _offers(true)
	assert_false(c.trust[0])
	assert_eq(c.copied_key, ShiftQuay01.Site.TRAM)
	assert_eq(c.choices(), 3)
	_reply(c, 2)
	_reply(c, 0)
	assert_eq(c.employer, ShiftCase01.Hire.CREW)
	assert_true(c.freed())
	assert_true(c.carries_gold())
	assert_false(c.debt)
	assert_eq(c.dossier.facts(), [&"seal", &"weight", &"tram", &"broadcast"])


func test_the_driver_contract_frees_staff_and_spends_the_whole_advance() -> void:
	var c := ShiftCase01.new()
	var pilot := Pilot.new()
	while c.outcome.is_empty() and c.tick < 6000:
		c.advance(pilot.read(c))
	assert_eq(c.outcome, &"win")
	assert_between(c.tick, 3600, 6000)
	assert_eq(c.employer, ShiftCase01.Hire.FUSE)
	assert_true(c.freed())
	assert_false(c.carries_gold())
	assert_eq(c.misses, 0)


func test_collateral_stays_at_the_table_and_can_no_longer_lead() -> void:
	for signer: int in [1, 2]:
		var c := ShiftCase01.new()
		c.trust[signer] = true
		c.signer = signer
		c.leader = signer
		_reply(c, 1)
		_reply(c, 0)
		assert_eq(c.page, ShiftCase01.Page.BONDED)
		assert_eq(c.leader, 0)
		assert_false(c.available(signer))
		assert_false(c.trust[signer])
		assert_false(c.carries_gold())
		assert_eq(c.next_leader(1), 3 - signer)
		assert_eq(c.next_leader(-1), 3 - signer)
		_reply(c, 0)
		assert_eq(c.quay.gate, ShiftQuay01.Site.SERVICE)
		var click := ShiftCommand01.new()
		click.member = signer
		c.advance(click)
		assert_eq(c.leader, 0)


func test_patch_covers_a_miss_once_per_rig_while_tow_widens_the_target() -> void:
	var rig := ShiftTrial01.new()
	rig.start(ShiftQuay01.Site.TRAM, false, false, 1)
	var narrow := rig.width
	var cmd := ShiftCommand01.new()
	cmd.press = true
	assert_eq(rig.advance(cmd), 0)
	assert_true(rig.saved)
	assert_eq(rig.errors, 0)
	assert_eq(rig.advance(cmd), 0)
	assert_eq(rig.errors, 1)
	assert_false(rig.saved)
	rig.start(ShiftQuay01.Site.TRAM, false, false, 2)
	assert_gt(rig.width, narrow)
	assert_false(rig.insured)
	assert_eq(rig.advance(cmd), 0)
	assert_eq(rig.errors, 1)
	assert_eq(rig.advance(cmd), 0)
	assert_eq(rig.advance(cmd), -1)


func test_missed_solo_signal_recovers_the_tape_without_copying_the_key() -> void:
	var c := ShiftCase01.new()
	c.site = ShiftQuay01.Site.TRAM
	c.talk(ShiftCase01.Page.JOB)
	_reply(c, 1)
	var cmd := ShiftCommand01.new()
	c.advance(cmd)
	cmd.press = true
	c.advance(cmd)
	for i: int in 3:
		cmd.destination = Vector2(c.trades.target, 0)
		c.advance(cmd)
	assert_true(c.evidence[3])
	assert_eq(c.misses, 1)
	assert_eq(c.copied_key, -1)
