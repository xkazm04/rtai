extends GutTest
## n35 types2 Y2: a plasma hit goes through the shield robot's plate, so the robot plays no block
## for it; a pierce round still blocks, and with --damage-types=off plasma blocks as before.

const ID: StringName = &"shield_robot"

var arena: CombatArena
var robot: Fighter
var mind: SquadMind


func before_each() -> void:
	DamageResist.mode = &"on"
	var rng: RandomNumberGenerator = RngRegistry.new(22).stream(&"combat")
	arena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-20, -20, 40, 40), [], null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	robot = arena.squad_ai.spawn_member(arena, Vector2.ZERO, ID)
	arena.rivet.pos = Vector2(8, 0)
	arena.step(1)  # the squad makes its minds on the first step
	robot.pos = Vector2.ZERO
	robot.facing = Vector2.RIGHT
	arena.tick = 50
	mind = arena.squad_ai.minds[robot.id]


func after_each() -> void:
	DamageResist.mode = &""


## A front shot (from Rivet's side) by `weapon`; returns the hp it took.
func _front_shot(weapon: StringName) -> float:
	var before: float = robot.hp
	arena.hit_dir = Vector2.LEFT
	arena.hit_at = robot.pos
	arena.damage(robot, 1.0, arena.rivet.id, weapon, &"shot")
	return before - robot.hp


func test_plasma_goes_through_without_a_block() -> void:
	var start: int = mind.shield.block_tick
	assert_almost_eq(_front_shot(&"plasma_rifle"), 2.5, 1e-5)  # plate skipped, plasma 2.5
	assert_eq(mind.shield.block_tick, start)
	assert_false(FoeArmor._goes_through(robot, &"pistol"))
	assert_true(FoeArmor._goes_through(robot, &"plasma_rifle"))
	assert_true(FoeArmor._goes_through(robot, &"plasma_sword"))


func test_a_pierce_round_still_blocks() -> void:
	assert_almost_eq(_front_shot(&"pistol"), 0.42, 1e-5)  # n36: the light floor (0.2 x 0.6 under)
	assert_eq(mind.shield.block_tick, 50)
	assert_almost_eq(mind.shield.block_dir, Vector2.LEFT, Vector2.ONE * 1e-6)


func test_types_off_plasma_blocks_as_before() -> void:
	DamageResist.mode = &"off"
	assert_almost_eq(_front_shot(&"plasma_rifle"), 0.2, 1e-5)
	assert_eq(mind.shield.block_tick, 50)
	assert_false(FoeArmor._goes_through(robot, &"plasma_rifle"))
