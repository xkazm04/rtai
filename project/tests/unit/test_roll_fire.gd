extends GutTest
## n45 roll-fire: the round that leaves as the roll ends has its gun up in the same tick, a flash
## does not outlive the gun, and a round in the air keeps the muzzle it left. Off, as before.

const SPOT: Vector2 = Vector2(9.0, -4.0)

var _saved: PackedStringArray


func before_each() -> void:
	_saved = TestStateGuard.launch_args()
	RollFire.reset()
	HeldMuzzle.reset()


func after_each() -> void:
	LaunchArgs.parse(_saved)
	RollFire.reset()
	HeldMuzzle.reset()


func _flag(arm: String) -> void:
	LaunchArgs.parse([RollFire.FLAG + "=" + arm])


func _rig() -> CutRig:
	var rig: CutRig = CutRig.new()
	autofree(rig)
	rig.clips.roll(0.3)
	rig.set_meta(RivetDodge.META, RivetDodge.new())
	return rig


func _feed(clip: RigClips.Clip, kind: BodyPlan.Kind = BodyPlan.Kind.RIVET) -> RigFeed:
	var feed: RigFeed = RigFeed.new(1)
	feed.kinds[0] = kind
	feed.clip[0] = clip
	return feed


func _item(at: Vector2) -> Sprite2D:
	var s: Sprite2D = Sprite2D.new()
	s.position = at
	add_child_autofree(s)
	return s


func test_the_first_round_ends_the_rolls_drawing() -> void:
	_flag("on")
	var rig: CutRig = _rig()
	RollFire.rise(rig, _feed(RigClips.Clip.SHOOT), 0)
	assert_false(rig.clips.rolling())
	assert_null(RivetDodge.of(rig))


func test_a_roll_without_a_round_is_drawn_to_its_end() -> void:
	_flag("on")
	var rig: CutRig = _rig()
	RollFire.rise(rig, _feed(RigClips.Clip.NONE), 0)
	RollFire.rise(rig, _feed(RigClips.Clip.SHOOT, BodyPlan.Kind.COP), 0)
	assert_true(rig.clips.rolling())
	assert_not_null(RivetDodge.of(rig))


func test_off_nothing_changes() -> void:
	_flag("off")
	var rig: CutRig = _rig()
	RollFire.rise(rig, _feed(RigClips.Clip.SHOOT), 0)
	RollFire.note(rig)
	assert_true(rig.clips.rolling())
	assert_false(RollFire.tumbles())
	assert_eq(RollFire.tip(_item(Vector2.ZERO), SPOT), SPOT)


func test_in_the_roll_a_flame_keeps_the_muzzle_it_left() -> void:
	_flag("on")
	var ci: Sprite2D = _item(Vector2.ZERO)
	HeldMuzzle.publish(_item(Vector2(100.0, 50.0)), Vector2.ZERO)
	assert_false(RollFire.empty(ci), "the flash of a held gun is drawn")
	HeldMuzzle.reset()
	assert_eq(RollFire.tip(ci, SPOT), SPOT, "no roll: the caller's spot")
	RollFire.note(_rig())
	assert_true(RollFire.empty(ci), "no flash from empty hands")
	assert_almost_eq(
		RollFire.tip(ci, SPOT), Vector2(100.0, 50.0) / Ink.PX_PER_M, Vector2.ONE * 0.001
	)


func test_a_pose_without_a_muzzle_leaves_none_behind() -> void:
	_flag("on")
	var ci: Sprite2D = _item(Vector2.ZERO)
	HeldMuzzle.publish(_item(Vector2(100.0, 50.0)), Vector2.ZERO)
	assert_false(RollFire.empty(ci))
	HeldMuzzle.reset()
	assert_false(RollFire.empty(ci))
	RollFire.note(_rig())
	assert_eq(RollFire.tip(ci, SPOT), SPOT)


func test_no_gun_has_a_flash_while_a_roll_has_his_hands() -> void:
	var art: WeaponArt = WeaponFxArt.art()
	for arm: String in ["off", "on"]:
		_flag(arm)
		RollFire.reset()
		assert_eq(art.muzzle_fx(&"assault_rifle"), &"flash_pistol", "armed, %s" % arm)
		RollFire.note(_rig())
		var due: StringName = &"" if arm == "on" else &"flash_pistol"
		assert_eq(art.muzzle_fx(&"assault_rifle"), due, "in the roll, %s" % arm)
