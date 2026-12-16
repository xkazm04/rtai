extends GutTest
## Live response, held contact poses and the physical paths on the fast route.


func _in_reach() -> DuelState3D:
	var d := DuelState3D.new(&"servo")
	d.tick = d.INTRO
	d.player = d.boss + Vector2.DOWN * 2.3
	return d


func test_lift_does_not_consume_a_late_tap_or_deal_early_damage() -> void:
	var d := DuelState3D.new(&"servo")
	d.approach = d.ARRIVAL
	d.step(Vector2.LEFT, d.DODGE)
	assert_lt(d.player.x, 0.)
	assert_true(&"dash" in d.cues)
	for i: int in d.ARRIVAL + d.INTRO - 2:
		var action: int = d.STRIKE if i == d.ARRIVAL + d.INTRO - 5 else 0
		d.step(Vector2.ZERO, action)
	assert_eq(d.tick, d.INTRO - 1)
	assert_eq(d.swing, 0)
	d.step(Vector2.ZERO, 0)
	assert_eq(d.swing, d.LENGTH[1])
	assert_true(&"tell" in d.cues)
	assert_eq(d.hull, d.score.boss_hp)


func test_three_contacts_hit_the_authored_frames_and_hold_the_recoil() -> void:
	var d := _in_reach()
	var seen: Array[int] = []
	var started: int
	for i: int in 70:
		d.step(Vector2.ZERO, d.STRIKE)
		if &"swing" in d.cues:
			started = d.tick
		if &"hit" in d.cues:
			seen.append(d.tick - started)
			var held: int = d.tick
			var freeze: int = d.freeze
			assert_eq(d.striking, d.combo)
			assert_eq(freeze, 5 if d.combo == 3 else 3)
			for j: int in freeze:
				d.step(Vector2.ZERO, 0)
				assert_eq(d.tick, held)
				assert_eq(d.recoil, 10)
				assert_true(d.cues.is_empty())
			if d.combo == 3:
				break
	assert_eq(seen, [3, 5, 7])


func test_queued_cancel_fires_on_first_live_frame_instead_of_waiting_for_combo() -> void:
	var d := _in_reach()
	for i: int in 4:
		d.step(Vector2.ZERO, d.STRIKE)
	assert_eq(d.freeze, 3)
	d.step(Vector2.RIGHT, d.DODGE)
	for i: int in 2:
		d.step(Vector2.RIGHT, 0)
	assert_eq(d.dodge, 0)
	d.step(Vector2.RIGHT, 0)
	assert_true(&"dash" in d.cues)
	assert_eq(d.swing, 0)
	assert_eq(d.dash_dir, Vector2.RIGHT)
	assert_gt(d.player.x, .45)


func test_cancel_buffer_expires_but_a_late_tap_survives() -> void:
	for late: bool in [true, false]:
		var d := _in_reach()
		d.step(Vector2.RIGHT, d.DODGE)
		for i: int in d.score.dash_ticks + 2:
			var when: int = d.score.dash_ticks - 1 if late else 1
			d.step(Vector2.ZERO, d.GUARD if i == when else 0)
		assert_eq(d.parry > 0, late)
		assert_eq(&"guard" in d.cues, late)


func test_overdrive_telegraphs_altered_angles_and_alternating_jaws() -> void:
	var p := DuelPattern3D.new()
	p.aim(Vector2.ZERO, Vector2.DOWN, Vector2.DOWN * 4., 12.)
	var center: Vector2 = p.sweep_at(15)
	var edge: Vector2 = p.marks[0]
	p.overdrive = true
	p.aim(Vector2.ZERO, Vector2.DOWN, Vector2.DOWN * 4., 12.)
	assert_gt(p.sweep_at(15).distance_to(center), 1.5)
	assert_gt(p.marks[0].distance_to(edge), 1.)
	assert_almost_eq(p.marks[0].distance_to(p.marks[1]), p.PITCH, .001)
	for side: float in [-1., 1.]:
		p.side = side
		var fast: int = 0 if side < 0 else 1
		assert_lt(absf(p.clamp_at(fast, 8).x), absf(p.clamp_at(1 - fast, 8).x))
		for i: int in 2:
			assert_almost_eq(absf(p.clamp_at(i, p.CLOSE).x), p.SHUT, .001)


