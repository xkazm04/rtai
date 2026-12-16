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
