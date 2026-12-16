extends "res://tests/support/acting_fixture.gd"


func test_flat_machine_spawns_plant_at_the_new_world_point_before_any_step() -> void:
	var previous: ViewMode = ViewMode.shared()
	ViewMode.select("top")
	var host: ArenaRobotRigs = autofree(ArenaRobotRigs.new())
	host.arena = _arena
	host.add_child(host.deaths)
	for kind: StringName in [&"robot_thug", &"robot_gunner", &"shield_robot", &"sentry_turret"]:
		var h: Fighter = _member(kind)
		h.pos = Vector2(63.0, -89.0)
		h.facing = Vector2(-1, 1).normalized()
		host._pose_fighter(h, 0)
		var rig: CutRig = host.rig_for(h.id)
		for foot: RigLimbs in rig.sides:
			assert_lt(foot.foot_w.distance_to(rig.global_position), 42.0)
			assert_lt(foot.foot.global_position.distance_to(rig.global_position), 42.0)
			assert_false(foot.stepping)
			assert_eq(foot.foot_w, foot.foot_from)
		assert_eq(rig.t_alive, 0.0)
	ViewMode._shared = previous


func test_flat_spawn_fix_does_not_move_a_boss_add_or_an_ordinary_control() -> void:
	var previous: ViewMode = ViewMode.shared()
	ViewMode.select("top")
	var h: Fighter = _member(&"robot_gunner")
	var rig: CutRig = RobotRigSpares.build(self, h.archetype)
	autoqfree(rig)
	var start: Vector2 = rig.sides[0].foot_w
	rig.position = Vector2(1024, 786)
	for flag: String in ["--acting-n42=off", "--acting-n42=timing"]:
		LaunchArgs.parse([flag])
		StreetPerformance.start_flat_robot(rig, h, _arena)
		assert_eq(rig.sides[0].foot_w, start)
	LaunchArgs.parse(["--acting-n42=on"])
	_arena.note_roster(&"gauntlet", [GauntletComposer.BOSS])
	StreetPerformance.start_flat_robot(rig, h, _arena)
	assert_eq(rig.sides[0].foot_w, start)
	ViewMode._shared = previous
