extends GutTest

var _arena: GauntletCombat
var _cast: StreetPerformance


func before_each() -> void:
	var events: EventBus = autofree(EventBus.new())
	_arena = GauntletCombat.new(
		CombatTuning.shipped(), events, RngRegistry.new(7).stream(&"combat")
	)
	_arena.run = GauntletRun.new()
	_arena.run.begin_wave({})
	_arena.note_roster(&"gauntlet", [&"patrol_cop"])
	_arena.wave_live = true
	_cast = autofree(StreetPerformance.new())
	_cast.arena = _arena


func test_boss_wave_and_overlapping_boss_exclude_the_whole_street() -> void:
	assert_true(_cast.regular())
	_arena.note_roster(&"gauntlet", [&"patrol_cop", GauntletComposer.BOSS])
	assert_false(_cast.regular())
	_arena.note_roster(&"gauntlet", [&"contractor"])
	assert_false(_cast.regular())
	_arena.wave_live = false
	assert_false(_cast.regular())


func test_departing_actor_and_outside_cast_never_take_a_new_pose() -> void:
	var h: Fighter = Fighter.make(Fighter.Kind.GUARD, 2, Vector2.ZERO, 7.0)
	h.archetype = &"contractor"
	assert_false(_cast.takes(h))
	h.brain_owned = true
	assert_false(_cast.takes(h))
	h.brain_owned = false
	h.hp = 0.0
	assert_false(_cast.takes(h))


func test_release_art_is_reserved_for_the_action() -> void:
	assert_eq(StreetBeats.release_row(12, -1, 0), 0)
	assert_eq(StreetBeats.release_row(1, -1, 1), 0)
	assert_eq(StreetBeats.release_row(0, 0, 2), 1)
	assert_eq(StreetBeats.release_row(0, 1, 3), 2)
	assert_eq(StreetBeats.release_row(0, 5, 3), 3)


func test_pose_is_pivoted_at_the_loaded_sole_under_mirroring() -> void:
	var base: Transform2D = Transform2D(0.13, Vector2(0.3, 0.23), 0.18, Vector2(24, 120))
	var beat: StreetPerformancePose = StreetPerformancePose.new()
	for kind: StringName in StreetPerformance.LEADS:
		beat.kind = kind
		for side: int in [-1, 1]:
			beat.facing = Vector2(side, 0)
			var sole: Vector2 = Vector2(side * 32, -11)
			var result: Transform2D = StreetPerformancePose.pivot(
				base, StreetBuild.stance(beat), sole
			)
			assert_almost_eq(result * sole, base * sole, Vector2.ONE * 0.001)
			assert_gt(result.determinant(), 0.0)


func test_reduced_motion_keeps_a_still_outline() -> void:
	var beat: StreetPerformancePose = StreetPerformancePose.new()
	beat.kind = &"contractor"
	beat.hurt_age = 2
	beat.tell = 1
	beat.calm = true
	assert_eq(StreetBeats.lean(beat), Transform2D.IDENTITY)
	beat.calm = false
	assert_ne(StreetBeats.lean(beat), Transform2D.IDENTITY)


func test_sustained_pressure_is_counted_by_tick_without_a_new_simulation_clock() -> void:
	var beat: StreetPerformancePose = StreetPerformancePose.new()
	var h: Fighter = Fighter.make(Fighter.Kind.GUARD, 2, Vector2.ZERO, 7.0)
	h.archetype = &"robot_gunner"
	for i: int in 10:
		_arena.tick = i
		beat.read(h, _arena, false)
		beat.read(h, _arena, false)
	assert_eq(beat.still, 10)
	_arena.tick += 1
	h.pos.x += 0.2
	beat.read(h, _arena, false)
	assert_eq(beat.still, 0)
	assert_true(beat.moving)
