extends GutTest

const SCALE: Vector2 = Vector2(0.35, 0.35)
const PROFILE: Vector2i = Vector2i(2, 1)

var _guard: TestStateGuard


func before_each() -> void:
	_guard = TestStateGuard.snapshot(get_tree())


func after_each() -> void:
	_guard.restore(get_tree())


func test_wall_stops_the_run_clock_without_losing_a_duplicate_render() -> void:
	var pose := CastCardPose.new()
	var feed := RigFeed.new(1)
	@warning_ignore("return_value_discarded")
	feed.put(0, 49, BodyPlan.Kind.COP, Vector2.ZERO, Vector2.RIGHT * 128)
	feed.flags[0] = RigFeed.Flag.CONTACT
	pose.tick = 3678
	pose.run_velocity = Vector2.RIGHT * 4.2
	pose.track_contact(feed, 0)
	assert_eq(pose.run_velocity, Vector2.RIGHT * 4.2)
	feed.vel[0] = Vector2.ZERO
	pose.track_contact(feed, 0)
	assert_eq(pose.run_velocity, Vector2.RIGHT * 4.2)
	pose.tick += 1
	pose.track_contact(feed, 0)
	assert_eq(pose.run_velocity, Vector2.ZERO)
	pose.run_velocity = Vector2.RIGHT * 4.2
	feed.flags[0] = 0
	pose.track_contact(feed, 0)
	assert_eq(pose.run_velocity, Vector2.RIGHT * 4.2, "unchanged with the option off")


func test_reduced_motion_releases_an_already_held_brake_without_moving_the_shoe() -> void:
	var contact: StreetCopWalk.Contact = StreetCopWalk.Contact.new()
	contact.configure("p55/" + CastDoorAnchors.SHEET)
	LaunchArgs.parse([])
	var at := Vector2(32, 90)
	var xf: Transform2D = FoeFootprint.place(contact, at, PROFILE, SCALE, Vector2.LEFT)
	at.x -= 0.25
	xf = FoeFootprint.place(contact, at, PROFILE, SCALE, Vector2.LEFT * 0.25)
	var planted: Vector2 = contact.support.shoe
	var p: Vector4 = contact.support.book.ink(PROFILE, contact.cell)
	var upper := Vector2(p.z, p.w)
	LaunchArgs.parse(["--reduced-motion"])
	var rest: Transform2D = FoeFootprint.place(contact, at, PROFILE, SCALE, Vector2.ZERO)
	assert_gt((xf * upper).y, (rest * upper).y + 0.5)
	assert_almost_eq(planted, contact.support.shoe, Vector2.ONE * 0.001)
	assert_eq(FoeFootprint.place(contact, at, PROFILE, SCALE, Vector2.ZERO), rest)


func test_the_observed_support_survives_an_acted_pose_without_feeding_back() -> void:
	var contact: StreetCopWalk.Contact = StreetCopWalk.Contact.new()
	contact.configure("p70/" + CastContractorAnchors.EIGHT)
	var at := Vector2(320, 80)
	var base: Transform2D = FoeFootprint.place(contact, at, PROFILE, SCALE, Vector2.RIGHT)
	assert_eq(contact.registered.marks, ContractorSoles.WALK70)
	contact.placed.origin += Vector2(40, 100)
	var fresh: Transform2D = FoeFootprint.place(contact, at, PROFILE, SCALE, Vector2.ZERO)
	assert_eq(fresh, base)
	contact.reset()
	assert_null(contact.support)
	assert_eq(contact.registered.marks, CastContractorAnchors.WALK70)
	assert_false(contact.last.is_finite())


func test_the_published_shoe_is_local_and_clears_on_flight_and_interruption() -> void:
	var card: Sprite2D = autofree(Sprite2D.new())
	var contact: StreetCopWalk.Contact = StreetCopWalk.Contact.new()
	contact.configure("p55/" + CastGunnerAnchors.RUN_EIGHT)
	var saw_flight: bool = false
	for i: int in 60:
		var at: Vector2 = Vector2.LEFT * (i * 1.7)
		var xf: Transform2D = FoeFootprint.place(contact, at, PROFILE, SCALE, Vector2.LEFT)
		FoeFootprint.publish(card, contact.support)
		if contact.cell % 4 == 3:
			saw_flight = true
			assert_false(card.has_meta(FoeFootprint.SOLE))
		else:
			var sole: Vector2 = card.get_meta(FoeFootprint.SOLE)
			assert_almost_eq(xf * sole, contact.support.shoe, Vector2.ONE * 0.001)
			FoeFootprint.publish(card)
			assert_false(card.has_meta(FoeFootprint.SOLE))
	assert_true(saw_flight)


