extends GutTest
## n35 types: the resist is applied once in CombatArena.damage; exact figures (registry rule:
## one resisted case, one weak case, the cap, the plate skip, the flag's before).

var arena: CombatArena
var squad: ArenaSquad


func before_each() -> void:
	DamageResist.mode = &"on"
	var rng: RandomNumberGenerator = RngRegistry.new(7).stream(&"combat")
	arena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad


func after_each() -> void:
	DamageResist.mode = &""


## A foe of `kind` at the origin facing Rivet (hit from the left = its front) or away.
func _foe(kind: StringName, rear: bool = false) -> Fighter:
	var f: Fighter = squad.spawn_member(arena, Vector2.ZERO, kind)
	f.pos = Vector2.ZERO
	f.brain_owned = true
	f.facing = Vector2.RIGHT if rear else Vector2.LEFT
	arena.hit_dir = Vector2.RIGHT
	arena.hit_at = f.pos
	return f


func _taken(f: Fighter, amount: float, weapon: StringName) -> float:
	var before: float = f.hp
	arena.damage(f, amount, arena.rivet.id, weapon)
	return before - f.hp


func test_k_reads_rows_and_defaults_to_one() -> void:
	assert_almost_eq(DamageResist.k(&"robot_thug", DamageTypes.REND), 3.0, 1e-6)
	assert_almost_eq(DamageResist.k(&"robot_thug", DamageTypes.PIERCE), 0.85, 1e-6)
	assert_eq(DamageResist.k(&"robot_thug", DamageTypes.ELECTRIC), 1.0)
	assert_eq(DamageResist.k(&"robot_thug", DamageTypes.NONE), 1.0)
	assert_eq(DamageResist.k(&"patrol_cop", DamageTypes.REND), 1.0)
	assert_eq(DamageResist.k(&"", DamageTypes.PLASMA), 1.0)


func test_resisted_and_weak_hits_on_a_thug() -> void:
	var thug: Fighter = _foe(&"robot_thug", true)
	assert_almost_eq(_taken(thug, 1.0, &"pistol"), 0.85, 1e-5)  # pierce 0.85
	assert_almost_eq(_taken(thug, 0.34, &"chainsaw"), 1.02, 1e-5)  # rend 3.0
	assert_almost_eq(_taken(thug, 1.0, &"kerf_slice"), 1.0, 1e-5)  # untyped
	assert_almost_eq(_taken(thug, 1.0, &"ram"), 1.0, 1e-5)  # a ghost move: blunt, never resisted


func test_off_is_the_plain_before() -> void:
	DamageResist.mode = &"off"
	var thug: Fighter = _foe(&"robot_thug", true)
	assert_almost_eq(_taken(thug, 1.5, &"katana"), 1.5, 1e-5)
	assert_almost_eq(_taken(thug, 0.34, &"chainsaw"), 0.34, 1e-5)
	var shield: Fighter = _foe(&"shield_robot")
	assert_almost_eq(_taken(shield, 3.0, &"plasma_sword"), 0.6, 1e-5)  # front 0.2


func test_plasma_skips_the_shield_front_and_a_blade_does_not() -> void:
	var shield: Fighter = _foe(&"shield_robot")
	assert_almost_eq(_taken(shield, 3.0, &"plasma_sword"), 7.5, 1e-5)  # 3 x 1.0 x 2.5
	var other: Fighter = _foe(&"shield_robot")
	assert_almost_eq(_taken(other, 1.5, &"katana"), 0.21, 1e-5)  # 1.5 x 0.2 x 0.7


func test_rear_hits_keep_the_rear_mult() -> void:
	var war: Fighter = _foe(&"war_machine", true)
	assert_almost_eq(_taken(war, 1.0, &"chainsaw"), 4.5, 1e-5)  # rear 1.5 x rend 3.0
	var front: Fighter = _foe(&"war_machine")
	assert_almost_eq(_taken(front, 1.0, &"chainsaw"), 3.0, 1e-5)  # plate skipped: 1.0 x 3.0


func test_the_factor_is_clamped() -> void:
	var rows: Dictionary[StringName, DamageResist.Row] = DamageResist._rows
	var row: DamageResist.Row = DamageResist.Row.new()
	row.resist[DamageTypes.FIRE] = 0.01
	row.resist[DamageTypes.BLAST] = 9.0
	DamageResist._rows = {&"test_bot": row}
	assert_almost_eq(DamageResist.k(&"test_bot", DamageTypes.FIRE), DamageResist.MIN_K, 1e-6)
	assert_almost_eq(DamageResist.k(&"test_bot", DamageTypes.BLAST), DamageResist.MAX_K, 1e-6)
	DamageResist._rows = rows


func test_humans_and_rivet_are_never_resisted() -> void:
	var cop: Fighter = _foe(&"patrol_cop")
	assert_almost_eq(_taken(cop, 0.5, &"chainsaw"), 0.5, 1e-5)
	arena.rivet.hp = 100.0
	arena.damage(arena.rivet, 10.0, 99, &"plasma_rifle")
	assert_almost_eq(arena.rivet.hp, 90.0, 1e-5)


func test_plate_ignore_lists() -> void:
	assert_true(DamageResist.ignores_plate(&"shield_robot", DamageTypes.PLASMA))
	assert_false(DamageResist.ignores_plate(&"shield_robot", DamageTypes.REND))
	assert_true(DamageResist.ignores_plate(&"war_machine", DamageTypes.REND))
	assert_false(DamageResist.ignores_plate(&"war_machine", DamageTypes.NONE))
	assert_false(DamageResist.ignores_plate(&"patrol_cop", DamageTypes.PLASMA))


func test_the_launch_flag_and_its_default() -> void:
	DamageResist.mode = &""
	LaunchArgs.parse([])
	assert_true(DamageResist.DEFAULT_ON)
	assert_true(DamageResist.on())
	LaunchArgs.parse(["--damage-types=off"])
	assert_false(DamageResist.on())
	LaunchArgs.parse(["--damage-types=on"])
	assert_true(DamageResist.on())
	LaunchArgs.parse([])


func test_a_finisher_is_never_scaled_and_off_keeps_damage_k() -> void:
	var cop: Fighter = _foe(&"patrol_cop")
	arena.damage(cop, cop.hp, arena.rivet.id, &"katana", MeleeLethal.FINISH)
	assert_false(cop.alive())
	DamageResist.mode = &"off"
	var thug: Fighter = _foe(&"robot_thug", true)
	thug.damage_k = 0.5
	assert_almost_eq(_taken(thug, 1.5, &"chainsaw"), 0.75, 1e-5)


func test_a_row_keeps_only_known_numeric_types() -> void:
	var row: DamageResist.Row = DamageResist._row(
		{"resist": {"rend": "x", "laser": 2.0, "slash": 2}, "plate_ignore": ["plasma", "laser"]}
	)
	assert_eq(row.resist.size(), 1)
	var slash: float = row.resist.get(DamageTypes.SLASH, 0.0)
	assert_almost_eq(slash, 2.0, 1e-6)
	assert_eq(row.plate_ignore, [DamageTypes.PLASMA] as Array[StringName])
