extends GutTest
## n45 war-shell (`--war-stomp-n45`): the cannon's body, its shell and the shadow where it lands.


func after_each() -> void:
	WarStomp.forced = -1


func test_the_shell_never_flies_over_his_head_and_ends_on_the_floor() -> void:
	for i: int in 101:
		assert_between(WarShell.high(float(i) / 100.0), 0.0, 1.6, "he is hit anywhere on its line")
	assert_almost_eq(WarShell.high(0.0), WarShell.FROM_M, 1e-5)
	assert_almost_eq(WarShell.high(1.0), 0.0, 1e-5)


func test_the_shadow_grows_and_darkens_all_the_way() -> void:
	var last: Vector2 = WarShell.shade(0.0)
	assert_gt(last.y, 0.3, "it is there from the shot on")
	for i: int in range(1, 8):
		var now: Vector2 = WarShell.shade(float(i) / 8.0)
		assert_gt(now.x, last.x)
		assert_gt(now.y, last.y)
		last = now


func test_the_body_leans_in_and_is_thrown_back() -> void:
	for side: Vector2 in [Vector2.RIGHT, Vector2.LEFT]:
		assert_gt(WarShell.brace(0.5, side, 0).tilt * side.x, 0.04)
		assert_lt(WarShell.kicked(0, side, 2).tilt * side.x, -0.15)
	assert_eq(WarShell.kicked(WarShell.FLASH_TICKS - 1, Vector2.RIGHT, 3).row, 2)
	assert_eq(WarShell.kicked(WarShell.FLASH_TICKS, Vector2.RIGHT, 3).row, 3)
	assert_almost_eq(WarShell.kicked(60, Vector2.RIGHT, 3).tilt, 0.0, 1e-5)


func test_the_dust_covers_what_the_shell_hits_at_once() -> void:
	var reach: float = EnemyRounds.splash_m(WarShell.ID)
	var far: float = 0.0
	var first: float = 0.0
	for i: int in WarStompDust.many(WarStompDust.PUFFS, reach):
		var late: Vector3 = WarStompDust.roll_at(Vector2.ZERO, i, reach, WarStompDust.RUN)
		var now: Vector3 = WarStompDust.roll_at(Vector2.ZERO, i, reach, 0.0)
		far = maxf(far, Vector2(late.x, late.y).length() + late.z)
		first = maxf(first, Vector2(now.x, now.y).length() + now.z)
	assert_between(far, reach * 0.9, reach + 0.01)
	assert_gt(first, reach * 0.75, "the picture the hit freezes")


func test_the_shell_is_the_same_shell_with_the_switch_on() -> void:
	var ends: Array[Array] = []
	for arm: int in [0, 1]:
		WarStomp.forced = arm
		ends.append(_shot())
	assert_eq(ends[0], ends[1], "ticks, hp and where it burst")
	var left: float = ends[0][1]
	var full: float = ends[0][2]
	assert_lt(left, full, "it hit him")


## One shot from the tell's first tick: [ticks to the landing, Rivet's hp, before, blasts].
func _shot() -> Array:
	var arena: CombatArena = CombatArena.new(
		CombatTuning.shipped(), Events, RngRegistry.new(5).stream(&"war")
	)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	var h: Fighter = arena.squad_ai.spawn_member(arena, Vector2(10, 0), &"war_machine")
	var mind: SquadMind = arena.squad_ai.mind_for(h)
	h.facing = Vector2.LEFT
	mind.agent.facing = Vector2.LEFT
	var ground: Node2D = Node2D.new()
	add_child_autofree(ground)
	WarStompDust.attach(ground, arena)
	var hp: float = arena.rivet.hp
	mind.walker._start(mind.agent, h, arena, false)
	var ticks: int = 0
	while ticks < 300 and PlayerShock.areas_of(arena).blasts.is_empty():
		arena.tick += 1
		ticks += 1
		if mind.agent.state == EnemyAgent.State.WINDUP:
			var s: Shot = mind.walker.step(mind, h, arena, arena.guard_map)
			if s != null:
				assert_true(WarShell.is_shell(s))
				arena.shots.append(s)
		ArenaProjectiles.step_shots(arena)
	assert_true(PlayerShock.areas_of(arena).stomps.is_empty(), "its blast stays the game's own")
	return [ticks, arena.rivet.hp, hp, PlayerShock.areas_of(arena).blasts.duplicate()]
