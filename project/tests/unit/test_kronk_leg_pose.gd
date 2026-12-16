extends GutTest
## n40 bossart (--bossart-n40): Kronk's own legs pose with the duel: planted wide once a slam's
## aim locks, a stomp foot raised through its tell, a knee down when his stance breaks, a lunge
## on the jab; the walk otherwise, and while he moves.


func after_each() -> void:
	BossArtN40.forced = -1
	BossPoseFlag.forced = -1


func _fight() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"kronk")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(6).stream(spec.rng), Vector2.ZERO)
	f.start()
	@warning_ignore("return_value_discarded")
	f.step(300, Vector2(40, 0), 0.6)
	return f


func _pose(f: BossFight, id: StringName, state: BossFight.State, t: int = 1) -> StringName:
	f.attack = f.spec.attacks[id]
	f.state = state
	f.t = t
	return KronkLegPose.of(f, null)


func test_a_locked_slam_plants_him_wide_and_the_stomp_lifts_a_foot() -> void:
	BossArtN40.forced = 1
	var f: BossFight = _fight()
	var w: BossFight.State = BossFight.State.WINDUP
	f.locked = false
	assert_eq(_pose(f, &"magnet_slam", w), &"", "still aiming: he walks")
	f.locked = true
	assert_eq(_pose(f, &"magnet_slam", w), KronkLegPose.WIDE, "the lock plants his feet")
	assert_eq(_pose(f, &"magnet_slam", BossFight.State.ACTIVE), KronkLegPose.WIDE)
	assert_eq(_pose(f, &"magnet_slam_slow", w), KronkLegPose.WIDE, "the delayed slam (duel extra)")
	assert_eq(KronkTrunk.pose_of(f), &"rear", "and rears up like the slam")
	assert_eq(_pose(f, &"stomp", w), KronkLegPose.LIFT, "the stomp's tell")
	assert_eq(_pose(f, &"stomp", BossFight.State.ACTIVE), KronkLegPose.WIDE, "it lands")
	assert_eq(_pose(f, &"claw_jab", BossFight.State.ACTIVE), KronkLegPose.LUNGE)
	assert_eq(_pose(f, &"crane_sweep", w), &"", "a swing's tell walks")
	var a: BossFight.State = BossFight.State.ACTIVE
	assert_eq(_pose(f, &"crane_sweep", a), KronkLegPose.WIDE, "and swings planted")
	assert_eq(_pose(f, &"claw_jab", BossFight.State.RECOVER, 4), KronkLegPose.LUNGE, "held")
	assert_eq(_pose(f, &"claw_jab", BossFight.State.RECOVER, 30), KronkLegPose.LUNGE, "spent")
	f.state = BossFight.State.RECOVER
	assert_eq(KronkLegPose.of(f, null, 2.0), &"", "until he walks on")


func test_what_rivets_defence_does_has_its_own_legs() -> void:
	BossArtN40.forced = 1
	var f: BossFight = _fight()
	f.state = BossFight.State.DOWN
	assert_eq(KronkLegPose.of(f, null), KronkLegPose.KNEEL)
	assert_eq(KronkLegPose.of(f, null, 3.0), KronkLegPose.KNEEL, "down even if slid")
	f.state = BossFight.State.RECOVER
	f.t = -10
	assert_eq(KronkLegPose.of(f, null, 3.0), KronkLegPose.STUMBLE, "a parry's reel stumbles back")
	f.t = 5
	assert_eq(KronkLegPose.of(f, null), &"", "an ordinary recovery")
	f.state = BossFight.State.IDLE
	f.brain = BossBrain.new(f, RngRegistry.new(5).stream(&"brain"))
	var cfg: BossDefenceTable.Row = BossDefenceTable.shipped().rows.get(f.spec.id)
	f.brain.defence = BossDefence.new(cfg, f.body.id)
	f.brain.defence.braced = true
	f.brain.defence.glanced = f.now()
	assert_eq(KronkLegPose.of(f, null), KronkLegPose.CROUCH, "a hit glanced off his brace")
	f.brain.defence.earned = f.now()
	assert_eq(KronkLegPose.of(f, null), KronkLegPose.HEELS, "a perfect parry threw him back")


func test_moving_or_off_he_walks() -> void:
	BossArtN40.forced = 1
	var f: BossFight = _fight()
	f.locked = true
	f.attack = f.spec.attacks[&"magnet_slam"]
	f.state = BossFight.State.WINDUP
	assert_eq(KronkLegPose.of(f, null, 2.0), &"", "planted feet would slide")
	BossArtN40.forced = 0
	assert_eq(KronkLegPose.of(f, null), &"", "flag off: the n38 walk")
	assert_eq(KronkLegPose.of(null, null), &"")


