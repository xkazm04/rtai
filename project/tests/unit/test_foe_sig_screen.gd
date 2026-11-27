extends GutTest

var arena: CombatArena
var pit: EnemyPit
var robot: Fighter
var shield: EnemyAgent


func before_each() -> void:
	LaunchArgs.parse(["--foe-sig=shield_robot"])
	var rng: RandomNumberGenerator = RngRegistry.new(33).stream(&"combat")
	arena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	pit = arena.squad_ai.pit
	robot = arena.squad_ai.spawn_member(arena, Vector2.ZERO, &"shield_robot")
	robot.pos = Vector2.ZERO
	robot.facing = Vector2.RIGHT
	shield = arena.squad_ai.mind_for(robot).agent
	pit.rivet_pos = Vector2(9, 12)
	arena.rivet.pos = pit.rivet_pos


func after_each() -> void:
	LaunchArgs.parse()


func test_nearest_living_ranged_squadmate_sets_the_point() -> void:
	var dead: EnemyAgent = pit.spawn(&"contractor", Vector2.ZERO)
	dead.enter(EnemyAgent.State.DEAD)
	var other: EnemyAgent = pit.spawn(&"patrol_cop", Vector2.ONE)
	other.squad = shield.squad + 1
	var gun: EnemyAgent = pit.spawn(&"robot_gunner", Vector2(3, 4))
	@warning_ignore("return_value_discarded")
	pit.spawn(&"rocket_trooper", Vector2(4, 4))
	assert_eq(shield.arch.sig.ally_m, 12.0)
	assert_eq(shield.arch.sig.screen_m, 1.5)
	assert_almost_eq(
		FoeSigScreen.target(shield, pit), gun.pos + Vector2(0.9, 1.2), Vector2.ONE * 0.0001
	)
	pit.rivet_pos = gun.pos + Vector2(0.25, 0)
	assert_eq(FoeSigScreen.target(shield, pit), pit.rivet_pos)


func test_search_includes_the_radius_and_rejects_a_distant_gun() -> void:
	assert_eq(FoeSigScreen.target(shield, pit), Vector2.INF)
	var ally: EnemyAgent = pit.spawn(&"swat", Vector2(12, 0))
	assert_true(FoeSigScreen.target(shield, pit).is_finite())
	ally.pos.x += 0.001
	assert_eq(FoeSigScreen.target(shield, pit), Vector2.INF)


func test_melee_only_ally_has_no_screen() -> void:
	@warning_ignore("return_value_discarded")
	pit.spawn(&"robot_thug", Vector2.ONE)
	assert_eq(FoeSigScreen.target(shield, pit), Vector2.INF)


func test_attack_margin_hands_back_to_the_shove() -> void:
	@warning_ignore("return_value_discarded")
	pit.spawn(&"robot_gunner", Vector2(0, 4))
	shield.arch.attack_m = 2.0
	pit.rivet_pos = Vector2(2.5, 0)
	assert_eq(FoeSigScreen.target(shield, pit), Vector2.INF)
	pit.rivet_pos.x += 0.001
	assert_true(FoeSigScreen.target(shield, pit).is_finite())


func _walk_one_tick() -> void:
	arena.rivet.pos = Vector2(10, 0)
	var gun: Fighter = arena.squad_ai.spawn_member(arena, Vector2(0, 4), &"robot_gunner")
	gun.pos = Vector2(0, 4)
	arena.step(1)


func test_screen_walks_sideways_while_the_slab_faces_rivet() -> void:
	_walk_one_tick()
	assert_gt(robot.pos.y, 0.0)
	assert_almost_eq(robot.facing, robot.pos.direction_to(arena.rivet.pos), Vector2.ONE * 0.0001)


func test_disabled_signature_keeps_the_head_on_walk_with_a_gunner_present() -> void:
	LaunchArgs.parse(["--foe-sig=none"])
	_walk_one_tick()
	var step_m: float = shield.arch.accel_mps2 * SimClock.TICK_DT * SimClock.TICK_DT
	assert_almost_eq(robot.pos, Vector2.RIGHT * step_m, Vector2.ONE * 0.000001)
	assert_eq(robot.facing, Vector2.RIGHT)
