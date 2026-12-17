extends GutTest


func _duel(key: StringName, gap: float = 8.) -> DuelState3D:
	var d := DuelState3D.new(&"servo")
	d.equip(key)
	d.tick = d.INTRO
	d.left = 500
	d.player = d.boss + Vector2.DOWN * gap
	return d


func _respond(d: DuelState3D, spacing: int = 16) -> void:
	for i: int in 3:
		d.tick += spacing
		d.gear.reply.struck(d)
	d.move = d.gear.reply.choose(d)
	d.duration = d.move.tell
	d.left = d.duration - 12
	d.pattern.shearing = d.move.id == &"shear"
	d.pattern.aim(d.boss, Vector2.DOWN, d.player, d.score.radius)


func test_base_servo_and_kiln_have_no_arsenal_or_responses() -> void:
	assert_null(_duel(&"fists").gear)
	assert_null(_duel(&"not_a_weapon").gear)
	var kiln := DuelState3D.new(&"kiln")
	kiln.equip(&"sword")
	assert_null(kiln.gear)


func test_invalid_catalog_never_exposes_a_half_read_kit() -> void:
	var t := DataTable.open(ServoSpec3D.PATH, ServoSpec3D.SCHEMA)
	var kit := ServoSpec3D.new()
	assert_eq(kit.read(t).size(), 0)
	t.raw["weapons"][0]["capacity"] = 0
	assert_gt(kit.read(t).size(), 0)
	assert_eq(kit.weapons.size(), 0)
	assert_eq(kit.replies.size(), 0)


func test_windup_is_free_until_contact_and_can_be_cancelled() -> void:
	for key: StringName in [&"pistol", &"machine_gun", &"sword"]:
		var d := _duel(key, 3.)
		d.step(Vector2.ZERO, d.STRIKE)
		for i: int in d.gear.stroke.contact - 1:
			d.step(Vector2.ZERO, 0)
		assert_eq(d.gear.shots, 0)
		d.step(Vector2.ZERO, 0)
		assert_eq(d.gear.impacts, 1)
		assert_eq(d.gear.units, d.gear.spec.capacity - 1)
		var cancel := _duel(key, 3.)
		cancel.step(Vector2.ZERO, d.STRIKE)
		cancel.step(Vector2.RIGHT, d.DODGE)
		for i: int in 20:
			cancel.step(Vector2.ZERO, 0)
		assert_eq(cancel.gear.units, d.gear.spec.capacity)
		assert_eq(cancel.gear.shots, 0)


func test_empty_magazine_or_stamina_recharges_without_locking_movement() -> void:
	for key: StringName in [&"pistol", &"machine_gun", &"sword"]:
		var d := _duel(key, 3.)
		for i: int in 160:
			d.step(Vector2.ZERO, d.STRIKE)
			if d.gear.reload:
				break
		assert_eq(d.gear.shots, d.gear.spec.capacity)
		assert_eq(d.gear.reload, d.gear.spec.reload)
		d.step(Vector2.RIGHT, d.DODGE)
		for i: int in 100:
			if d.dodge:
				break
			d.step(Vector2.RIGHT, 0)
		assert_gt(d.dodge, 0)
		while d.gear.reload:
			d.step(Vector2.ZERO, 0)
		assert_eq(d.gear.units, d.gear.spec.capacity)


func test_a_miss_is_paid_for_and_gives_servo_no_threat_history() -> void:
	var d := _duel(&"sword", 15.)
	for i: int in 23:
		d.step(Vector2.ZERO, d.STRIKE)
	assert_eq(d.gear.shots, 2)
	assert_eq(d.gear.impacts, 0)
	assert_null(d.gear.reply.choose(d))


func test_range_and_tempo_not_weapon_id_decide_the_retaliation() -> void:
	for key: StringName in [&"pistol", &"machine_gun", &"sword"]:
		var close := _duel(key, 3.)
		_respond(close)
		assert_eq(close.move.id, &"shear")
		var far := _duel(key)
		_respond(far)
		assert_eq(far.move.id, &"mailshot")
		var fast := _duel(key)
		_respond(fast, 5)
		assert_eq(fast.move.id, &"salvo")
		fast.gear.reply.struck(fast)
		fast.gear.reply.struck(fast)
		assert_null(fast.gear.reply.choose(fast))


