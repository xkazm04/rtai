extends GutTest
## n45 late-waves: the next street block's strokes and art are worked out in the wave before.


func _street() -> GauntletStreet:
	return GauntletStreet.new(RngRegistry.new(42))


func test_the_next_block_is_the_one_the_street_then_lays() -> void:
	var street: GauntletStreet = _street()
	for _i: int in 12:
		var told: GauntletSegment = GauntletBlockAhead.next_block(street)
		assert_true(street.advance_to(street.current().end_x()))
		var laid: GauntletSegment = street.window[-1]
		assert_eq(told.id, laid.id)
		assert_eq(told.start_x, laid.start_x)


func test_looking_ahead_leaves_the_sequence_alone() -> void:
	var looked: GauntletStreet = _street()
	var plain: GauntletStreet = _street()
	for _i: int in 12:
		for _k: int in 3:
			assert_not_null(GauntletBlockAhead.next_block(looked))
		assert_eq(looked.advance_to(looked.current().end_x()), true)
		assert_eq(plain.advance_to(plain.current().end_x()), true)
		assert_eq(looked.window[-1].id, plain.window[-1].id)


func test_the_work_waits_for_the_quiet_and_then_goes_a_piece_a_frame() -> void:
	var street: GauntletStreet = _street()
	var ahead: GauntletBlockAhead = GauntletBlockAhead.new()
	ahead.step(street)
	assert_true(street.advance_to(street.current().end_x()))
	for _i: int in GauntletBlockAhead.QUIET_FRAMES:
		ahead.step(street)
		assert_eq(ahead.left(), 0)
	ahead.step(street)
	var pieces: int = ahead.left()
	assert_gt(pieces, 0)
	ahead.step(street)
	assert_eq(ahead.left(), pieces - 1)
	for _i: int in pieces:
		ahead.step(street)
	assert_eq(ahead.left(), 0)


func test_a_road_chosen_between_waves_is_followed_at_once() -> void:
	var street: GauntletStreet = _street()
	var ahead: GauntletBlockAhead = GauntletBlockAhead.new()
	assert_true(street.advance_to(street.current().end_x()))
	ahead.step(street)
	for id: StringName in RouteStreet.places(street):
		if id != street.window[-1].id:
			var x: float = street.window.pop_back().start_x
			var at: int = RouteStreet.places(street).find(id)
			street.window.append(GauntletSegment.new(street._table, street._rows[at], x))
			break
	for _i: int in GauntletBlockAhead.SOON_FRAMES + 1:
		ahead.step(street)
	assert_gt(ahead.left(), 0)


func test_the_block_then_finds_its_strokes_ready() -> void:
	var was: bool = LookN39.on()
	var street: GauntletStreet = _street()
	var ahead: GauntletBlockAhead = GauntletBlockAhead.new()
	for _i: int in GauntletBlockAhead.QUIET_FRAMES + 200:
		ahead.step(street)
	var kept: int = PropShadowInk._kept.size()
	assert_true(street.advance_to(street.current().end_x()))
	var boxes: Array[PackedVector2Array] = []
	var offs: PackedVector2Array = GauntletPropShadows.casts(boxes, street.window[-1])
	assert_eq(boxes.is_empty(), not was)
	for i: int in boxes.size():
		assert_gt(PropShadowInk.inked(boxes[i], offs[i]).size(), 0)
	assert_eq(PropShadowInk._kept.size(), kept, "nothing was left to work out")
