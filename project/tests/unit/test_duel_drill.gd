extends GutTest


func test_every_practice_attack_reaches_an_idle_target_in_both_phases() -> void:
	for id: StringName in DuelScore3D.catalog():
		var fight := DuelState3D.new(id)
		for p: int in [1, 2]:
			fight.phase = p
			for key: StringName in fight.score.moves:
				var practice := DuelDrill3D.new()
				practice.begin(fight, key)
				var d := practice.current
				for i: int in 300:
					practice.step(Vector2.ZERO, 0)
					if not practice.grade.is_empty():
						break
				assert_eq(d.move.id, key)
				assert_eq(practice.grade, &"DRILL__HIT", str(key))
				assert_eq(practice.clean, 0)
				assert_lt(d.hp, d.score.player_hp)
				assert_eq(d.phase, p)


func _evade(practice: DuelDrill3D) -> void:
	var d := practice.current
	var eta: int = d.eta()
	var action: int = 0
	var direction: Vector2
	if DuelThreat3D.can_guard(d.move.id) and eta == 7:
		action = d.GUARD
	if DuelThreat3D.can_jump(d.move.id) and eta == 12:
		action = d.JUMP
	if d.move.id in [&"vent", &"sort", &"clamp"] and d.left == 28:
		direction = Vector2.RIGHT if d.move.id == &"vent" else Vector2.DOWN
		action = d.DODGE
	practice.step(direction, action)


func test_rotation_is_defensible_and_cannot_advance_the_paused_fight() -> void:
	for id: StringName in DuelScore3D.catalog():
		var fight := DuelState3D.new(id)
		for i: int in fight.INTRO + 26:
			fight.step(Vector2.LEFT, 0)
		var prev := fight.player
		var clock: int = fight.left
		var practice := DuelDrill3D.new()
		practice.begin(fight, &"")
		var seen: Array[StringName] = []
		for i: int in 1800:
			_evade(practice)
			if practice.count == seen.size():
				continue
			var key: StringName = practice.current.move.id
			seen.append(key)
			assert_ne(practice.grade, &"DRILL__HIT", str(key))
			if DuelThreat3D.can_guard(key):
				assert_eq(practice.grade, &"DRILL__COUNTER")
			if practice.count == fight.score.moves.size():
				break
		assert_eq(seen, fight.score.moves.keys())
		assert_eq(practice.streak, seen.size())
		assert_eq(practice.clean, seen.size())
		assert_eq(fight.player, prev)
		assert_eq(fight.left, clock)
		assert_eq(fight.tick, fight.INTRO + 26)
		assert_eq(fight.hp, fight.score.player_hp)


func test_only_display_settings_cross_between_attempts() -> void:
	var fight := DuelState3D.new(&"servo")
	var drill := DuelDrill3D.new()
	drill.begin(fight, &"drop")
	var first := drill.current
	assert_false(first.show_areas)
	fight.show_timing = true
	drill.sync(fight)
	for i: int in 260:
		if first != drill.current:
			break
		drill.step(Vector2.ZERO, 0)
	assert_ne(first, drill.current)
	assert_ne(first.brain, drill.current.brain)
	assert_eq(drill.current.hp, fight.hp)
	assert_true(drill.current.show_timing)
	assert_false(drill.current.show_areas)
	assert_eq(drill.current.move.id, &"drop")
	assert_eq(drill.current.tick, DuelState3D.INTRO)
	assert_eq(drill.count, 1)
	assert_eq(drill.grade, &"")


func test_recovery_keeps_player_control_and_cannot_start_a_second_attack() -> void:
	var fight := DuelState3D.new(&"kiln")
	fight.phase = 2
	var drill := DuelDrill3D.new()
	drill.begin(fight, &"pulse")
	var d := drill.current
	for i: int in 220:
		_evade(drill)
		if drill.count:
			break
	assert_eq(drill.count, 1)
	var before := d.player
	for i: int in 40:
		drill.step(Vector2.RIGHT, 0)
		assert_false(&"tell" in d.cues)
	assert_eq(d.move.id, &"pulse")
	assert_eq(drill.count, 1)
	assert_gt(d.player.x, before.x + 1.)
	assert_eq(d.hp, fight.hp)
