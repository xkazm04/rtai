extends GutTest

var _f: BossFight


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	var rng: RngRegistry = RngRegistry.new(11)
	_f = BossFight.new(spec, rng.stream(spec.rng), Vector2.ZERO)
	_f.brain = BossBrain.new(_f, rng.stream(&"pose"))
	_f.start()


func _wind(id: StringName, t: int) -> void:
	_f.begin(_f.spec.attacks[id], Vector2.RIGHT * 2.0)
	_f.t = t
	_f.locked = _f.tell_left() <= _f.attack.lock


func test_every_pair_of_hands_is_distinct_by_tick_nine() -> void:
	var poses: Array[Vector4] = []
	for id: StringName in _f.spec.attacks:
		_wind(id, 9)
		var left: Vector2 = TorqueRigPose.hand(_f, BodyPlan.L)
		var right: Vector2 = TorqueRigPose.hand(_f, BodyPlan.R)
		var pose: Vector4 = Vector4(left.x, left.y, right.x, right.y)
		for other: Vector4 in poses:
			assert_gt(pose.distance_to(other), 0.25, id)
		poses.append(pose)
	assert_eq(poses.size(), 9)


func test_cross_cocks_on_lock_strikes_and_relaxes_then_closes() -> void:
	_wind(&"cross", 9)
	assert_almost_eq(TorqueRigPose.hand(_f, BodyPlan.R), TorqueRigPose.BACK, Vector2.ONE * 0.0001)
	_wind(&"cross", 10)
	assert_almost_eq(TorqueRigPose.hand(_f, BodyPlan.R).x, -0.68, 0.0001)
	_f.state = BossFight.State.ACTIVE
	assert_eq(TorqueRigPose.hand(_f, BodyPlan.R), TorqueRigPose.STRAIGHT)
	assert_eq(TorqueRigPose.hand(_f, BodyPlan.L), TorqueRigPose.GUARD)
	_f.state = BossFight.State.RECOVER
	_f.t = roundi(_f.attack.recovery * 0.5)
	assert_almost_eq(TorqueRigPose.hand(_f, BodyPlan.R), Vector2(0.2, 0.49), Vector2.ONE * 0.0001)
	_f.t = _f.attack.recovery
	assert_almost_eq(TorqueRigPose.hand(_f, BodyPlan.R), TorqueRigPose.GUARD, Vector2.ONE * 0.0001)
	_wind(&"feint", 9)
	_f.state = BossFight.State.ACTIVE
	assert_eq(TorqueRigPose.hand(_f, BodyPlan.L), TorqueRigPose.GUARD)


func test_flash_tracks_the_solved_hand_and_preserves_the_original_guard() -> void:
	var rig: CutRig = add_child_autofree(CutRig.new())
	rig.setup(ThugPlan.build(1.0), RigVariant.rivet())
	rig.tilt_up = Vector2.ZERO
	rig.snap_facing(0.0)
	rig.drive(SimClock.TICK_DT)
	var fx: Node2D = add_child_autofree(Node2D.new())
	fx.position = Vector2(15, -20)
	fx.scale = Vector2.ONE * 2.0
	var s: int = BodyPlan.R
	var original: Vector3 = rig.plan.hand_ready[s]
	_wind(&"cross", 9)
	TorqueRigPose.pose(rig, _f)
	assert_eq(rig.plan.hand_ready[s], original)
	var arm: RigLimbs = rig.sides[s]
	assert_lt(arm.j_hand.x, arm.j_shoulder.x)
	var actual: Vector2 = fx.to_global(TorqueRigPose.tip(rig, fx, &"cross"))
	assert_almost_eq(actual, rig.torso.to_global(arm.j_hand), Vector2.ONE * 0.0001)
	var before: Vector2 = arm.j_hand
	_f.brain = null
	_f.state = BossFight.State.ACTIVE
	TorqueRigPose.pose(rig, _f)
	assert_eq(arm.j_hand, before)