func test_every_pose_strip_is_five_walk_cells() -> void:
	for pose: StringName in KronkLegPose.NAMES:
		var tex: Texture2D = KronkLegPose.sheet(pose)
		assert_not_null(tex, pose)
		if tex != null:
			assert_eq(tex.get_size(), Vector2(1440, 288), "%s: 5 views of a 288 px cell" % pose)


func test_the_lock_stamps_both_feet_once() -> void:
	BossArtN40.forced = 1
	var f: BossFight = _fight()
	var beats: KronkBeats = KronkBeats.new()
	beats.steps = KronkSteps.new()
	f.attack = f.spec.attacks[&"magnet_slam"]
	f.state = BossFight.State.WINDUP
	f.t = 20
	f.locked = false
	beats._plant(f, f.now())
	assert_eq(beats.steps.count(), 0, "still aiming")
	f.locked = true
	beats._plant(f, f.now())
	assert_eq(beats.steps.count(), 2, "a footfall under each foot")
	beats._plant(f, f.now())
	assert_eq(beats.steps.count(), 2, "once per tell")
	BossArtN40.forced = 0
	var off: KronkBeats = KronkBeats.new()
	off.steps = KronkSteps.new()
	off._plant(f, f.now())
	assert_eq(off.steps.count(), 0, "flag off: no stamp")


func test_the_lurch_gathers_low_and_lands_spread() -> void:
	BossArtN40.forced = 1
	var f: BossFight = _fight()
	var m: KronkMoves = KronkMoves.new()
	f.moves = m
	f.attack = null
	f.state = BossFight.State.IDLE
	m.stride.lurch = KronkStride.Lurch.CROUCH
	assert_eq(KronkLegPose.of(f, null), KronkLegPose.CROUCH, "he gathers himself")
	m.stride.lurch = KronkStride.Lurch.LAND
	assert_eq(KronkLegPose.of(f, null), KronkLegPose.WIDE, "and lands on spread feet")
	m.stride.lurch = KronkStride.Lurch.NONE
	assert_eq(KronkLegPose.of(f, null), &"")


## During release the same drawings are loaded through two planted soles.
func test_close_feet_share_the_correction() -> void:
	var at: Vector4 = KronkPads.pair(&"", 2, 4)
	var d: Vector4 = KronkAnkles.solve(at, at + Vector4(-90, 54, 94, -47))
	assert_eq(Vector2(d.x, d.y), Vector2(d.z, d.w))


func test_a_high_crossing_knee_keeps_the_centre_ribbon_face_up() -> void:
	var art: KronkAnkles = KronkAnkles.new()
	art.dip = 30.3
	art.nominal = KronkPads.pair(&"", 3, 5)
	art.adjustment = Vector4(97.9, -37.9, 52.5, 91.0)
	var rails: Vector4 = Vector4(0.0, 0.453125, 0.5572917, 1.0)
	art._bend(Rect2(0, 0, 576, 576), rails, 0.0)
	for i: int in range(0, art._indices.size(), 3):
		var a: Vector2 = art._points[art._indices[i]]
		var b: Vector2 = art._points[art._indices[i + 1]]
		var c: Vector2 = art._points[art._indices[i + 2]]
		assert_gt((b - a).cross(c - a), 0.0)


func test_boot_and_knee_keep_room_to_bend_under_full_chassis_load() -> void:
	var rear: Vector4 = KronkPads.pair(KronkLegPose.WIDE, 8, 0)
	var goal: Vector4 = rear + Vector4(2.0, 2.0, -34.0, -98.0)
	var load_y: float = 28.5
	var motion: Vector4 = KronkAnkles.solve(rear, goal, load_y)
	var height: float = (KronkAnkles.BAND[3] - KronkAnkles.BAND[2]) * 576.0
	assert_gt(height + (motion.w - load_y) * 0.5, height * 0.6)
	assert_almost_eq(motion.x, 2.0, 0.001)
	assert_almost_eq(motion.y, 2.0, 0.001)


func test_crowding_the_shins_does_not_crush_the_inner_boot_edge() -> void:
	for face: int in 10:
		for row: int in 8:
			var at: Vector4 = KronkPads.pair(&"", face, row)
			var goal: Vector4 = at + Vector4(80, 65, -96, -64)
			var motion: Vector4 = KronkAnkles.solve(at, goal, 12.0)
			var seam: float = 2.0 * KronkAnkles._seam(at.z - at.x)
			assert_gte(seam + motion.z - motion.x, 0.49 * seam)
