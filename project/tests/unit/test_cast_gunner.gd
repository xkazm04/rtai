extends GutTest
## Robot gunner A: the card replaces his robot rig's drawing only; sim state is only read.


func after_each() -> void:
	MachineJolt.forced = -1


func test_gunner_card_walks_the_eight_at_both_pitches() -> void:
	CastMulroneyPreview.enable(FoeGunnerCardView.ID)
	var cards: CastCards = CastCards.shipped()
	for pitch: String in ["p55", "p70"]:
		var sheets: CastCards.Sheets = cards.lookup(FoeGunnerCardView.ID, pitch)
		assert_not_null(sheets)
		assert_true(sheets.walk.ends_with(CastGunnerAnchors.EIGHT), pitch)
		assert_true(CastCards.anchored(sheets.walk))
		assert_true(CastCards.padded(sheets.attack))
		assert_false(CastCards.padded(sheets.fall))
		assert_eq(CastCardKinds.four_of(CastGunnerAnchors.EIGHT), CastGunnerAnchors.FOUR)
		assert_eq(CastCardKinds.foe_marks(CastGunnerAnchors.EIGHT, pitch == "p55").size(), 40)
	CastCards._library = null


func test_gunner_card_draws_walk_hit_fall_and_leaves_other_robots_alone() -> void:
	MachineJolt.forced = 0
	var previous: ViewMode = ViewMode.shared()
	CastMulroneyPreview.enable(FoeGunnerCardView.ID)
	ViewMode.select("combo")
	var host: ArenaRobotRigs = add_child_autofree(ArenaRobotRigs.new())
	host.add_child(host.deaths)
	host.arena = CombatArena.new(
		CombatTuning.shipped(), Events, RngRegistry.new(5).stream(&"combat")
	)
	var rig: CutRig = CutRig.new()
	host.add_child(rig)
	var h: Fighter = Fighter.new()
	h.archetype = &"war_machine_x"
	h.machine = true
	assert_true(FoeGunnerCardView.show_rig(host, h, rig, true))
	assert_false(rig.has_meta(FoeGunnerCardView.CARD))
	h.archetype = FoeGunnerCardView.ID
	h.hp = 10.0
	h.pos = Vector2(3, 4)
	h.facing = Vector2.LEFT
	assert_false(FoeGunnerCardView.show_rig(host, h, rig, true))
	var card: FoeGunnerCardView = rig.get_meta(FoeGunnerCardView.CARD)
	assert_eq(card.position, h.pos * SimConst.PX_PER_M)
	assert_eq(card.texture.resource_path, card.pose.sheets.walk)
	h.hurt_tick = host.arena.tick
	card.update_fighter(h, host.arena)
	assert_eq(card.texture.resource_path, card.pose.sheets.hit)
	h.hp = 0.0
	host.arena.tick += SimClock.TICK_RATE * 2
	card.update_fighter(h, host.arena)
	assert_eq(card.texture.resource_path, card.pose.sheets.fall)
	ViewMode._shared = previous
	CastCards._library = null


func test_gunner_row_is_on_after_the_n28_audit() -> void:
	CastCards._library = null
	assert_not_null(CastCards.shipped().lookup(FoeGunnerCardView.ID, "p70"))


