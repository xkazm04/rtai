extends GutTest
## n39 bossart round 2 (--boss-poses): on the throne the car leans a different way for each blow
## family (KingCarLean) and the gang riders pose with it (KingRiderTells); off, nothing moves.


func after_each() -> void:
	BossPoseFlag.forced = -1


func _fight() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(9).stream(spec.rng), Vector2(10, 4))
	(f.moves as KingMoves).arm(f, KingDuel.shipped())
	f.start(1)
	f.phase = 0  # the procession: he rides the car
	f.aim = Vector2.DOWN
	return f


func _lean(f: BossFight, id: StringName, state: BossFight.State, t: int) -> Vector2:
	f.attack = f.spec.attacks[id]
	f.state = state
	f.t = t
	return KingCarLean.of(f)


func test_each_family_leans_its_own_way_by_tick_twelve() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight()
	var nose: Vector2 = KingBeats.car_dir(f)
	var w: BossFight.State = BossFight.State.WINDUP
	var ram: Vector2 = _lean(f, &"hunt_ram", w, 12)
	assert_lt(ram.dot(nose), -KingCarLean.RAM_PX * 0.8, "the ram squats back")
	var shunt: Vector2 = _lean(f, &"bumper_shunt", w, 12)
	assert_gt(shunt.dot(nose), KingCarLean.SHUNT_PX * 0.5, "the shunt pitches forward")
	var shot: Vector2 = _lean(f, &"coin_volley", w, 12)
	assert_lt(shot.dot(f.aim), -KingCarLean.CANNON_PX * 0.9, "the cannon kicks back off its aim")
	var swat: Vector2 = _lean(f, &"board_swat", w, 12)
	assert_gt(swat.dot(f.aim), KingCarLean.GANG_PX * 0.9, "the gang heels it over at Rivet")
	var far: float = 0.0
	for t: int in range(6, 40):
		far = maxf(far, absf(_lean(f, &"car_spin", w, t).dot(nose.orthogonal())))
	assert_gt(far, KingCarLean.SPIN_PX * 0.8, "the spin rolls side to side")
	assert_almost_eq(_lean(f, &"car_spin", w, 20).dot(nose), 0.0, 0.01, "and never fore and aft")


func test_the_lean_is_held_through_the_blow_and_eases_home() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight()
	assert_eq(_lean(f, &"hunt_ram", BossFight.State.WINDUP, 0), Vector2.ZERO, "it starts square")
	var nose: Vector2 = KingBeats.car_dir(f)
	assert_gt(_lean(f, &"hunt_ram", BossFight.State.ACTIVE, 3).dot(nose), 0.0, "thrown forward")
	var last: int = f.spec.attacks[&"hunt_ram"].recovery
	assert_eq(_lean(f, &"hunt_ram", BossFight.State.RECOVER, last), Vector2.ZERO, "home again")
	f.state = BossFight.State.IDLE
	assert_eq(KingCarLean.of(f), Vector2.ZERO, "between blows only the springs move it")


func test_only_the_shunt_hops() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight()
	var top: float = 0.0
	for t: int in range(8, 30):
		@warning_ignore("return_value_discarded")
		_lean(f, &"bumper_shunt", BossFight.State.WINDUP, t)
		top = minf(top, KingCarLean.body_px(f).y)
	assert_lt(top, -KingCarLean.SHUNT_HOP_PX * 0.8, "it leaves the street")
	@warning_ignore("return_value_discarded")
	_lean(f, &"hunt_ram", BossFight.State.WINDUP, 14)
	assert_eq(KingCarLean.body_px(f), Vector2.ZERO)


func test_off_or_on_foot_the_car_stands_as_before() -> void:
	var f: BossFight = _fight()
	BossPoseFlag.forced = 0
	assert_eq(_lean(f, &"hunt_ram", BossFight.State.WINDUP, 20), Vector2.ZERO, "flag off")
	assert_eq(KingCarLean.family(f), &"")
	BossPoseFlag.forced = 1
	assert_eq(_lean(f, &"duel_slam", BossFight.State.WINDUP, 20), Vector2.ZERO, "not a car blow")
	f.phase = KingBeats.foot(f)
	assert_eq(_lean(f, &"hunt_ram", BossFight.State.WINDUP, 20), Vector2.ZERO, "he is on foot")


