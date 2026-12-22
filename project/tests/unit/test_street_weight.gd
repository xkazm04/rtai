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


func test_a_machine_sets_out_only_on_its_last_ticks() -> void:
	var b: NewFoeBrain = _brain(NewFoeBrain.TELL_A, 100)
	assert_eq(StreetWeight.foe_strike_row(b, 100 - PoseBeat.SET_OUT - 1), -1, "still loading")
	assert_eq(StreetWeight.foe_strike_row(b, 100 - PoseBeat.SET_OUT), 5, "the first strike's row")
	assert_eq(StreetWeight.foe_strike_row(b, 100), -1, "the strike is its own drawing")
	b.pose = NewFoeBrain.TELL_B
	assert_eq(StreetWeight.foe_strike_row(b, 98), 7)
	b.pose = NewFoeBrain.WALK
	assert_eq(StreetWeight.foe_strike_row(b, 98), -1)


func test_every_drawing_a_carried_machine_can_show_is_marked() -> void:
	for kind: StringName in NewFoes.KINDS:
		assert_not_null(PoseMarks.of(NewFoeCard.ART % kind), kind)
	for view: String in ["p55", "p70"]:
		for file: String in ["attack", "hit", "planted8_armed_walk"]:
			var path: String = "res://features/characters/art/view/%s/robot_thug_%s.png"
			assert_not_null(PoseMarks.of(path % [view, file]), "%s %s" % [view, file])
