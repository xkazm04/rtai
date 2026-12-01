extends GutTest
## n36 soften: a light round (hit_class light, or the quest assault rifle) never takes less than
## the robot row's `light_floor` of its damage; every other round, face and kind keeps its n35
## figure. Exact numbers: sentry 0.32, shield robot 0.42, war machine 1.0 (enemies.json).

var arena: CombatArena
var squad: ArenaSquad


func before_each() -> void:
	DamageResist.mode = &"on"
	DamageResist.floor_mode = &"on"
	var rng: RandomNumberGenerator = RngRegistry.new(11).stream(&"combat")
	arena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad


func after_each() -> void:
	DamageResist.mode = &""
	DamageResist.floor_mode = &""
	TypeHint.mode = &""


## A foe of `kind` at the origin facing Rivet (hit from the left = its front) or away.
func _foe(kind: StringName, rear: bool = false) -> Fighter:
	var f: Fighter = squad.spawn_member(arena, Vector2.ZERO, kind)
	f.pos = Vector2.ZERO
	f.brain_owned = true
	f.facing = Vector2.RIGHT if rear else Vector2.LEFT
	arena.hit_dir = Vector2.RIGHT
	arena.hit_at = f.pos
	return f


func _taken(kind: StringName, amount: float, weapon: StringName, rear: bool = false) -> float:
	var f: Fighter = _foe(kind, rear)
	var before: float = f.hp
	arena.damage(f, amount, arena.rivet.id, weapon)
	return before - f.hp


func test_light_rounds_are_the_light_hit_class_and_the_quest_rifle() -> void:
	for w: StringName in [&"pistol", &"machine_pistol", &"gloria", &"shotgun", &"assault-rifle"]:
		assert_true(DamageResist.is_light(w), String(w))
	for w: StringName in [&"gatling", &"homing_shard", &"hand_cannon", &"plasma_rifle", &"claw"]:
		assert_false(DamageResist.is_light(w), String(w))


func test_floors_read_the_rows() -> void:
	assert_almost_eq(DamageResist.light_floor(&"sentry_turret", &"pistol"), 0.32, 1e-6)
	assert_almost_eq(DamageResist.light_floor(&"shield_robot", &"gloria"), 0.42, 1e-6)
	assert_almost_eq(DamageResist.light_floor(&"war_machine", &"machine_pistol"), 1.0, 1e-6)
	assert_eq(DamageResist.light_floor(&"robot_thug", &"pistol"), 0.0)  # no floor on its row
	assert_eq(DamageResist.light_floor(&"patrol_cop", &"pistol"), 0.0)  # humans have no row
	assert_eq(DamageResist.light_floor(&"sentry_turret", &"gatling"), 0.0)  # a medium round


func test_front_shots_on_armoured_robots() -> void:
	assert_almost_eq(_taken(&"sentry_turret", 1.0, &"pistol"), 0.32, 1e-5)  # n35 0.25 x 0.5
	assert_almost_eq(_taken(&"sentry_turret", 0.5, &"machine_pistol"), 0.16, 1e-5)
	assert_almost_eq(_taken(&"shield_robot", 1.0, &"gloria"), 0.42, 1e-5)  # n35 0.2 x 0.6
	assert_almost_eq(_taken(&"war_machine", 1.0, &"pistol"), 1.0, 1e-5)  # n35 0.5 x 0.75
	assert_almost_eq(_taken(&"sentry_turret", 0.5, &"gatling"), 0.0625, 1e-5)  # unchanged
	assert_almost_eq(_taken(&"war_machine", 1.0, &"chainsaw"), 3.0, 1e-5)  # the counter: same


func test_a_rear_above_the_floor_keeps_its_figure() -> void:
	assert_almost_eq(_taken(&"sentry_turret", 1.0, &"pistol", true), 0.5, 1e-5)  # pierce 0.5
	assert_almost_eq(_taken(&"shield_robot", 1.0, &"pistol", true), 0.6, 1e-5)
	assert_almost_eq(_taken(&"war_machine", 1.0, &"pistol", true), 1.125, 1e-5)  # 1.5 x 0.75
	assert_almost_eq(_taken(&"robot_thug", 1.0, &"pistol"), 0.85, 1e-5)
	assert_almost_eq(_taken(&"patrol_cop", 1.0, &"pistol"), 1.0, 1e-5)


func test_off_is_n35_and_types_off_is_the_plain_plate() -> void:
	DamageResist.floor_mode = &"off"
	assert_almost_eq(_taken(&"sentry_turret", 1.0, &"pistol"), 0.125, 1e-5)
	assert_almost_eq(_taken(&"war_machine", 1.0, &"pistol"), 0.375, 1e-5)
	DamageResist.floor_mode = &"on"
	DamageResist.mode = &"off"
	assert_false(DamageResist.floor_on())
	assert_almost_eq(_taken(&"sentry_turret", 1.0, &"pistol"), 0.25, 1e-5)
	assert_almost_eq(_taken(&"war_machine", 1.0, &"pistol"), 0.5, 1e-5)


func test_the_floor_scales_with_damage_k() -> void:
	var war: Fighter = _foe(&"war_machine")
	war.damage_k = 0.5
	var before: float = war.hp
	arena.damage(war, 2.0, arena.rivet.id, &"pistol")
	assert_almost_eq(before - war.hp, 1.0, 1e-5)  # 2 x floor 1.0 x 0.5


func test_the_flag_and_its_default() -> void:
	DamageResist.floor_mode = &""
	LaunchArgs.parse([])
	assert_eq(DamageResist.floor_on(), DamageResist.FLOOR_DEFAULT_ON)
	LaunchArgs.parse(["--light-floor=off"])
	assert_false(DamageResist.floor_on())
	LaunchArgs.parse(["--light-floor=on"])
	assert_true(DamageResist.floor_on())
	DamageResist.mode = &""
	LaunchArgs.parse(["--light-floor=on", "--damage-types=off"])
	assert_false(DamageResist.floor_on())
	LaunchArgs.parse([])


func test_a_row_clamps_its_floor() -> void:
	assert_almost_eq(DamageResist._row({"light_floor": 1.7}).light_floor, 1.0, 1e-6)
	assert_almost_eq(DamageResist._row({"light_floor": -0.2}).light_floor, 0.0, 1e-6)
	assert_almost_eq(DamageResist._row({"light_floor": 0.3}).light_floor, 0.3, 1e-6)
	assert_eq(DamageResist._row({"light_floor": "x"}).light_floor, 0.0)
	assert_eq(DamageResist._row({}).light_floor, 0.0)


func test_the_wheel_pip_reads_the_floor() -> void:
	TypeHint.mode = &"on"
	var war: Fighter = _foe(&"war_machine")
	assert_eq(TypeHint.read(war, &"pistol", squad), TypeHint.NORMAL)  # floor 1.0
	assert_eq(TypeHint.read(war, &"gatling", squad), TypeHint.POOR)  # 0.5 x 0.75
	var shield: Fighter = _foe(&"shield_robot")
	assert_eq(TypeHint.read(shield, &"pistol", squad), TypeHint.POOR)  # floor 0.42
	DamageResist.floor_mode = &"off"
	assert_eq(TypeHint.read(war, &"pistol", squad), TypeHint.POOR)  # n35: 0.375
