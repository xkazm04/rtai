extends GutTest

const SCALE: Vector2 = Vector2(0.29792386, 0.29792386)
const FACE: Vector2i = Vector2i(1, 0)
const RUN: String = "p70/cop_patrol_planted8_armed_run.png"
const WALK: String = "p70/cop_patrol_planted8_armed_walk.png"


func _frame(feed: RigFeed, actor: int) -> FoeHandoff:
	@warning_ignore_start("return_value_discarded")
	feed.put(0, 0, BodyPlan.Kind.RIVET, Vector2.ZERO, Vector2.ZERO)
	feed.put(1, actor, BodyPlan.Kind.COP, Vector2.ZERO, Vector2.ZERO)
	@warning_ignore_restore("return_value_discarded")
	feed.flags[1] = RigFeed.Flag.CONTACT
	return feed.contacts(1)


func _card(path: String = RUN) -> StreetCopWalk.Contact:
	var contact: StreetCopWalk.Contact = StreetCopWalk.Contact.new()
	contact.configure(path)
	return contact


func test_a_run_continues_across_rig_handover_in_both_directions() -> void:
	var feed := RigFeed.new(2)
	var reference: StreetCopWalk.Contact = _card()
	var card: StreetCopWalk.Contact = _card()
	var at := Vector2(3300, 40)
	var d := Vector2(1.95, 1.03)
	for frame: int in 34:
		var handoff: FoeHandoff = _frame(feed, 59)
		if frame == 9 or frame == 22:
			card.reset()
			card = _card()
		handoff.follow(card, 59)
		at += d
		var xf: Transform2D = FoeFootprint.place(card, at, FACE, SCALE, d)
		var direct: Transform2D = FoeFootprint.place(reference, at, FACE, SCALE, d)
		assert_eq(card.cell, reference.cell)
		assert_eq(xf, direct)
		assert_eq(card.support.shoe, reference.support.shoe)


func test_a_grounded_walk_can_enter_a_run_on_a_turn_without_reaching_for_the_other_side() -> void:
	# Live contractor 57 curved left through the run threshold on seed 6.
	var feed := RigFeed.new(2)
	var walk: StreetCopWalk.Contact = _card("p70/" + CastContractorAnchors.EIGHT)
	var at := Vector2(6804, 23.68)
	var delta := Vector2(-0.4, -1.13)
	var scale_px := Vector2.ONE * 0.283333
	for frame: int in 4:
		_frame(feed, 57).follow(walk, 57)
		at += delta
		@warning_ignore("return_value_discarded")
		FoeFootprint.place(walk, at, Vector2i(1, 1), scale_px, delta)
	var run: StreetCopWalk.Contact = _card("p70/" + CastContractorAnchors.RUN_EIGHT)
	var corner := Vector2(-0.29, -1.27)
	_frame(feed, 57).follow(run, 57)
	@warning_ignore("return_value_discarded")
	FoeFootprint.place(run, at + corner, Vector2i(2, 1), scale_px, corner)
	assert_true(run.support.book.running)
	assert_ne(run.support, walk.support)
	assert_lt(walk.support.shoe.distance_to(run.support.shoe), 3.0)


func test_fourth_rate_rig_keeps_the_support_until_the_visible_card_retires() -> void:
	var feed := RigFeed.new(2)
	var near: StreetCopWalk.RigContact = StreetCopWalk.RigContact.new()
	near.sprite = add_child_autofree(Sprite2D.new())
	near.actor = 5
	near.pinned = true
	near.configure(WALK)
	near.history = _frame(feed, 5)
	near.history.follow(near, 5)
	@warning_ignore("return_value_discarded")
	FoeFootprint.place(near, Vector2(500, 60), FACE, SCALE, Vector2.LEFT)
	for skipped: int in 3:
		@warning_ignore("return_value_discarded")
		_frame(feed, 5)
		near.pin()
	var far: StreetCopWalk.Contact = _card(WALK)
	_frame(feed, 5).follow(far, 5)
	assert_eq(far.support, near.support)
	near.sprite.hide()
	@warning_ignore("return_value_discarded")
	_frame(feed, 5)
	near.pin()
	var returned: StreetCopWalk.Contact = _card(WALK)
	_frame(feed, 5).follow(returned, 5)
	assert_ne(returned.support, near.support)


func test_contact_history_expires_after_a_missing_drawing() -> void:
	var feed := RigFeed.new(2)
	var card: StreetCopWalk.Contact = _card()
	_frame(feed, 9).follow(card, 9)
	var previous: FoeSupport = card.support
	card.reset()
	@warning_ignore("return_value_discarded")
	_frame(feed, 9)
	_frame(feed, 9).follow(card, 9)
	assert_ne(card.support, previous)


func test_a_different_actor_or_changed_gait_cannot_inherit_the_old_phase() -> void:
	var feed := RigFeed.new(2)
	var initial: StreetCopWalk.Contact = _card()
	_frame(feed, 9).follow(initial, 9)
	var handoff: FoeHandoff = _frame(feed, 10)
	var other: StreetCopWalk.Contact = _card()
	handoff.follow(other, 10)
	assert_ne(initial.support, other.support)
	var walk: StreetCopWalk.Contact = _card(WALK)
	handoff.follow(walk, 9)
	assert_ne(initial.support, walk.support)
	assert_false(walk.support.book.running)
	feed.flags[1] = 0
	assert_null(feed.contacts(1))