func test_an_active_rig_does_not_carry_support_to_the_next_actor() -> void:
	var rig: CutRig = add_child_autofree(CutRig.new())
	var card := Sprite2D.new()
	rig.add_child(card)
	card.texture = StreetStrips.get_tex(StreetWalkerCards.DIR + "p55/" + StreetCopWalk.EIGHT)
	card.hframes = 5
	card.vframes = 8
	card.frame_coords = Vector2i(2, 0)
	card.scale = SCALE
	StreetCopWalk.bind(card, card.texture.resource_path)
	rig.actor_id = 16
	rig.contact_steps = FoeHandoff.new()
	StreetCopWalk.plant(rig, card)
	var contact: StreetCopWalk.RigContact = card.get_meta(StreetCopWalk.CONTACT)
	var step: FoeSupport = contact.support
	assert_true(contact.pinned)
	rig.actor_id = 17
	StreetCopWalk.plant(rig, card)
	assert_ne(contact.support, step)
	assert_eq(contact.actor, 17)
	rig.contact_steps = null
	StreetCopWalk.plant(rig, card)
	assert_false(contact.pinned)
	assert_false(card.has_meta(FoeFootprint.SOLE))
	assert_null(contact.support)
	StreetCopWalk.bind(card, "")
	assert_false(card.has_meta(StreetCopWalk.CONTACT))


func test_lobber_opens_near_the_body_before_the_first_diagonal_step() -> void:
	# The back drawing at the end of recovery faces straight up for one tick.
	var step := FoeSupport.new(FoeSupportProfile.pair(&"lobber"))
	var at := Vector2(5008, 125)
	var scale_px := Vector2.ONE * 0.324
	var back := Vector2i(4, 0)
	var xf: Transform2D = step.draw(at, back, scale_px, Vector2.ZERO)
	var held: Vector2 = step.shoe
	var ink: Vector4 = step.book.ink(back, 0)
	assert_lt(absf((xf * Vector2(ink.z, ink.w)).x - at.x), 15.0)
	assert_eq(step.draw(at, back, scale_px, Vector2.ZERO), xf)
	at.x -= 0.071
	xf = step.draw(at, Vector2i(3, 0), scale_px, Vector2.LEFT)
	assert_lt(step.shoe.distance_to(held), 24.0)
	assert_eq(step.face, Vector2i(3, 0))
	assert_true(xf.is_finite())


func test_low_claw_does_not_set_the_thugs_diagonal_boot_height() -> void:
	var contact: StreetCopWalk.Contact = StreetCopWalk.Contact.new()
	contact.configure("p70/" + CastThugAnchors.EIGHT)
	var at := Vector2(400, 180)
	var upper: Vector2 = Vector2.INF
	for index: int in 70:
		var step := Vector2(0.82, 0.82)
		at += step
		var face := Vector2i(1, 0)
		var xf: Transform2D = FoeFootprint.place(contact, at, face, Vector2.ONE * 0.40, step)
		var mark: Vector4 = contact.support.book.ink(face, contact.cell)
		var current: Vector2 = xf * Vector2(mark.z, mark.w) - at
		assert_gt(contact.support.shoe.y - at.y, -16.0)
		if upper.is_finite():
			assert_lt(upper.distance_to(current), 8.0)
		upper = current


func test_far_card_attack_clears_support_before_copying_the_pose() -> void:
	var pose := CastCardPose.new()
	pose.sheets = CastCards.shipped().lookup(&"contractor", "p55")
	pose.actor_id = 5
	pose.contact_step = true
	var card: CastFarCard = add_child_autofree(CastFarCard.new())
	var h := Fighter.new()
	h.facing = Vector2.LEFT
	h.pos = Vector2(4, 2)
	h.id = 5
	card.draw_pose(pose, h, false, 50)
	assert_true(card.has_meta(FoeFootprint.SOLE))
	pose.attack = 1
	card.draw_pose(pose, h, false, 51)
	assert_eq(card.texture.resource_path, pose.sheets.attack)
	assert_false(card.has_meta(FoeFootprint.SOLE))
	pose.attack = -1
	h.pos.x += 0.04
	card.draw_pose(pose, h, true, 52)
	assert_true(card.has_meta(FoeFootprint.SOLE))
	assert_lt(card.position.distance_to(h.pos * SimConst.PX_PER_M), 12.0)
