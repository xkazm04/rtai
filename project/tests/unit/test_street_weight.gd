extends GutTest
## n43 weight on the street's machines: which body is carried, on which beat, and that a machine
## only sets out for a blow on the last ticks before its brain lands it.


func _brain(pose: StringName, until: int) -> NewFoeBrain:
	var b: NewFoeBrain = WinchBrain.new()
	b.pose = pose
	b.until = until
	return b


func test_the_beats_follow_the_brains_own_poses() -> void:
	assert_eq(StreetWeight.foe_beat(null), PoseBeat.Kind.REST)
	assert_eq(StreetWeight.foe_beat(_brain(NewFoeBrain.WALK, 0)), PoseBeat.Kind.REST)
	for pose: StringName in [NewFoeBrain.TELL_A, NewFoeBrain.TELL_B]:
		assert_eq(StreetWeight.foe_beat(_brain(pose, 9)), PoseBeat.Kind.TELL)
	for pose: StringName in [NewFoeBrain.STRIKE_A, NewFoeBrain.STRIKE_B]:
		assert_eq(StreetWeight.foe_beat(_brain(pose, 9)), PoseBeat.Kind.STRIKE)
	assert_eq(StreetWeight.foe_beat(_brain(NewFoeBrain.STAGGER, 9)), PoseBeat.Kind.HURT)


func test_a_tell_knows_the_row_it_strikes_in() -> void:
	assert_eq(StreetWeight.foe_strike_row(_brain(NewFoeBrain.TELL_A, 100)), 5)
	assert_eq(StreetWeight.foe_strike_row(_brain(NewFoeBrain.TELL_B, 100)), 7)
	assert_eq(StreetWeight.foe_strike_row(_brain(NewFoeBrain.WALK, 100)), -1)


func test_every_drawing_a_carried_machine_can_show_is_marked() -> void:
	for kind: StringName in NewFoes.KINDS:
		assert_not_null(PoseMarks.of(NewFoeCard.ART % kind), kind)
	for view: String in ["p55", "p70"]:
		for file: String in ["attack", "hit", "planted8_armed_walk"]:
			var path: String = "res://features/characters/art/view/%s/robot_thug_%s.png"
			assert_not_null(PoseMarks.of(path % [view, file]), "%s %s" % [view, file])
	var street: String = "res://features/characters/art/view/p70/%s.png"
	for file: String in [
		"shield_robot_attack",
		"shield_robot_hit",
		"shield_robot_armed_walk",
		"war_machine_attack",
		"war_machine_stomp",
		"war_machine_hit",
		"war_machine_planted8_armed_walk",
	]:
		assert_not_null(PoseMarks.of(street % file), file)


func test_the_door_and_the_walker_keep_their_own_beats() -> void:
	var h: Fighter = Fighter.new()
	var roster: EnemyRoster = EnemyRoster.shipped(EnemyRoster.TABLE, true)
	var mind: SquadMind = SquadMind.new(h, roster.archetype(StreetWeight.WALKER))
	h.swing_left = 4
	assert_eq(StreetWeight.door_beat(h, mind), PoseBeat.Kind.TELL)
	h.swing_left = 0
	assert_eq(StreetWeight.door_beat(h, mind), PoseBeat.Kind.SPENT)
	assert_eq(StreetWeight.walker_row(mind), StreetWeight.SHOT_ROW)
	mind.agent.state = EnemyAgent.State.WINDUP
	assert_eq(StreetWeight.walker_beat(mind.agent, 50), PoseBeat.Kind.TELL)
	mind.agent.state = EnemyAgent.State.RECOVER
	mind.agent.shot_tick = 50
	assert_eq(StreetWeight.walker_beat(mind.agent, 50), PoseBeat.Kind.STRIKE)
	assert_eq(StreetWeight.walker_beat(mind.agent, 53), PoseBeat.Kind.SPENT)
