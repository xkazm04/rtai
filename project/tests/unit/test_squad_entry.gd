extends GutTest
## n39 --squad-tactics, round 2: a part of a street wave comes up behind Rivet (SquadEntry).

var map: GuardRouteMap = GuardRouteMap.new(Rect2(-60, -8, 120, 16), [], null, 0.45)


func before_each() -> void:
	LaunchArgs.parse([])


func after_each() -> void:
	LaunchArgs.parse()


func _arena(tactics: bool) -> CombatArena:
	var rng: RandomNumberGenerator = RngRegistry.new(12).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = map
	arena.squad_ai = ArenaSquad.new(map)
	arena.squad_ai.pit.tactics = SquadTactics.new() if tactics else null
	arena.squad_ai.pit.bounds = Rect2(-60, -6, 120, 12)
	arena.rivet.pos = Vector2.ZERO
	return arena


func _wave(arena: CombatArena, kinds: Array[StringName]) -> GauntletLiveWave:
	var wave: GauntletLiveWave = GauntletLiveWave.new(kinds, kinds.size())
	for i: int in kinds.size():
		wave.members.append(arena.squad_ai.spawn_member(arena, Vector2(24, 0), kinds[i]))
	return wave


func _cops(n: int) -> Array[StringName]:
	var out: Array[StringName] = []
	for i: int in n:
		out.append(&"patrol_cop")
	return out


func _flank(wave: GauntletLiveWave, arena: CombatArena) -> int:
	SquadEntry.flank(wave, arena)
	return SquadEntry.count(wave)


func _behind(wave: GauntletLiveWave) -> int:
	var n: int = 0
	for foe: Fighter in wave.members:
		n += int(foe.pos.x < 0.0)
	return n


func test_flag_off_moves_nobody() -> void:
	var arena: CombatArena = _arena(false)
	var wave: GauntletLiveWave = _wave(arena, _cops(8))
	assert_eq(_flank(wave, arena), 0)
	assert_eq(_behind(wave), 0)


func test_a_third_of_the_gunmen_come_up_behind_him_along_the_kerbs() -> void:
	var arena: CombatArena = _arena(true)
	var wave: GauntletLiveWave = _wave(arena, _cops(8))
	assert_eq(_flank(wave, arena), 2)
	assert_eq(_behind(wave), 2)
	var sides: Dictionary[float, bool] = {}
	for foe: Fighter in wave.members:
		if foe.pos.x < 0.0:
			assert_lte(foe.pos.x, -SquadEntry.BACK_M, "out of view behind him")
			assert_gt(foe.facing.x, 0.0, "facing him")
			sides[signf(foe.pos.y)] = true
	assert_eq(sides.size(), 2, "one a kerb")
	assert_eq(_flank(wave, arena), 2, "a second call moves nobody again")


func test_a_big_wave_sends_three_at_most() -> void:
	var arena: CombatArena = _arena(true)
	var wave: GauntletLiveWave = _wave(arena, _cops(15))
	assert_eq(_flank(wave, arena), SquadEntry.MAX)


func test_kinds_that_hold_their_ground_and_melee_stay_in_front() -> void:
	var arena: CombatArena = _arena(true)
	var kinds: Array[StringName] = [
		&"riot_cop", &"riot_cop", &"riot_cop", &"robot_thug", &"robot_thug", &"robot_thug", &"swat"
	]
	var wave: GauntletLiveWave = _wave(arena, kinds)
	assert_eq(_flank(wave, arena), 0)
	assert_eq(_behind(wave), 0)


func test_no_street_behind_him_and_small_waves_send_nobody() -> void:
	var arena: CombatArena = _arena(true)
	arena.rivet.pos = Vector2(-50, 0)
	assert_eq(_flank(_wave(arena, _cops(8)), arena), 0, "the block's back wall is near")
	arena.rivet.pos = Vector2.ZERO
	assert_eq(_flank(_wave(arena, _cops(3)), arena), 0, "three cops are not a wave")


func test_an_arena_and_a_mode_with_its_own_spawn_ring_send_nobody() -> void:
	var arena: CombatArena = _arena(true)
	var ring: GauntletLiveWave = _wave(arena, _cops(8))
	ring.spawn_point = func(_i: int) -> Vector2: return Vector2(24, 0)
	assert_eq(_flank(ring, arena), 0, "survival places its own waves")
	arena.squad_ai.pit.bounds = Rect2(-30, -30, 60, 60)
	assert_eq(_flank(_wave(arena, _cops(8)), arena), 0, "a square arena has no street behind him")


func test_members_spawned_later_are_counted_on() -> void:
	var arena: CombatArena = _arena(true)
	var wave: GauntletLiveWave = GauntletLiveWave.new(_cops(6), 6)
	for i: int in 3:
		wave.members.append(arena.squad_ai.spawn_member(arena, Vector2(24, 0), &"patrol_cop"))
	assert_eq(_flank(wave, arena), 1)
	for i: int in 3:
		wave.members.append(arena.squad_ai.spawn_member(arena, Vector2(24, 0), &"patrol_cop"))
	assert_eq(_flank(wave, arena), 2)
	assert_eq(_behind(wave), 2)