func test_rush_position_and_forecast_follow_the_same_acceleration() -> void:
	var d := DuelState3D.new(&"kiln")
	d.tick = d.INTRO
	d.move = d.score.moves[&"rush"]
	d.left = 1
	d.origin = d.boss
	d.target = d.player
	var eta: int = d.eta()
	var hit: int = -1
	var first: float = d.rush_at(1).distance_to(d.rush_at(0))
	assert_lt(first * 2., d.rush_at(9).distance_to(d.rush_at(8)))
	for i: int in d.RUSH_TICKS + 1:
		d.step(Vector2.ZERO, 0)
		assert_eq(d.boss, d.rush_at(i))
		if &"hurt" in d.cues:
			hit = i + 1
			break
	assert_gt(eta, 0)
	assert_eq(eta, hit)


func test_a_strike_kicks_the_shell_on_contact_and_keeps_the_stroke_exact() -> void:
	var d := _in_reach()
	d.move = d.score.moves[&"sweep"]
	d.left = -4
	d.pattern.overdrive = true
	d.pattern.aim(d.boss, d.facing, d.player, d.score.radius)
	var rig := DuelCatalog3D.rig_for(d.score.rig)
	add_child(rig)
	rig.setup(DuelKit3D.new())
	rig.animate(d)
	var start: Vector3 = rig.body.position
	d.weight = 1.
	d.impulse = Vector2.RIGHT
	d.recoil = 10
	rig.react(d)
	assert_lt(rig.body.position.x, start.x - .4)
	var tool: Vector3 = rig.impacts[1].global_position
	assert_almost_eq(Vector2(tool.x, tool.z), d.pattern.sweep_at(4), Vector2.ONE * .001)
	rig.free()


func test_press_and_release_between_ticks_spend_each_command_only_once() -> void:
	var stage := DuelStage3D.new()
	stage.preview = true
	stage.boss_id = &"servo"
	add_child(stage)
	stage.preview = false
	var actions: Dictionary[StringName, int] = DuelStage3D.TAPS.duplicate()
	actions[&"fire"] = DuelState3D.STRIKE
	actions[&"melee"] = DuelState3D.STRIKE
	var extras: Array[StringName] = []
	for key: StringName in actions:
		if not InputMap.has_action(key):
			InputMap.add_action(key)
			extras.append(key)
	for key: StringName in actions:
		var event := InputEventAction.new()
		event.action = key
		event.pressed = true
		stage._unhandled_input(event)
		event.pressed = false
		stage._unhandled_input(event)
		assert_eq(stage._actions(), actions[key], String(key))
		assert_eq(stage._actions(), 0, String(key))
	for key: StringName in extras:
		InputMap.erase_action(key)
	stage.free()


func test_a_well_timed_opening_jab_can_return_the_first_token() -> void:
	for id: StringName in DuelScore3D.catalog():
		for lead: int in [1, 3, 5, 7, 9]:
			var d := DuelState3D.new(id)
			d.approach = d.ARRIVAL
			for i: int in d.ARRIVAL:
				d.step(Vector2.ZERO, d.STRIKE if d.approach == lead else 0)
			var timed: bool = lead >= 3 and lead <= 7
			assert_eq(d.caught, timed)
			assert_eq(d.charge, 32 if timed else 0)
			assert_eq(d.hull, d.score.boss_hp)


func test_opening_jab_does_not_lock_out_defensive_inputs() -> void:
	for key: int in [DuelState3D.DODGE, DuelState3D.GUARD, DuelState3D.JUMP]:
		var d := DuelState3D.new(&"servo")
		d.approach = d.ARRIVAL
		d.step(Vector2.ZERO, d.STRIKE)
		assert_eq(d.jab, DuelBuffer3D.JAB)
		d.step(Vector2.ZERO, key)
		assert_eq(d.jab, 0)
		assert_gt(d.dodge + d.air + d.parry, 0)
