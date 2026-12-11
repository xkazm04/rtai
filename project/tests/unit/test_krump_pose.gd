extends GutTest
## The body language of Krump's blows (KrumpPose, n37): coil back through the tell, throw past
## the feet in the blow, come home in the recovery; the stomp rises and lands flat; a broken
## stance slumps; a hit taken knocks him back.

var _fight: BossFight
var _spec: BossSpec


func before_each() -> void:
	_spec = BossSpec.shipped(&"krump")
	_fight = BossFight.new(_spec, RngRegistry.new(3).stream(_spec.rng), Vector2.ZERO)
	_fight.start(0)
	_fight.body.hurt_tick = -1000


func _at(id: StringName, state: BossFight.State, t: int) -> KrumpPose:
	_fight.attack = _spec.attacks[id]
	_fight.aim = Vector2.RIGHT
	_fight.state = state
	_fight.t = t
	return KrumpPose.of(_fight, 1.0)


func test_standing_is_no_pose() -> void:
	var p: KrumpPose = KrumpPose.of(_fight, 1.0)
	assert_eq(p.shift, Vector2.ZERO)
	assert_eq(p.lean, 0.0)
	assert_eq(p.squash, 0.0)


func test_a_tell_coils_him_back_off_his_aim() -> void:
	var jab: BossAttack = _spec.attacks[&"fist_jab"]
	var half: KrumpPose = _at(&"fist_jab", BossFight.State.WINDUP, jab.windup / 2)
	assert_lt(half.shift.x, 0.0)
	var full: KrumpPose = _at(&"fist_jab", BossFight.State.WINDUP, jab.windup)
	assert_almost_eq(full.shift, Vector2(-KrumpPose.COIL_M, 0.0), Vector2(0.001, 0.001))
	assert_eq(full.lean, -1.0)


func test_the_blow_throws_him_forward_in_three_ticks() -> void:
	var p: KrumpPose = _at(&"fist_jab", BossFight.State.ACTIVE, KrumpPose.THROW_TICKS)
	assert_almost_eq(p.shift, Vector2(KrumpPose.THROW_M, 0.0), Vector2(0.001, 0.001))
	assert_eq(p.lean, 1.0)
	var jab: BossAttack = _spec.attacks[&"fist_jab"]
	var home: KrumpPose = _at(&"fist_jab", BossFight.State.RECOVER, jab.recovery)
	assert_almost_eq(home.shift, Vector2.ZERO, Vector2(0.001, 0.001))


func test_the_stomp_rises_and_lands_flat() -> void:
	var stomp: BossAttack = _spec.attacks[&"stomp"]
	assert_true(KrumpPose.stomps(stomp))
	assert_false(KrumpPose.stomps(_spec.attacks[&"airstrike"]), "a ring far away is not his feet")
	var top: KrumpPose = _at(&"stomp", BossFight.State.WINDUP, stomp.windup)
	assert_almost_eq(top.up, KrumpPose.STOMP_UP_M, 0.001)
	assert_eq(top.shift, Vector2.ZERO)
	var slam: KrumpPose = _at(&"stomp", BossFight.State.ACTIVE, 1)
	assert_eq(slam.up, 0.0)
	assert_eq(slam.squash, KrumpPose.STOMP_SQUASH)


func test_a_charge_is_the_gaits_not_a_throw() -> void:
	var p: KrumpPose = _at(&"shield_charge", BossFight.State.ACTIVE, 5)
	assert_eq(p.shift, Vector2.ZERO)
	var coil: KrumpPose = _at(&"shield_charge", BossFight.State.WINDUP, 54)
	assert_lt(coil.shift.x, 0.0, "but its tell coils")


func test_the_general_poses_smaller() -> void:
	_fight.attack = _spec.attacks[&"sabre_cut"]
	_fight.aim = Vector2.RIGHT
	_fight.state = BossFight.State.ACTIVE
	_fight.t = KrumpPose.THROW_TICKS
	assert_almost_eq(KrumpPose.of(_fight, 0.4).shift.x, KrumpPose.THROW_M * 0.4, 0.001)


func test_a_broken_stance_slumps_him() -> void:
	_fight.state = BossFight.State.DOWN
	var p: KrumpPose = KrumpPose.of(_fight, 1.0)
	assert_eq(p.squash, KrumpPose.SLUMP)
	assert_eq(p.tip, KrumpPose.SLUMP_TIP)


func test_a_hit_taken_knocks_him_back_and_fades() -> void:
	_fight.body.facing = Vector2.RIGHT
	_fight.body.hurt_tick = _fight.now()
	var p: KrumpPose = KrumpPose.of(_fight, 1.0)
	assert_almost_eq(p.shift, Vector2(-KrumpPose.FLINCH_M, 0.0), Vector2(0.001, 0.001))
	_fight.body.hurt_tick = _fight.now() - KrumpPose.FLINCH_TICKS
	assert_eq(KrumpPose.of(_fight, 1.0).shift, Vector2.ZERO)
