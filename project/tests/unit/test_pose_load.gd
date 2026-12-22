extends GutTest
## n43 weight: a machine that holds one drawing through its tell draws back from the blow, holds,
## and sets out on the last ticks; and a door does not bend.


func _winch(cell: Vector2i) -> PoseDrawing:
	var place: Transform2D = Transform2D(0.0, Vector2(0.4, 0.4), 0.0, Vector2(-40.0, 0.0))
	return PoseDrawing.make(load(NewFoeCard.ART % "winch") as Texture2D, cell, place)


func test_a_steel_door_hardly_bends() -> void:
	var door: PoseMarks = PoseMarks.of(
		"res://features/characters/art/view/p70/shield_robot_attack.png"
	)
	var thug: PoseMarks = PoseMarks.of(
		"res://features/characters/art/view/p70/robot_thug_attack.png"
	)
	var at: Vector2i = Vector2i(1, 0)
	assert_lt(PoseSettle.Leash.new(door, at).of(2), 3.0, "px of the door's cell")
	assert_gt(PoseSettle.Leash.new(thug, at).of(2), 20.0, "an arm is free")


func test_a_held_tell_coils_away_from_the_blow_and_then_sets_out() -> void:
	var tell: PoseDrawing = _winch(Vector2i(1, 3))
	var c: PoseCarry = PoseCarry.new(&"machine")
	c.follow(tell, PoseBeat.Kind.TELL, 1)
	var way: PackedVector2Array = tell.blow(5, 40).rest()
	var rest: PackedVector2Array = tell.rest()
	for due: int in range(40, PoseBeat.SET_OUT, -1):
		c.follow(tell, PoseBeat.Kind.TELL, 1, tell.blow(5, due))
	var most: float = 0.0
	for i: int in rest.size():
		var path: Vector2 = way[i] - rest[i]
		assert_between(c.offsets()[i].length(), 0.0, 0.2 * path.length() + 0.5, "mark %d" % i)
		most = maxf(most, -c.offsets()[i].dot(path.normalized()))
	assert_gt(most, 2.0, "some limb is drawn back from the blow")
	assert_true(c.live())
	assert_false(c.stirs, "a body that holds its load is not drawn again")
	for due: int in range(PoseBeat.SET_OUT, 0, -1):
		c.follow(tell, PoseBeat.Kind.TELL, 1, tell.blow(5, due))
	assert_true(c.stirs)
	var on: float = 0.0
	for i: int in rest.size():
		on = maxf(on, c.offsets()[i].dot((way[i] - rest[i]).normalized()))
	assert_gt(on, 2.0, "on the last tick a limb is on its way")


func test_a_blow_with_no_drawing_of_its_own_lands_with_the_limbs_home() -> void:
	var tell: PoseDrawing = _winch(Vector2i(1, 3))
	var c: PoseCarry = PoseCarry.new(&"machine")
	c.follow(tell, PoseBeat.Kind.TELL, 1)
	for due: int in range(PoseBeat.SET_OUT, 0, -1):
		c.follow(tell, PoseBeat.Kind.TELL, 1, tell.blow(5, due))
	c.follow(tell, PoseBeat.Kind.STRIKE, 0)
	for v: Vector2 in c.offsets():
		assert_lt(v.length(), 4.5)


func test_a_machine_that_stops_short_tips_on_over_its_feet() -> void:
	assert_eq(PoseBeat.lost(Vector2(2.0, 0.0), Vector2.ZERO), Vector2.ZERO, "a walk just stops")
	assert_eq(PoseBeat.lost(Vector2(8.0, 0.0), Vector2(7.0, 0.0)), Vector2.ZERO, "still going")
	var stand: PoseDrawing = _winch(Vector2i(1, 0))
	stand.place.origin.y = -0.4 * stand.marks().cell.y
	var c: PoseCarry = PoseCarry.new(&"machine")
	c.follow(stand, PoseBeat.Kind.REST, 1)
	c.tip(PoseBeat.lost(Vector2(8.0, 0.0), Vector2.ZERO))
	var most: float = 0.0
	for _t: int in 40:
		c.follow(stand, PoseBeat.Kind.REST, 1)
		for i: int in c.offsets().size():
			most = maxf(most, c.offsets()[i].x)
			if stand.marks().pace[i] >= PoseSettle.FOOT_PACE:
				assert_lt(c.offsets()[i].length(), 0.01, "a foot stays where it is")
	assert_between(most, 1.5, 16.0, "his head goes on")
	assert_false(c.live(), "and he is upright again")


func test_only_the_card_that_shows_him_is_bent() -> void:
	var cards: Array[Sprite2D] = []
	for i: int in 2:
		var s: Sprite2D = Sprite2D.new()
		s.texture = load(NewFoeCard.ART % "winch") as Texture2D
		s.hframes = PoseMarks.of(NewFoeCard.ART % "winch").cols
		s.vframes = PoseMarks.of(NewFoeCard.ART % "winch").lines
		s.frame_coords = Vector2i(1, 3 + 2 * i)
		add_child_autofree(s)
		cards.append(s)
	var body: WeightedCard = WeightedCard.new(&"king")
	for i: int in 2:
		var d: PoseDrawing = PoseDrawing.of_sprite(cards[i], Vector2.ZERO)
		body.step(cards[i], d, i, PoseBeat.Kind.SPENT)
	assert_true(body.bends(cards[1]), "his limbs travel on the card he changed to")
	assert_false(body.bends(cards[0]), "the card he left stays hidden")
	body.let_go()
	assert_false(body.bends(cards[1]), "and a body let go is drawn as painted")
