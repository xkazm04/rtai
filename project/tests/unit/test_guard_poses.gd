extends GutTest
## GangPoses (n45 --guard-poses-n45): a King's guard's tell is his longest outline, spent he is
## small, beaten he lies; and with the switch off none of it is there.

const AROUND: int = 8

var _king: KingRigs = null


func before_each() -> void:
	ViewMode.select("tilt")


func after_each() -> void:
	ViewMode.select("top")
	LaunchArgs.parse(PackedStringArray())


func _guard(state: BossFight.State, t: int, facing: Vector2) -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"king_gang")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), Vector2.ZERO)
	f.body.id = BossAdds.FIRST_ID
	f.body.facing = facing
	f.attack = spec.attacks[&"swipe"]
	f.state = state
	f.t = t
	return f


## The height and width on the screen of his head, fists and feet, `ticks` into a held state.
func _outline(f: BossFight, ticks: int, on: bool = true) -> Vector2:
	_king = add_child_autofree(KingRigs.new())
	_king.add_child(_king._riders)
	_king.poses = GangPoses.new() if on else null
	var guards: Array[BossFight] = [f]
	for tick: int in ticks:
		_king.gang(guards, true, tick, 1)
	var rig: CutRig = _rig()
	var box: Rect2 = Rect2(rig.global_position, Vector2.ZERO)
	for side: RigLimbs in rig.sides:
		box = box.expand(rig.torso.global_transform * side.j_hand)
	return box.expand(rig.head_card.global_position).size


func _rig() -> CutRig:
	for n: Node in _king.get_children():
		if n is CutRig:
			return n
	return null


func _way(i: int) -> Vector2:
	return Vector2.from_angle(TAU * i / AROUND)


func test_the_switch_makes_them() -> void:
	LaunchArgs.parse(PackedStringArray(["--guard-poses-n45=off"]))
	assert_null(GangPoses.enrol())
	LaunchArgs.parse(PackedStringArray(["--guard-poses-n45=on"]))
	assert_not_null(GangPoses.enrol())
	ViewMode.select("top")
	assert_null(GangPoses.enrol(), "straight down the shipped poses stay")


func test_the_tell_is_taller_than_the_spent_body_from_every_side() -> void:
	for i: int in AROUND:
		var tell: Vector2 = _outline(_guard(BossFight.State.WINDUP, 36, _way(i)), 30)
		var spent: Vector2 = _outline(_guard(BossFight.State.RECOVER, 24, _way(i)), 30)
		assert_gt(tell.y, spent.y * 1.3, "side %d" % i)


func test_the_beaten_guard_lies() -> void:
	for i: int in AROUND:
		var f: BossFight = _guard(BossFight.State.DEFEATED, 0, _way(i))
		var stood: float = _outline(_guard(BossFight.State.IDLE, 0, _way(i)), 40).y
		assert_ne(_outline(f, 40), Vector2.ZERO)
		var head: Vector2 = _rig().head_card.global_position - _rig().global_position
		assert_gt(absf(head.x), absf(head.y), "side %d: his head is beside his feet" % i)
		assert_lt(absf(head.y), stood * 0.6, "side %d" % i)


func test_he_falls_the_way_he_was_hit() -> void:
	var f: BossFight = _guard(BossFight.State.DEFEATED, 0, Vector2.LEFT)
	f.body.hurt_dir = Vector2.LEFT
	assert_lt(GangPoses.fall(f.body, 60), 0.0)
	f.body.hurt_dir = Vector2.ZERO
	assert_gt(GangPoses.fall(f.body, 60), 0.0, "hit from in front he falls on his back")


func test_who_waits_is_not_drawn_as_who_strikes() -> void:
	var held: BossFight = _guard(BossFight.State.WINDUP, 0, Vector2.RIGHT)
	held.t = held.attack.windup - ConductorRules.shipped().boss_cue  # BossBeat holds him here
	var side: Vector2 = GangPuppet.fist_side(Vector2.RIGHT)
	var a: PackedFloat32Array = GangPoses.want(held, 10, Vector2.RIGHT, side)
	assert_ne(a, GangPoses.want(held, 11, Vector2.RIGHT, side), "he trembles")
	held.t += 4
	var b: PackedFloat32Array = GangPoses.want(held, 10, Vector2.RIGHT, side)
	assert_gt(b[GangPoses.OFF_X], a[GangPoses.OFF_X] + 0.5, "his free arm shoots out at Rivet")
	assert_lt(b[GangPoses.FIST_Y], a[GangPoses.FIST_Y] - 0.3, "his fist goes far up")
	assert_gt(b[GangPoses.LOW], a[GangPoses.LOW], "and he sinks")


func test_the_blow_goes_at_rivet() -> void:
	for i: int in AROUND:
		var f: BossFight = _guard(BossFight.State.ACTIVE, 5, _way(i))
		var way: Vector2 = GangPuppet.on_screen(_way(i))
		var p: PackedFloat32Array = GangPoses.want(f, 0, way, Vector2.UP)
		var fist: Vector2 = Vector2(p[GangPoses.FIST_X], p[GangPoses.FIST_Y])
		assert_almost_eq(fist.angle_to(way), 0.0, 0.01, "side %d" % i)
