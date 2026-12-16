extends GutTest

var _guard: TestStateGuard
var _head: Node2D
var _card: Sprite2D
var _contact: StreetCopWalk.RigContact
var _slump: StanceSlump


func before_each() -> void:
	_guard = TestStateGuard.snapshot(get_tree())
	_head = add_child_autofree(Node2D.new())
	_card = Sprite2D.new()
	_head.add_child(_card)
	_card.texture = StreetStrips.get_tex(
		StreetWalkerCards.DIR + "p70/" + CastContractorAnchors.WALK
	)
	_card.hframes = 5
	_card.vframes = 8
	_card.frame_coords = Vector2i(2, 1)
	_contact = StreetCopWalk.RigContact.new()
	_contact.configure(_card.texture.resource_path)
	_contact.sprite = _card
	_card.set_meta(StreetCopWalk.CONTACT, _contact)
	_slump = autofree(StanceSlump.new())


func after_each() -> void:
	_guard.restore(get_tree())


func test_break_loads_immediately_and_releases_without_a_late_standing_frame() -> void:
	for span: int in [1, 2, 5, 28]:
		var strongest: float = 0.0
		for left: int in range(span, 0, -1):
			var weight: float = StanceSlump.bend(left, span)
			assert_gt(weight, 0.0)
			assert_eq(weight, StanceSlump.bend(span - left + 1, span))
			strongest = maxf(strongest, weight)
		assert_eq(strongest, 1.0)
		assert_eq(StanceSlump.bend(0, span), 0.0)
	assert_almost_eq(StanceSlump.bend(28, 28), 1.0 / 3.0, 0.0001)
	assert_eq(StanceSlump.bend(26, 28), 1.0)


func test_recovery_keeps_the_sole_when_the_head_turns_on_a_skipped_pose() -> void:
	_head.rotation = -2.02
	var foot: Vector4 = _contact.registered.marks[2 * 8 + 1]
	var sole := Vector2(foot.x, foot.y)
	var at := Vector2(947, 541)
	_slump.hold(_card, at, 0.421)
	assert_almost_eq(_card.global_rotation, 0.421, 0.001)
	assert_almost_eq(_card.global_transform * sole, at + sole, Vector2.ONE * 0.001)
	_head.rotation = 2.84
	_slump.restore_held()
	assert_almost_eq(_card.global_rotation, 0.0, 0.001)
	assert_almost_eq(_card.global_transform * sole, at + sole, Vector2.ONE * 0.001)


func test_recovery_does_not_replace_a_fresh_interruption() -> void:
	_slump.hold(_card, Vector2.ZERO, -0.38)
	var blow := Transform2D(0.13, Vector2(-4, 16))
	_card.global_transform = blow
	_slump.restore_held()
	assert_true(_card.global_transform.is_equal_approx(blow))


func test_pin_uses_the_world_pose_for_either_lead() -> void:
	_contact.pinned = true
	_card.flip_h = true
	_slump.hold(_card, Vector2.ONE, -0.4)
	_head.rotation = 1.7
	_contact.pin()
	assert_almost_eq(_card.global_rotation, -0.4, 0.001)


func test_flag_needs_an_ordinary_live_wave_and_stays_out_of_replay() -> void:
	var events: EventBus = autofree(EventBus.new())
	var street := GauntletCombat.new(
		CombatTuning.shipped(), events, RngRegistry.new(2).stream(&"combat")
	)
	street.run = GauntletRun.new()
	street.note_roster(&"gauntlet", [&"contractor"])
	street.wave_live = true
	LaunchArgs.parse([])
	assert_false(EnemyRigFeed.contact_on(street))
	LaunchArgs.parse(["--contact-n42=on"])
	assert_true(EnemyRigFeed.contact_on(street))
	assert_false(FlagRegistry.shared().sim_flags().has(EnemyRigFeed.CONTACT))
	street.note_roster(&"gauntlet", [&"contractor", &"war_machine"])
	assert_false(EnemyRigFeed.contact_on(street))
	street.note_roster(&"gauntlet", [&"contractor"])
	assert_false(EnemyRigFeed.contact_on(street), "boss adds stay excluded")
