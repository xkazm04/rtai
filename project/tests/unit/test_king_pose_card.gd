extends GutTest
## n38 gap 1: through a blow on foot the King's pose card (the generated wind-up, strike and
## recovery cells) stands in for his bust card (KingPoseCard).


func _fight() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(9).stream(spec.rng), Vector2(10, 4))
	(f.moves as KingMoves).arm(f, KingDuel.shipped())
	f.start(1)
	return f


func test_the_sheet_is_five_facings_by_three_poses() -> void:
	var tex: Texture2D = KingPoseCard.sheet(55)
	assert_not_null(tex, "art/p55/king_bust_poses.png")
	assert_eq(tex.get_width(), 272 * KingPoseCard.COLS)
	assert_eq(tex.get_height(), 320 * KingPoseCard.ROWS)
	assert_null(KingPoseCard.sheet(90), "straight down there is no card, so no poses")
	var reel: Texture2D = KingPoseCard.sheet(55, KingPoseCard.REEL_DIR)
	assert_not_null(reel, "art/p55/king_bust_reel.png")
	assert_eq(reel.get_width(), 272 * KingPoseCard.COLS)
	assert_eq(reel.get_height(), 320)


func test_each_beat_of_a_blow_has_its_pose() -> void:
	var f: BossFight = _fight()
	assert_eq(KingPoseCard.pose_of(f, false), KingPoseCard.Pose.NONE, "between blows: the card")
	f.attack = f.spec.attacks[&"press_crush"]
	f.state = BossFight.State.WINDUP
	assert_eq(KingPoseCard.pose_of(f, false), KingPoseCard.Pose.WINDUP)
	assert_eq(
		KingPoseCard.pose_of(f, true), KingPoseCard.Pose.WINDUP, "on the throne he hunches too"
	)
	f.state = BossFight.State.ACTIVE
	assert_eq(KingPoseCard.pose_of(f, false), KingPoseCard.Pose.STRIKE)
	f.state = BossFight.State.RECOVER
	assert_eq(KingPoseCard.pose_of(f, true), KingPoseCard.Pose.NONE, "on the throne he sits back")
	f.t = KingPoseCard.FOLLOW_TICKS
	assert_eq(KingPoseCard.pose_of(f, false), KingPoseCard.Pose.STRIKE, "the follow-through")
	f.t = KingPoseCard.FOLLOW_TICKS + 1
	assert_eq(KingPoseCard.pose_of(f, false), KingPoseCard.Pose.RECOVER)
	f.state = BossFight.State.DOWN
	assert_eq(KingPoseCard.pose_of(f, false), KingPoseCard.Pose.REEL, "a broken stance: he reels")


func test_a_blow_with_no_shape_keeps_the_card() -> void:
	var f: BossFight = _fight()
	f.attack = f.spec.attacks[&"decree"]
	f.state = BossFight.State.WINDUP
	assert_eq(KingPoseCard.pose_of(f, false), KingPoseCard.Pose.NONE)


## n39 round 2: the gang's leap has no shape of its own (it only calls two riders off the
## boards); round 1 gave it a gesture row that the pose card never showed.
func test_the_leap_shows_his_gesture_on_the_throne_under_the_flag() -> void:
	var f: BossFight = _fight()
	f.phase = 0
	f.attack = f.spec.attacks[&"gang_leap"]
	f.state = BossFight.State.WINDUP
	assert_eq(f.attack.shape, BossAttack.Shape.NONE, "the row this test is about")
	BossPoseFlag.forced = 0
	assert_eq(KingPoseCard.pose_of(f, true), KingPoseCard.Pose.NONE, "off: the n38 throne")
	BossPoseFlag.forced = 1
	assert_eq(KingPoseCard.pose_of(f, true), KingPoseCard.Pose.WINDUP, "he bellows them off")
	BossPoseFlag.forced = -1
