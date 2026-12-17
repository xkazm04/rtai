extends GutTest


func test_first_cut_must_be_confirmed_and_can_be_cancelled() -> void:
	var d := CloudBattle03.new()
	var initial: int = d.hp[d.FOE]
	d.advance(d.Action.SCRAP, true)
	assert_true(d.salvage.armed)
	assert_eq(d.stage, d.Stage.CHOOSE)
	assert_eq(d.energy[2], 60)
	d.advance(d.Action.COVER, false)
	assert_false(d.salvage.armed)
	d.advance(d.Action.SCRAP, true)
	d.advance(d.Action.SCRAP, true)
	assert_eq(d.stage, d.Stage.CAST)
	assert_eq(d.energy[2], 0)
	for i: int in d.contact - 1:
		d.advance(-1, false)
	assert_false(d.salvage.ruined())
	assert_eq(d.hp[d.FOE], initial)
	d.advance(-1, true)
	assert_eq(d.salvage.taken[2], d.tick)
	assert_eq(d.hp[d.FOE], initial - 306)
	assert_true(d.angry)
	assert_true(d.perfect)


func test_link_and_salvage_both_respect_charge_and_only_one_cut_per_crew_member() -> void:
	var d := CloudBattle03.new()
	d.energy[2] = 59
	for i: int in [d.Action.SCRAP, d.Action.LINK]:
		d.advance(i, true)
		assert_eq(d.stage, d.Stage.CHOOSE)
		assert_eq(d.energy[2], 59)
		assert_gt(d.error, 0)
	d.energy[2] = 60
	d.salvage.taken[2] = 0
	d.advance(d.Action.SCRAP, true)
	assert_false(d.salvage.armed)
	assert_eq(d.stage, d.Stage.CHOOSE)
	d.advance(d.Action.LINK, true)
	assert_eq(d.stage, d.Stage.CAST)


func test_last_link_cannot_restore_an_ejected_collector() -> void:
	var d := CloudBattle03.new()
	d.tuned = [3, 3, 2]
	d.salvage.taken[1] = 0
	d.advance(d.Action.LINK, true)
	for i: int in d.contact:
		d.advance(-1, false)
	assert_eq(d.tuned, [3, 3, 3])
	assert_false(d.healed)
	assert_true(d.finisher.is_empty())


func test_flight_channel_gain_and_three_hit_breach() -> void:
	var d := CloudBattle03.new()
	d.actor = 1
	d.energy = [15, 0, 85]
	d.hp[0] = 0
	d.salvage.harvest(d)
	assert_eq(d.energy, [15, 30, 100])
	d.actor = 2
	d.salvage.harvest(d)
	assert_eq(d.breach, 3)
	assert_eq(d.salvage.damage(d, false), 395)
	assert_eq(d.salvage.damage(d, true), 459)


func test_different_button_timing_and_phase_do_not_duplicate_contact() -> void:
	for flight: bool in [false, true]:
		var perfect: int = 0
		for tick: int in range(1, 57):
			var d := CloudBattle03.new()
			if flight:
				_flare(d)
			d.advance(d.Action.SCRAP, true)
			d.advance(d.Action.SCRAP, true)
			var start: int = d.tick
			for i: int in range(1, d.duration):
				d.advance(-1, i == tick)
				var beat: float = CloudStunt03.beat(d)
				if i + 1 == d.contact:
					assert_eq(beat, -1.)
				elif i == d.contact or i == d.contact + 5:
					assert_eq(beat, 0.)
			assert_eq(d.salvage.taken[2], start + d.contact)
			perfect += int(d.perfect)
		assert_eq(perfect, 11 if flight else 17)


