extends GutTest
## n35 types2 Y3: the wheel's effectiveness pip against the robot Rivet aims at (read only).

var arena: CombatArena
var squad: ArenaSquad


func before_each() -> void:
	DamageResist.mode = &"on"
	TypeHint.mode = &"on"
	var rng: RandomNumberGenerator = RngRegistry.new(9).stream(&"combat")
	arena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad
	arena.rivet.pos = Vector2.ZERO
	arena.rivet.facing = Vector2.RIGHT


func after_each() -> void:
	DamageResist.mode = &""
	TypeHint.mode = &""


## A robot of `kind` at `at`, facing Rivet (its front toward him).
func _foe(kind: StringName, at: Vector2) -> Fighter:
	var f: Fighter = squad.spawn_member(arena, at, kind)
	f.pos = at
	f.brain_owned = true
	f.facing = (arena.rivet.pos - at).normalized()
	return f


func test_rate_thresholds() -> void:
	assert_eq(TypeHint.rate(1.5, false), TypeHint.EFFECTIVE)
	assert_eq(TypeHint.rate(1.49, false), TypeHint.NORMAL)
	assert_eq(TypeHint.rate(0.51, false), TypeHint.NORMAL)
	assert_eq(TypeHint.rate(0.5, false), TypeHint.POOR)
	assert_eq(TypeHint.rate(0.1, true), TypeHint.EFFECTIVE)


func test_shield_robot_front_reads() -> void:
	var shield: Fighter = _foe(&"shield_robot", Vector2(5, 0))
	assert_almost_eq(TypeHint.front_k(shield, DamageTypes.PIERCE, squad), 0.2 * 0.6, 1e-5)
	assert_almost_eq(TypeHint.front_k(shield, DamageTypes.PLASMA, squad), 2.5, 1e-5)
	assert_eq(TypeHint.read(shield, &"plasma_sword", squad), TypeHint.EFFECTIVE)
	assert_eq(TypeHint.read(shield, &"ray_gun", squad), TypeHint.EFFECTIVE)
	assert_eq(TypeHint.read(shield, &"pistol", squad), TypeHint.POOR)
	assert_eq(TypeHint.read(shield, RivetWheel.HANDS, squad), TypeHint.POOR)  # claw slash
	assert_eq(TypeHint.read(shield, &"chainsaw", squad), TypeHint.POOR)  # rend 2.5 x plate 0.2


func test_thug_and_war_machine_reads() -> void:
	var thug: Fighter = _foe(&"robot_thug", Vector2(4, 0))
	assert_eq(TypeHint.read(thug, &"chainsaw", squad), TypeHint.EFFECTIVE)
	assert_eq(TypeHint.read(thug, &"pistol", squad), TypeHint.NORMAL)
	var war: Fighter = _foe(&"war_machine", Vector2(4, 1))
	assert_eq(TypeHint.read(war, &"chainsaw", squad), TypeHint.EFFECTIVE)  # rend skips the plate
	assert_eq(TypeHint.type_of(RivetWheel.HANDS), DamageTypes.SLASH)
	assert_eq(TypeHint.type_of(&"plasma_sword"), DamageTypes.PLASMA)


func test_target_is_the_nearest_robot_in_the_aim_cone() -> void:
	var far: Fighter = _foe(&"robot_thug", Vector2(9, 0))
	var near: Fighter = _foe(&"robot_gunner", Vector2(6, 2))
	var behind: Fighter = _foe(&"shield_robot", Vector2(-4, 0))
	@warning_ignore("return_value_discarded")
	_foe(&"patrol_cop", Vector2(3, 0))  # a human: no resist row, never the target
	assert_eq(TypeHint.target(arena), near)
	near.hp = 0.0
	assert_eq(TypeHint.target(arena), far)
	behind.pos = Vector2(-2, 0)  # inside CLOSE_M: any aim
	assert_eq(TypeHint.target(arena), behind)
	arena.rivet.facing = Vector2.UP
	behind.pos = Vector2(-4, 0)
	assert_null(TypeHint.target(arena))
	far.pos = Vector2(0, -15)
	assert_null(TypeHint.target(arena))  # past RANGE_M


func test_off_and_types_off_read_nothing() -> void:
	@warning_ignore("return_value_discarded")
	_foe(&"robot_thug", Vector2(4, 0))
	assert_not_null(TypeHint.target(arena))
	TypeHint.mode = &"off"
	assert_null(TypeHint.target(arena))
	TypeHint.mode = &"on"
	DamageResist.mode = &"off"
	assert_null(TypeHint.target(arena))


func test_pip_shapes() -> void:
	var up: Array[PackedVector2Array] = TypeHintPip.chevrons(Vector2.ZERO, TypeHint.EFFECTIVE, 10)
	assert_eq(up.size(), 2)
	assert_almost_eq(up[0][1], Vector2(0.0, -2.2 - 3.0 * 0.4), Vector2.ONE * 1e-5)
	var down: Array[PackedVector2Array] = TypeHintPip.chevrons(Vector2(5, 5), TypeHint.POOR, 10)
	assert_eq(down.size(), 1)
	assert_almost_eq(down[0][1], Vector2(5.0, 5.0 + 3.0 * 1.2), Vector2.ONE * 1e-5)
	assert_eq(TypeHintPip.chevrons(Vector2.ZERO, TypeHint.NORMAL, 10).size(), 0)


func test_target_reads_from_rivet_where_he_stands() -> void:
	arena.rivet.pos = Vector2(20, 10)
	var ahead: Fighter = _foe(&"robot_thug", Vector2(26, 10))
	var behind: Fighter = _foe(&"robot_gunner", Vector2(15, 10))
	assert_eq(TypeHint.target(arena), ahead)
	ahead.hp = 0.0
	assert_null(TypeHint.target(arena))  # 5 m behind him: outside the cone and CLOSE_M
	behind.pos = Vector2(18, 10)
	assert_eq(TypeHint.target(arena), behind)


func test_cone_and_range_edges() -> void:
	TypeHint.mode = &""
	assert_true(TypeHint.on())  # no --type-hint in the test run: default on
	var wide: Fighter = _foe(&"robot_thug", Vector2.from_angle(deg_to_rad(70.0)) * 5.0)
	assert_null(TypeHint.target(arena))  # 70 degrees off the aim at 5 m: outside the cone
	wide.pos = Vector2(TypeHint.RANGE_M, 0.0)
	assert_eq(TypeHint.target(arena), wide)  # exactly at range: in
	wide.pos = Vector2(-TypeHint.CLOSE_M, 0.0)
	assert_eq(TypeHint.target(arena), wide)  # exactly CLOSE_M behind: in
	var twin: Fighter = _foe(&"robot_gunner", Vector2(0.0, TypeHint.CLOSE_M))
	assert_eq(TypeHint.target(arena), wide)  # a tie keeps the first found
	twin.pos = Vector2(0.0, TypeHint.CLOSE_M - 0.1)
	assert_eq(TypeHint.target(arena), twin)