func test_run_plants_the_first_two_contacts_from_touchdown() -> void:
	var pose: CastCardPose = CastCardPose.new()
	pose.sheets = CastCards.shipped().lookup(&"robot_gunner", "p70")
	pose.run_velocity = Vector2.RIGHT * 2.2
	var card: CastFarCard = add_child_autofree(CastFarCard.new())
	var h: Fighter = Fighter.new()
	h.hp = 10
	h.facing = Vector2.RIGHT
	var planted: Dictionary[int, Vector2] = {}
	for tick: int in 65:
		h.pos += pose.run_velocity * SimClock.TICK_DT
		card.draw_pose(pose, h, true, tick)
		assert_eq(card.texture.resource_path, pose.sheets.run)
		var row: int = card.frame_coords.y
		var placed: Transform2D = card.transform
		card.draw_pose(pose, h, false, tick)
		assert_eq(card.frame_coords.y, row, "a repeated render holds the drawing")
		assert_eq(card.transform, placed, "a repeated render holds the contact")
		if row % 4 == 3:
			continue
		var mark: Vector4 = CastGunnerAnchors.RUN70[card.frame_coords.x * 8 + row]
		var at: Vector2 = card.transform * Vector2(mark.x, mark.y)
		var support: int = row >> 2
		if not planted.has(support):
			planted[support] = at
		assert_lt(at.distance_to(planted[support]), 0.02, "boot %d at tick %d" % [support, tick])
	assert_eq(planted.size(), 2)
	pose.run_velocity = Vector2.ZERO
	card.draw_pose(pose, h, false, 65)
	assert_eq(card.texture.resource_path, pose.sheets.walk)


func test_only_a_fresh_run_seeds_the_contact_heading_and_landing() -> void:
	var pose: CastCardPose = CastCardPose.new()
	pose.sheets = CastCards.shipped().lookup(&"robot_gunner", "p70")
	pose.run_velocity = Vector2.RIGHT * 2.2
	var contact: StreetCopWalk.Contact = StreetCopWalk.Contact.new()
	contact.configure(pose.sheets.walk)
	pose.prime_run(contact, pose.sheets.walk)
	assert_eq(contact.travel, Vector2.ZERO)
	contact.configure(pose.sheets.run)
	pose.prime_run(contact, pose.sheets.run)
	var landing: Vector2 = Vector2.RIGHT * CastGunnerAnchors.RUN_STEP_M * SimConst.PX_PER_M * 2
	assert_eq(contact.registered.eased_landing, landing)
	contact.last = Vector2.ONE
	pose.run_velocity = Vector2.LEFT * 2.2
	pose.prime_run(contact, pose.sheets.run)
	assert_eq(contact.travel, Vector2.RIGHT)
	assert_eq(contact.registered.eased_landing, landing)


func test_new_rig_contact_distinguishes_feed_and_registered_run_headings() -> void:
	var rig: CutRig = autofree(CutRig.new())
	rig.actor_id = 17
	rig.vel_in = Vector2.LEFT * SimConst.PX_PER_M
	rig.head_card = Sprite2D.new()
	rig.add_child(rig.head_card)
	var pose: CastCardPose = CastCardPose.new()
	pose.actor_id = rig.actor_id
	pose.sheets = CastCards.shipped().lookup(&"contractor", "p70")
	pose.run_velocity = Vector2.RIGHT * 3.0
	var contact: StreetCopWalk.RigContact = StreetCopWalk.RigContact.new()
	contact.configure(pose.sheets.run)
	contact.sprite = rig.head_card
	contact.sprite.texture = StreetStrips.get_tex(pose.sheets.run)
	CastCardPose.prime_rig_contact(rig, contact)
	assert_eq(contact.travel, Vector2.LEFT)
	assert_true(pose.bind(rig))
	CastCardPose.prime_rig_contact(rig, contact)
	assert_eq(contact.travel, Vector2.RIGHT)


func test_turning_at_the_same_position_draws_the_new_run_facing() -> void:
	var pose: CastCardPose = CastCardPose.new()
	pose.sheets = CastCards.shipped().lookup(&"robot_gunner", "p70")
	var card: CastFarCard = add_child_autofree(CastFarCard.new())
	var h: Fighter = Fighter.new()
	h.hp = 10
	h.facing = Vector2.RIGHT
	pose.run_velocity = h.facing * 2.2
	card.draw_pose(pose, h, true, 10)
	var profile: Transform2D = card.transform
	h.facing = Vector2.UP
	pose.run_velocity = h.facing * 2.2
	card.draw_pose(pose, h, false, 11)
	assert_eq(card.frame_coords, Vector2i(4, 0))
	assert_ne(card.transform, profile)
