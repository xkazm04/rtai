extends GutTest
## n45 bystander-steps: a startled passer-by ducked by the view while the sim runs him keeps his
## walk cycle going.


func after_each() -> void:
	CrowdSteps.force(-1)


func _ducked_runner() -> CutRig:
	var rig: CutRig = autofree(CutRig.new())
	rig.plan = RigPool.plan_of(BodyPlan.Kind.PED)
	var card: Sprite2D = autofree(Sprite2D.new())
	card.set_meta(StreetWalkerCards.ON, "ped_walk.png")
	rig.head_card = card
	rig.speed_now = 4.5 * SimConst.PX_PER_M
	rig.c_tuck = 0.55
	return rig


func test_a_ducked_runner_keeps_stepping() -> void:
	CrowdSteps.force(1)
	assert_true(CrowdSteps.keeps_step(_ducked_runner()))


func test_one_who_stands_or_lies_dead_does_not() -> void:
	CrowdSteps.force(1)
	var still: CutRig = _ducked_runner()
	still.speed_now = 0.0
	assert_false(CrowdSteps.keeps_step(still))
	var dead: CutRig = _ducked_runner()
	dead.dead = true
	assert_false(CrowdSteps.keeps_step(dead))


func test_the_switch_off_leaves_the_gait_alone() -> void:
	assert_false(CrowdSteps.keeps_step(_ducked_runner()))
