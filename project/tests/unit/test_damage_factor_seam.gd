extends GutTest
## wk03 CB-13: DamageResist.factor is the one formula. Over every TTK weapon (playable guns, claw,
## melee_weapons.json) x every enemy kind x front / rear, with typed damage and the light floor
## each on and off: (1) factor equals the n36 inline formula it replaced, (2) arena.damage takes
## exactly amount x factor(plate met) x damage_k, so scale() is unchanged and pure-callable.

var arena: CombatArena
var squad: ArenaSquad


func before_each() -> void:
	var rng: RandomNumberGenerator = RngRegistry.new(5).stream(&"combat")
	arena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad


func after_each() -> void:
	DamageResist.mode = &""
	DamageResist.floor_mode = &""


func _weapons() -> Array[StringName]:
	var out: Array[StringName] = WeaponTable.shipped().playable()
	out.append(MeleeTable.CLAW)
	out.append_array(MeleeTable.weapon_ids())
	return out


func _kinds() -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in EnemyRoster.shipped(EnemyRoster.TABLE, true).archetypes:
		out.append(id)
	return out


## The n36 body of DamageResist.scale after FoeArmor.impact, verbatim.
func _n36(kind: StringName, weapon: StringName, plate: float, dk: float) -> float:
	if not DamageResist.on():
		return plate * dk
	var type: StringName = DamageTypes.resisted_type(weapon)
	if DamageResist.ignores_plate(kind, type):
		plate = maxf(plate, 1.0)
	var f: float = plate * dk * DamageResist.k(kind, type)
	return maxf(f, DamageResist.light_floor(kind, weapon) * dk)


func test_the_grid_is_the_size_the_plan_names() -> void:
	assert_true(_weapons().size() >= 18, "weapons %d" % _weapons().size())
	assert_eq(_kinds().size(), 16)  # n39 foes: + pouncer, winch, lobber, snapper


func test_factor_equals_the_n36_formula_everywhere() -> void:
	var checked: int = 0
	for arm: StringName in [&"on", &"off"]:
		for fl: StringName in [&"on", &"off"]:
			DamageResist.mode = arm
			DamageResist.floor_mode = fl
			for kind: StringName in _kinds():
				for weapon: StringName in _weapons():
					for plate: float in [0.2, 0.25, 0.5, 1.0, 1.5]:
						for dk: float in [1.0, 0.7]:
							var want: float = _n36(kind, weapon, plate, dk)
							var got: float = DamageResist.factor(kind, weapon, plate, dk)
							if got != want:
								fail_test(
									(
										"%s %s %s/%s p%s: %s != %s"
										% [kind, weapon, arm, fl, plate, got, want]
									)
								)
								return
							checked += 1
	assert_eq(checked, 4 * _kinds().size() * _weapons().size() * 10)


func test_arena_damage_k_is_the_factor_front_and_rear() -> void:
	var checked: int = 0
	for fl: StringName in [&"on", &"off"]:
		DamageResist.mode = &"on"
		DamageResist.floor_mode = fl
		for kind: StringName in _kinds():
			for weapon: StringName in _weapons():
				for rear: bool in [false, true]:
					checked += _one(kind, weapon, rear)
	assert_gt(checked, 600)


## One hit on a fresh lone foe: the `damaged` k equals factor(plate met). Blasts are skipped
## (FoeArmor.impact lifts their plate before the factor; the plate is not k's figure).
func _one(kind: StringName, weapon: StringName, rear: bool) -> int:
	if RangeRead.blast(weapon):
		return 0
	before_each()
	DamageResist.mode = &"on"
	var f: Fighter = squad.spawn_member(arena, Vector2.ZERO, kind)
	f.pos = Vector2.ZERO
	f.brain_owned = true
	f.facing = Vector2.RIGHT if rear else Vector2.LEFT
	f.hp = 1000.0
	arena.hit_dir = Vector2.RIGHT
	arena.hit_at = f.pos
	var plate: float = FoeArmor.k(f, arena.hit_dir, &"shot", squad, arena.tick)
	var want: float = DamageResist.factor(kind, weapon, plate, f.damage_k)
	var got: Array[float] = []
	var linked: int = arena.damaged.connect(
		func(_v: Fighter, _a: float, _w: StringName, _at: Vector2, k: float) -> void: got.append(k)
	)
	assert_eq(linked, OK)
	arena.damage(f, 0.01, arena.rivet.id, weapon)
	assert_eq(got.size(), 1, "%s %s" % [kind, weapon])
	if got.size() == 1:
		assert_almost_eq(got[0], want, 1e-9, "%s %s rear=%s" % [kind, weapon, rear])
	return 1


func test_a_row_built_by_hand_gets_the_same_formula() -> void:
	DamageResist.mode = &"on"
	DamageResist.floor_mode = &"on"
	var row: DamageResist.Row = DamageResist.Row.new()
	row.resist[DamageTypes.PIERCE] = 0.5
	row.light_floor = 0.8
	assert_almost_eq(DamageResist.factor_row(row, &"pistol", 1.0), 0.8, 1e-6)  # floored
	assert_almost_eq(DamageResist.factor_row(row, &"gatling", 1.0), 0.5, 1e-6)  # medium: no floor
	assert_almost_eq(DamageResist.factor_row(null, &"pistol", 0.3), 0.3, 1e-6)
	row.resist[DamageTypes.PIERCE] = 9.0
	assert_almost_eq(DamageResist.factor_row(row, &"gatling", 1.0), DamageResist.MAX_K, 1e-6)
	DamageResist.mode = &"off"
	assert_almost_eq(DamageResist.factor_row(row, &"gatling", 0.25, 2.0), 0.5, 1e-6)