func test_crew_can_win_both_skies_through_all_three_salvage_moves() -> void:
	for storm: bool in [true, false]:
		var d := CloudBattle03.new()
		if storm:
			_flare(d)
		while d.outcome.is_empty() and d.tick < 10800:
			if d.stage == d.Stage.CHOOSE:
				d.advance(_command(d), true)
			else:
				d.advance(-1, d.age + 1 == d.contact - d.flight.window)
		assert_eq(d.outcome, &"win")
		assert_eq(d.hp[d.FOE], 0)
		for tick: int in d.salvage.taken:
			assert_gt(tick, 0)
		assert_false(d.healed)
		assert_eq(d.flight.siphons > 0, storm)


func test_switching_route_cancels_the_armed_salvage_before_any_charge_is_paid() -> void:
	var d := CloudBattle03.new()
	for i: int in CloudFlight03.ASK:
		d.advance(-1, false)
	d.advance(d.Action.SCRAP, true)
	assert_true(d.salvage.armed)
	d.advance(-1, true, true)
	assert_true(d.flight.active)
	assert_false(d.salvage.armed)
	assert_eq(d.stage, d.Stage.CHOOSE)
	d.advance(d.Action.SCRAP, true)
	assert_true(d.salvage.armed)
	assert_eq(d.energy[2], 60)
	assert_false(d.salvage.ruined())


func test_siphon_preview_accounts_for_sun_thief_and_charge_cap() -> void:
	var d := CloudBattle03.new()
	_flare(d)
	d.advance(d.Action.STRIKE, true)
	while d.stage == d.Stage.CAST:
		d.advance(-1, false)
	assert_eq(d.actor, 1)
	d.volleys = 0
	d.energy = [91, 96, 99]
	d.advance(d.Action.SCRAP, true)
	assert_eq(d.target(), 0)
	d.advance(d.Action.SCRAP, true)
	assert_eq(d.target(), 0)
	for i: int in d.contact:
		d.advance(-1, false)
	assert_eq(d.energy, [100, 66, 100])
	assert_eq(d.target(), 0)


func test_recovery_times_leave_room_for_every_hold() -> void:
	var d := CloudBattle03.new()
	d.stage = d.Stage.CAST
	for kind: int in d.CONTACT.size():
		d.kind = kind
		d.contact = d.CONTACT[kind]
		d.duration = d.LENGTH[kind]
		d.perfect = true
		d.age = d.contact
		assert_eq(CloudStunt03.beat(d), 0.)
		d.age = d.duration
		assert_almost_eq(CloudStunt03.beat(d), float(d.duration - d.contact), .0001)


func test_final_link_wins_a_tie_with_zero_hull() -> void:
	var d := CloudBattle03.new()
	d.tuned = [3, 3, 2]
	d.hp[d.FOE] = 1
	d.advance(d.Action.LINK, true)
	for i: int in d.contact:
		d.advance(-1, false)
	assert_eq(d.hp[d.FOE], 0)
	assert_true(d.healed)


func test_cover_and_link_can_rescue_without_any_timed_input() -> void:
	var d := CloudBattle03.new()
	while d.outcome.is_empty() and d.tick < 10800:
		var option: int = d.Action.COVER
		if d.actor != d.FOE and d.tuned[d.actor] < 3 and d.energy[d.actor] >= d.NEED:
			option = d.Action.LINK
		d.advance(option, d.stage == d.Stage.CHOOSE)
	assert_true(d.healed)
	assert_eq(d.taps, 0)
	assert_eq(d.outcome, &"win")


func _command(d: CloudBattle03) -> int:
	var i: int = d.actor
	if not d.salvage.locked(d, d.Action.SCRAP):
		return d.Action.SCRAP
	if i == 1 and d.hp.min() < 49 and d.energy[i] >= d.NEED:
		return d.Action.LINK
	if d.cover == 0 and d.watch.order[1] == d.FOE:
		return d.Action.COVER
	if i == 2 and d.energy[i] >= d.NEED:
		return d.Action.LINK
	return d.Action.STRIKE


func _flare(d: CloudBattle03) -> void:
	for i: int in CloudFlight03.ASK:
		d.advance(-1, false)
	d.advance(-1, false, true)
