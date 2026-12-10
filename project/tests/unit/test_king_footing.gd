extends GutTest
## n37 grounding: KingFooting lays the pose on his rig, and KingGroundFx keeps what his feet leave.


func test_the_pose_is_laid_about_his_feet() -> void:
	var host: Node2D = autofree(Node2D.new())
	add_child(host)
	var rig: CutRig = CutRig.new()
	host.add_child(rig)
	rig.torso = Node2D.new()
	rig.add_child(rig.torso)
	rig.plan = BodyPlan.new()
	rig.global_position = Vector2(100.0, 200.0)
	rig.torso.global_position = Vector2(100.0, 150.0)
	var foot: KingFooting = KingFooting.new()
	var m: KingMotion = foot.motion
	m.squash = 0.8
	m.legs_row = 0
	foot.apply(rig)
	assert_eq(rig.torso.global_position.y, 150.0, "straight down nothing leans or squashes")
	var was: ViewMode = ViewMode._shared
	ViewMode._shared = ViewMode.of("tilt")
	foot.apply(rig)
	assert_almost_eq(
		rig.torso.global_position.y, 160.0, 0.001, "50 px over his feet, squashed to 40"
	)
	assert_almost_eq(rig.torso.global_position.x, 100.0, 0.001)
	var forced: int = rig.get_meta(KingLegsCard.META_FORCE)
	assert_eq(forced, 0)
	m.squash = 1.0
	m.lean = PI * 0.5
	rig.torso.global_position = Vector2(100.0, 150.0)
	rig.torso.rotation = 0.0
	foot.apply(rig)
	assert_almost_eq(rig.torso.global_position.x, 150.0, 0.001, "he turns about his feet")
	assert_almost_eq(rig.torso.global_position.y, 200.0, 0.001)
	ViewMode._shared = was


func test_the_ground_fx_keeps_the_marks() -> void:
	var fx: KingGroundFx = autofree(KingGroundFx.new())
	var marks: Array[Array] = [
		[&"step", Vector2(1, 1), Vector2.RIGHT],
		[&"skid", Vector2(2, 1), Vector2.LEFT],
		[&"land", Vector2(3, 1), Vector2.ZERO],
	]
	fx.take(marks, 10)
	assert_true(marks.is_empty(), "taken")
	assert_eq(fx.puffs(), 3 + 2 + 12)
	assert_eq(fx.scuffs(), 2, "a skid scuffs under both feet; a footfall and a landing do not")
	var hit: Array[Array] = [
		[&"coins", Vector2(1, 1), Vector2.LEFT], [&"purse", Vector2(1, 1), Vector2.UP]
	]
	fx.take(hit, 12)
	assert_eq(fx.coins(), 3 + 14, "a hit knocks three coins off him, a stance break spills a purse")
	assert_eq(fx.puffs(), 3 + 2 + 12, "coins are not dust")
