extends GutTest

var rng: RandomNumberGenerator
var arena: CombatArena
var squad: ArenaSquad
var trooper: Fighter
var arch: EnemyRoster.Archetype


func before_each() -> void:
	LaunchArgs.parse(["--foe-sig=rocket_trooper"])
	rng = RngRegistry.new(33).stream(&"combat")
	arena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad
	trooper = squad.spawn_member(arena, Vector2(14, 0), &"rocket_trooper")
	trooper.pos = Vector2(14, 0)
	arch = squad.mind_for(trooper).agent.arch


func after_each() -> void:
	LaunchArgs.parse()


func _step(vel: Vector2) -> Shot:
	arena.tick += 1
	arena.rivet.pos += vel * SimClock.TICK_DT
	squad.pit.rivet_vel = vel
	@warning_ignore("return_value_discarded")
	squad.assign(arena)
	return squad.step(trooper, arena, rng)


func _start_after(vel: Vector2, ticks: int) -> void:
	trooper.cooldown = ticks
	for i: int in ticks:
		assert_null(_step(vel))
	assert_true(GuardTell.telling(trooper))


func test_still_target_starts_with_a_short_visible_tell_and_releases_on_time() -> void:
	assert_eq(arch.sig.still_mps, 0.5)
	assert_eq(arch.sig.still_ticks, 24)
	assert_eq(arch.sig.still_tell_ticks, 21)
	_start_after(Vector2(0, 0.49), arch.sig.still_ticks)
	assert_eq(trooper.tell_left, arch.sig.still_tell_ticks)
	assert_false(arena.guard_tell.locked(trooper))
	for i: int in arch.sig.still_tell_ticks - 1:
		assert_null(_step(Vector2.ZERO))
		assert_eq(trooper.tell_left, arch.sig.still_tell_ticks - 1 - i)
	assert_not_null(_step(Vector2.ZERO))


func test_speed_at_threshold_resets_streak_and_clamps_on_the_24th_tracking_tick() -> void:
	trooper.cooldown = arch.sig.still_ticks + 1
	for i: int in arch.sig.still_ticks - 1:
		assert_null(_step(Vector2.ZERO))
	assert_null(_step(Vector2.LEFT * arch.sig.still_mps))
	assert_null(_step(Vector2.ZERO))
	assert_eq(trooper.tell_left, arch.telegraph_ticks)
	for i: int in arch.sig.still_ticks - 2:
		assert_null(_step(Vector2.ZERO))
		assert_eq(trooper.tell_left, arch.telegraph_ticks - 1 - i)
	assert_null(_step(Vector2.ZERO))
	assert_eq(trooper.tell_left, arch.sig.still_tell_ticks - 1)


func test_moving_target_gets_full_tell_and_rocket() -> void:
	var vel: Vector2 = Vector2.UP * 2.0
	_start_after(vel, arch.sig.still_ticks + 1)
	assert_eq(trooper.tell_left, arch.telegraph_ticks)
	for i: int in arch.telegraph_ticks - 1:
		assert_null(_step(vel))
	assert_not_null(_step(vel))


func test_off_keeps_full_tell_on_still_target() -> void:
	LaunchArgs.parse(["--foe-sig=none"])
	_start_after(Vector2.ZERO, arch.sig.still_ticks + 1)
	assert_eq(trooper.tell_left, arch.telegraph_ticks)
	for i: int in arch.telegraph_ticks - 1:
		assert_null(_step(Vector2.ZERO))
	assert_not_null(_step(Vector2.ZERO))


func test_absent_signature_keeps_full_tell() -> void:
	arch.sig = null
	_start_after(Vector2.ZERO, 30)
	assert_eq(trooper.tell_left, arch.telegraph_ticks)


func test_missing_observation_breaks_the_streak() -> void:
	trooper.cooldown = arch.sig.still_ticks
	for i: int in arch.sig.still_ticks - 1:
		assert_null(_step(Vector2.ZERO))
	arena.tick += 1
	assert_null(_step(Vector2.ZERO))
	assert_eq(trooper.tell_left, arch.telegraph_ticks)
