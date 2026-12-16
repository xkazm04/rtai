extends GutTest
## Pose samples use the current feet, even when a whole frame of the catch was skipped.

const CAR: Rect2 = Rect2(-2.3, -0.95, 4.6, 1.9)
const HEIGHT: float = 1.7 * SimConst.PX_PER_M

var officer: Fighter
var pose: SquadCarBrace
var leave: SquadCarBreak.Exit


func before_each() -> void:
	LaunchArgs.parse(["--n41=on"])
	officer = Fighter.new()
	officer.pos = Vector2(-1.3, -1.7)
	officer.facing = Vector2.DOWN
	var card: Sprite2D = Sprite2D.new()
	add_child_autofree(card)
	card.texture = StreetStrips.get_tex(SquadCarPose.P70)
	card.hframes = RigHeadCard.FRAMES
	card.centered = false
	card.region_enabled = true
	pose = SquadCarBrace.new()
	card.add_child(pose)
	leave = SquadCarBreak.Exit.new()
	leave.face = Vector2.DOWN
	leave.side = Vector2.LEFT
	leave.post = CAR


func after_each() -> void:
	LaunchArgs.parse()


func _lean(age: int) -> float:
	pose.settle(officer, CAR, age, leave, HEIGHT)
	return pose._chest.dot(leave.face)


func test_the_catch_starts_at_the_brace_and_recovers_over_the_moving_feet() -> void:
	pose.settle(officer, CAR, 11, null, HEIGHT)
	var start: float = pose._chest.dot(leave.face)
	assert_almost_eq(_lean(0), start, 0.001)
	var through: float = _lean(7)
	assert_gt(through, start)
	officer.pos += Vector2.LEFT * 0.4
	var before: Vector2 = officer.pos
	assert_lt(_lean(SquadCarBreak.CATCH_TICKS), start)
	assert_true(pose.global_position.is_equal_approx(before * SimConst.PX_PER_M))
	assert_eq(officer.pos, before)
	assert_eq(officer.facing, Vector2.DOWN)
	assert_almost_eq(_lean(7), through, 0.001)


func test_the_two_hands_shield_on_a_wreck_instead_of_diving_through_a_live_fire() -> void:
	pose.wrecked = true
	var start: float = _lean(0)
	assert_lt(_lean(7), start)
	assert_eq(pose._stumble, 0.0)
	assert_gt(pose._jerk, 0.9)


func test_the_partner_turns_late_while_both_already_move() -> void:
	leave.paired = true
	var early: float = _lean(3)
	leave.side = Vector2.RIGHT
	assert_lt(_lean(3), early)
	officer.pos = Vector2(1.45, -1.7)
	pose.settle(officer, CAR, 7, leave, HEIGHT)
	assert_true(pose.global_position.is_equal_approx(officer.pos * SimConst.PX_PER_M))
	assert_gt(pose._stumble, 0.0)
	assert_eq((pose.get_parent() as Sprite2D).frame, RigHeadCard.frame_of(PI).x)