func test_the_riders_pose_with_the_blow() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight()
	var rig: CutRig = autofree(CutRig.new())
	add_child(rig)
	rig.setup(GangPlan.build(), RigVariant.rivet())
	var tells: KingRiderTells = autofree(KingRiderTells.new())
	var stand: Vector2 = Vector2.ONE * CutRig.SC * rig.plan.size_k
	var at: Vector2 = Vector2(100, 50)
	var board: int = 2
	var pusher: int = 0
	@warning_ignore("return_value_discarded")
	_lean(f, &"coin_volley", BossFight.State.WINDUP, 20)
	tells.pose(rig, f, board, at, Vector2.RIGHT)
	assert_almost_eq(
		rig.scale.y, stand.y * KingRiderTells.DUCK_K, 0.0001, "they duck under the gun"
	)
	@warning_ignore("return_value_discarded")
	_lean(f, &"car_spin", BossFight.State.WINDUP, 20)
	tells.pose(rig, f, board, at, Vector2.RIGHT)
	assert_gt(rig.position.x, at.x + 5.0, "on the boards he hangs out off the side")
	assert_true(rig.clips.fleeing, "hands up")
	tells.pose(rig, f, pusher, at, Vector2.RIGHT)
	var back: Vector2 = -KingBeats.car_dir(f)
	assert_gt((rig.position - at).dot(back), 5.0, "a pusher steps back off the tail")
	@warning_ignore("return_value_discarded")
	_lean(f, &"board_swat", BossFight.State.WINDUP, 1)
	rig.clips.strike_t = -1.0
	tells.pose(rig, f, board, at, Vector2.RIGHT)
	assert_gte(rig.clips.strike_t, 0.0, "the swat is his: the swing starts with the tell")
	f.state = BossFight.State.IDLE
	tells.pose(rig, f, board, at, Vector2.RIGHT)
	assert_eq(rig.position, at, "between blows he stands where the car carries him")
	assert_eq(rig.scale, stand)
	assert_false(rig.clips.fleeing)


func test_the_swat_has_a_weapon_the_board_riders_whirl_their_chains() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight()
	var rig: CutRig = autofree(CutRig.new())
	add_child(rig)
	rig.setup(GangPlan.build(), RigVariant.rivet())
	var tells: KingRiderTells = autofree(KingRiderTells.new())
	var at: Vector2 = Vector2(100, 50)
	@warning_ignore("return_value_discarded")
	_lean(f, &"board_swat", BossFight.State.WINDUP, 12)
	tells.pose(rig, f, 0, at, Vector2.RIGHT)
	assert_eq(tells.swings(), 0, "a pusher at the tail swings nothing")
	tells.pose(rig, f, 2, at, Vector2.RIGHT)
	assert_eq(tells.swings(), 1, "a rider on the boards whirls his chain")
	@warning_ignore("return_value_discarded")
	_lean(f, &"car_spin", BossFight.State.WINDUP, 20)
	tells.pose(rig, f, 0, at, Vector2.RIGHT)
	tells.pose(rig, f, 2, at, Vector2.RIGHT)
	assert_eq(tells.swings(), 0, "no chain for another blow")
	BossPoseFlag.forced = 0
	@warning_ignore("return_value_discarded")
	_lean(f, &"board_swat", BossFight.State.WINDUP, 12)
	tells.pose(rig, f, 0, at, Vector2.RIGHT)
	tells.pose(rig, f, 2, at, Vector2.RIGHT)
	assert_eq(tells.swings(), 0, "flag off: nothing drawn")


func test_the_swat_whirl_is_most_of_a_metre_as_it_sets_and_grows_to_the_lock() -> void:
	var f: BossFight = _fight()
	@warning_ignore("return_value_discarded")
	_lean(f, &"board_swat", BossFight.State.WINDUP, 9)
	var early: float = KingRiderTells.whirl_m(f)
	assert_gt(early, 1.0, "at tick 9 the loop is two metres across over the rider's head")
	f.t = f.attack.windup
	assert_almost_eq(KingRiderTells.whirl_m(f), KingRiderTells.WHIRL_M.y, 0.01, "full at the lock")
	assert_gt(KingRiderTells.whirl_m(f), early)


func test_with_the_boards_stripped_king_swings_the_swat_himself() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight()
	var rig: CutRig = autofree(CutRig.new())
	add_child(rig)
	rig.setup(GangPlan.build(), RigVariant.rivet())
	var tells: KingRiderTells = autofree(KingRiderTells.new())
	var king_at: Vector2 = Vector2(300, 200)
	@warning_ignore("return_value_discarded")
	_lean(f, &"board_swat", BossFight.State.WINDUP, 12)
	tells.pose(rig, f, 0, Vector2(100, 50), Vector2.RIGHT)  # a pusher: no chain
	tells.king_swings(f, king_at)
	assert_eq(tells.swings(), 1, "no rider on the boards: King's own chain")
	assert_true(tells.by_king())
	tells.pose(rig, f, 0, Vector2(100, 50), Vector2.RIGHT)
	tells.pose(rig, f, 2, Vector2(100, 50), Vector2.RIGHT)  # a rider on the boards swings
	tells.king_swings(f, king_at)
	assert_eq(tells.swings(), 1, "a rider left: his chain, not King's")
	assert_false(tells.by_king())
	@warning_ignore("return_value_discarded")
	_lean(f, &"car_spin", BossFight.State.WINDUP, 12)
	tells.pose(rig, f, 0, Vector2(100, 50), Vector2.RIGHT)
	tells.king_swings(f, king_at)
	assert_eq(tells.swings(), 0, "another blow: no chain")
	BossPoseFlag.forced = 0
	@warning_ignore("return_value_discarded")
	_lean(f, &"board_swat", BossFight.State.WINDUP, 12)
	tells.pose(rig, f, 0, Vector2(100, 50), Vector2.RIGHT)
	tells.king_swings(f, king_at)
	assert_eq(tells.swings(), 0, "flag off: nothing")
