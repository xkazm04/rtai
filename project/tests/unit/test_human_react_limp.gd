extends GutTest
## n34 chores C4: HumanReact's limp pose, post() and clear() (the mutants the first pass left
## alive): a hurt body hunches, on the bad leg's step it drops and tips, the head follows, and the
## pose lands on the rig's body, head and turn.

var _rig: CutRig


func before_each() -> void:
	_rig = CutRig.new()
	_rig.actor_id = 3
	_rig.body = Node2D.new()
	_rig.head = Node2D.new()
	_rig.add_child(_rig.body)
	_rig.add_child(_rig.head)


func after_each() -> void:
	_rig.free()


func _limping(limp: float, speed: float, phase: float) -> HumanReact:
	var r: HumanReact = HumanReact.on(_rig)
	r.limp = limp
	_rig.vel_in = Vector2(speed, 0.0)
	_rig.phase = phase
	r.pre(_rig, SimClock.TICK_DT)
	return r


func test_a_whole_body_is_untouched() -> void:
	var r: HumanReact = _limping(0.0, 3.0, 0.25)
	assert_eq(r.scl, Vector2.ONE)
	assert_eq(r.rot, 0.0)
	assert_eq(r.off, Vector2.ZERO)
	assert_eq(r.head_off, Vector2.ZERO)
	assert_eq(r.head_rot, 0.0)


func test_a_standing_hurt_body_only_hunches() -> void:
	var r: HumanReact = _limping(0.5, 0.0, 0.25)
	assert_almost_eq(r.scl.x, 1.0 - 0.06 * 0.5, 0.0001)
	assert_almost_eq(r.rot, 0.1 * 0.5, 0.0001)
	assert_almost_eq(r.off.x, -24.0 * 0.5, 0.0001)
	assert_almost_eq(r.off.y, 0.0, 0.0001, "no step while standing")
	assert_almost_eq(r.head_off.x, 30.0 * 0.5, 0.0001)
	assert_almost_eq(r.head_off.y, 0.0, 0.0001)
	assert_almost_eq(r.head_rot, 0.0, 0.0001)


func test_a_moving_hurt_body_drops_and_tips_on_the_bad_legs_step() -> void:
	var r: HumanReact = _limping(1.0, 2.0, 0.25)
	assert_almost_eq(r.scl.x, 1.0 - 0.06 - 0.14, 0.0001)
	assert_almost_eq(r.scl.y, r.scl.x, 0.0001)
	assert_almost_eq(r.rot, 0.1 + 0.34, 0.0001)
	assert_almost_eq(r.off.x, -24.0, 0.0001)
	assert_almost_eq(r.off.y, 60.0, 0.0001)
	assert_almost_eq(r.head_off.x, 30.0, 0.0001)
	assert_almost_eq(r.head_off.y, 48.0, 0.0001)
	assert_almost_eq(r.head_rot, 0.4, 0.0001)


func test_the_step_waits_for_more_than_one_unit_of_speed_squared() -> void:
	var r: HumanReact = _limping(1.0, 1.0, 0.25)
	assert_almost_eq(r.off.y, 0.0, 0.0001, "speed 1 is still standing")
	var faster: HumanReact = _limping(1.0, 1.01, 0.25)
	assert_gt(faster.off.y, 0.0)


func test_limp_only_drops_on_the_positive_half_of_the_stride() -> void:
	var r: HumanReact = _limping(1.0, 2.0, 0.75)
	assert_almost_eq(r.off.y, 0.0, 0.0001, "sin is negative: no drop")
	assert_almost_eq(r.rot, 0.1, 0.0001)


func test_post_puts_the_pose_on_the_body_the_head_and_the_turn() -> void:
	var r: HumanReact = _limping(1.0, 2.0, 0.25)
	_rig.head.position = Vector2(5.0, 7.0)
	r.turn = 0.3
	r.tint = 0.5
	_rig.rotation = 0.2
	r.post(_rig)
	assert_almost_eq(_rig.head.position.x, 5.0 + 30.0, 0.0001, "the head is shoved by head_off")
	assert_almost_eq(_rig.head.position.y, 7.0 + 48.0, 0.0001)
	assert_almost_eq(_rig.rotation, 0.2 + 0.3, 0.0001, "the whole rig turns by turn")
	assert_almost_eq(_rig.body.position.x, -24.0, 0.0001)
	assert_almost_eq(_rig.body.rotation, 0.44, 0.0001)
	assert_eq(_rig.modulate, Color.WHITE.lerp(HumanReact.CHAR, 0.5))


func test_a_whole_body_post_does_nothing() -> void:
	var r: HumanReact = HumanReact.on(_rig)
	_rig.rotation = 0.2
	_rig.head.position = Vector2(5.0, 7.0)
	r.turn = 0.3
	r.post(_rig)
	assert_almost_eq(_rig.rotation, 0.2, 0.0001)
	assert_eq(_rig.head.position, Vector2(5.0, 7.0))


func test_a_new_reaction_starts_whole_and_clear_forgets_it() -> void:
	var r: HumanReact = HumanReact.new()
	assert_almost_eq(r.length, 0.3, 0.0001)
	assert_eq(r.tint, 0.0)
	r.kind = &"flinch"
	r.blow = &"heavy"
	r.t = 0.2
	r.dying = true
	r.rot = 1.5
	r.turn = 0.4
	r.tint = 0.7
	r.last_carry = Vector2(1.0, 2.0)
	r.clear()
	assert_eq(r.kind, &"")
	assert_eq(r.blow, &"")
	assert_false(r.dying)
	assert_eq(r.t, 0.0)
	assert_eq(r.last_carry, Vector2.ZERO)
	assert_eq(r.rot, 0.0)
	assert_eq(r.turn, 0.0)
	assert_eq(r.tint, 0.0)
	assert_eq(r.scl, Vector2.ONE)
