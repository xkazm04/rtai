extends GutTest
## wk03 CB-13: DamageReadout reads what the game does. Over every TTK weapon x every enemy kind x
## front / rear, floor on and off, its k equals the `damaged` k of a real hit on a lone foe (blasts
## included, with the hit's death kind), and the wheel pip reads the same rating.

var arena: CombatArena
var squad: ArenaSquad


func before_each() -> void:
	DamageResist.mode = &"on"
	var rng: RandomNumberGenerator = RngRegistry.new(9).stream(&"combat")
	arena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad


func after_each() -> void:
	DamageResist.mode = &""
	DamageResist.floor_mode = &""
	TypeHint.mode = &""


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


func _foe(kind: StringName, rear: bool) -> Fighter:
	before_each()
	var f: Fighter = squad.spawn_member(arena, Vector2.ZERO, kind)
	f.pos = Vector2.ZERO
	f.brain_owned = true
	f.facing = Vector2.RIGHT if rear else Vector2.LEFT
	f.hp = 1000.0
	arena.hit_dir = Vector2.RIGHT
	arena.hit_at = f.pos
	return f


func test_k_is_the_games_k_on_the_whole_grid() -> void:
	var checked: int = 0
	for fl: StringName in [&"on", &"off"]:
		DamageResist.floor_mode = fl
		for kind: StringName in _kinds():
			for weapon: StringName in _weapons():
				for rear: bool in [false, true]:
					checked += _one(kind, weapon, rear)
	assert_eq(checked, 2 * _kinds().size() * _weapons().size() * 2)


func _one(kind: StringName, weapon: StringName, rear: bool) -> int:
	var f: Fighter = _foe(kind, rear)
	var r: DamageReadout.Reading = DamageReadout.read(f, weapon, arena.hit_dir, squad)
	var got: Array[float] = []
	var linked: int = arena.damaged.connect(
		func(_v: Fighter, _a: float, _w: StringName, _at: Vector2, k: float) -> void: got.append(k)
	)
	assert_eq(linked, OK)
	arena.damage(f, 0.01, arena.rivet.id, weapon, DamageReadout.death_kind(f, weapon))
	var tag: String = "%s %s rear=%s floor=%s" % [kind, weapon, rear, DamageResist.floor_mode]
	assert_eq(got.size(), 1, tag)
	if got.size() == 1:
		assert_almost_eq(r.k, got[0], 1e-9, tag)
	return 1


func test_the_wheel_pip_reads_the_readout_on_every_robot_front() -> void:
	DamageResist.floor_mode = &"on"
	TypeHint.mode = &"on"
	for kind: StringName in _kinds():
		if DamageResist.row_of(kind) == null:
			continue
		for weapon: StringName in _weapons():
			var f: Fighter = _foe(kind, false)
			var r: DamageReadout.Reading = DamageReadout.read(f, weapon, -f.facing, squad)
			var id: StringName = RivetWheel.HANDS if weapon == MeleeTable.CLAW else weapon
			assert_eq(TypeHint.read(f, id, squad), r.rating, "%s %s" % [kind, weapon])


func test_named_cells() -> void:
	DamageResist.floor_mode = &"on"
	var war: Fighter = _foe(&"war_machine", false)
	var pistol: DamageReadout.Reading = DamageReadout.read(war, &"pistol", -war.facing, squad)
	assert_eq(pistol.rating, TypeHint.NORMAL)  # the light floor 1.0: NORMAL in range and wheel
	assert_true(pistol.light)
	assert_true(pistol.floored)
	assert_almost_eq(pistol.k, 1.0, 1e-9)
	assert_eq(pistol.hits_to_kill, ceili(war.max_hp / pistol.hp_per_hit - 1e-6))
	var saw: DamageReadout.Reading = DamageReadout.read(war, &"chainsaw", -war.facing, squad)
	assert_eq(saw.rating, TypeHint.EFFECTIVE)
	assert_false(saw.floored)
	var shield: Fighter = _foe(&"shield_robot", false)
	var p2: DamageReadout.Reading = DamageReadout.read(shield, &"pistol", -shield.facing, squad)
	assert_eq(p2.rating, TypeHint.POOR)
	assert_almost_eq(p2.k, 0.42, 1e-6)
	DamageResist.floor_mode = &"off"
	assert_false(DamageReadout.read(shield, &"pistol", -shield.facing, squad).floored)


func test_raw_hp_and_hits_to_kill() -> void:
	assert_almost_eq(DamageReadout.raw_hp(&"pistol"), 1.0, 1e-6, "100 / target_hp.human 100")
	assert_almost_eq(DamageReadout.raw_hp(&"shotgun"), 0.3 * 8.0, 1e-6, "pellets summed")
	assert_almost_eq(
		DamageReadout.raw_hp(MeleeTable.CLAW), MeleeTable.shipped().hits[0].damage, 1e-6
	)
	DamageResist.floor_mode = &"on"
	var war: Fighter = _foe(&"war_machine", false)
	var r: DamageReadout.Reading = DamageReadout.read(war, &"pistol", -war.facing, squad)
	assert_almost_eq(r.hp_per_hit, 1.0, 1e-6)
	assert_eq(r.hits_to_kill, ceili(war.max_hp))


func test_the_readout_parses_the_weapons_table_once_with_the_same_values() -> void:
	var a: WeaponTable = DamageReadout.weapons()
	assert_same(DamageReadout.weapons(), a, "d40: one parse, not two a read")
	var fresh: WeaponTable = WeaponTable.shipped()
	for id: StringName in fresh.weapons:
		assert_eq(a.weapon(id).damage, fresh.weapon(id).damage, String(id))
		assert_eq(a.weapon(id).pellets, fresh.weapon(id).pellets, String(id))
	assert_eq(DamageReadout.raw_hp(&"pistol") > 0.0, true)