func test_old_hits_and_hits_from_another_range_do_not_trigger_guards() -> void:
	var d := _duel(&"pistol")
	d.gear.reply.struck(d)
	d.tick += ServoSpec3D.book().memory + 1
	d.gear.reply.struck(d)
	assert_null(d.gear.reply.choose(d))
	d.player = d.boss + Vector2.DOWN * 3.
	d.gear.reply.struck(d)
	assert_null(d.gear.reply.choose(d))


func test_guard_has_a_real_flank_and_focus_can_pierce_the_front() -> void:
	for charged: bool in [true, false]:
		var d := _duel(&"pistol")
		_respond(d)
		assert_true(d.gear.reply.guard(d))
		d.player = d.boss + Vector2.RIGHT * 5.
		assert_false(d.gear.reply.guard(d))
		d.player = d.boss + Vector2.DOWN * 5.
		if not charged:
			d.gear.focus = 0
		d.step(Vector2.ZERO, d.STRIKE)
		d.step(Vector2.ZERO, 0)
		d.step(Vector2.ZERO, 0)
		assert_has(d.cues, &"pierce" if charged else &"clang")
		assert_eq(d.gear.impacts, 1 if charged else 0)
		d.left = 13
		assert_false(d.gear.reply.guard(d))


func test_outside_disc_matches_forecast_and_returns_only_after_flight() -> void:
	var d := _duel(&"machine_gun")
	_respond(d, 5)
	d.left = 1
	d.player = ServoReply3D.shot(d, 1, 14)
	d.show_areas = true
	assert_true(DuelWarning3D.visible_for(d))
	var eta: int = d.eta()
	assert_gt(eta, 7)
	for i: int in eta:
		d.step(Vector2.ZERO, d.GUARD if eta - i == 7 else 0)
	assert_has(d.cues, &"counter")
	assert_eq(d.returning, 14)
	assert_false(DuelWarning3D.visible_for(d))
	var before: int = d.hull
	for i: int in d.freeze + 13:
		d.step(Vector2.ZERO, 0)
	assert_eq(d.hull, before)
	d.step(Vector2.ZERO, 0)
	assert_eq(d.hull, before - d.score.return_damage)
	assert_eq(d.hp, d.score.player_hp)


func test_jumping_clears_the_real_pincer_but_counter_does_not() -> void:
	for jump: bool in [true, false]:
		var d := _duel(&"sword", 2.85)
		_respond(d)
		d.left = 6
		var eta: int = d.eta()
		assert_gt(eta, 7)
		for i: int in eta:
			var action: int = d.JUMP if jump and i == 0 else 0
			d.step(Vector2.ZERO, d.GUARD if not jump and i == eta - 7 else action)
		assert_eq(d.hp, d.score.player_hp - (0 if jump else d.move.damage))


func test_response_drills_have_fresh_gear_and_a_real_threat() -> void:
	var practice := DuelDrill3D.new()
	for move: StringName in ServoSpec3D.REPLIES:
		practice.begin(_duel(&"pistol"), move)
		for i: int in 110:
			practice.step(Vector2.ZERO, 0)
		assert_eq(practice.grade, &"DRILL__HIT")
		assert_eq(practice.current.gear.id, &"pistol")


func test_every_kit_finishes_with_or_without_training_aids() -> void:
	for key: StringName in [&"fists", &"pistol", &"machine_gun", &"sword"]:
		var baseline: int
		for aids: bool in [false, true]:
			var d := DuelState3D.new(&"servo")
			d.approach = d.ARRIVAL
			d.equip(key)
			d.show_areas = aids
			d.show_timing = aids
			var steps: int
			while not d.ended() and steps < 2600:
				DuelPilot3D.step(d)
				steps += 1
			assert_eq(d.hull, 0, key)
			assert_gt(d.hp, 0)
			if aids:
				assert_eq(steps, baseline)
			else:
				baseline = steps
