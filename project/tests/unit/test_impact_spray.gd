extends GutTest
## n39 impact: a hit that costs a robot hp and does not kill it sprays by the weapon's weight
## (HitSpray); a round glances back, a blade's sparks follow the cut; humans never spray; Rivet's
## own hurt sprays along the blow.

var _got: Array[StringName] = []
var _dirs: Array[Vector2] = []


func before_each() -> void:
	_got.clear()
	_dirs.clear()


func _arena() -> CombatArena:
	var bus: EventBus = autofree(EventBus.new())
	var rng: RandomNumberGenerator = RngRegistry.new(3).stream(&"combat")
	return CombatArena.new(CombatTuning.shipped(), bus, rng)


func _spray(arena: CombatArena) -> HitSpray:
	var s: HitSpray = HitSpray.attach(arena, ImpactTable.shipped())
	@warning_ignore("return_value_discarded")
	s.sprayed.connect(
		func(kind: StringName, _at: Vector2, dir: Vector2) -> void:
			_got.append(kind)
			_dirs.append(dir)
	)
	return s


func _robot(arena: CombatArena) -> Fighter:
	var h: Fighter = arena.spawn_guard(Vector2(4.0, 0.0))
	h.pos = arena.rivet.pos + Vector2(4.0, 0.0)
	h.machine = true
	return h


func test_the_weight_of_the_weapon_picks_the_row() -> void:
	assert_eq(HitSpray.kind_of(&"claw"), HitSpray.PLAIN)
	assert_eq(HitSpray.kind_of(&"pistol"), HitSpray.LIGHT)
	assert_eq(HitSpray.kind_of(&"katana"), HitSpray.HEAVY)
	assert_eq(HitSpray.kind_of(&"flamethrower"), &"", "fire does not spark")
	var t: ImpactTable = ImpactTable.shipped()
	assert_gt(t.rows[HitSpray.HEAVY].sparks, t.rows[HitSpray.PLAIN].sparks)
	assert_gt(t.rows[HitSpray.PLAIN].sparks, t.rows[HitSpray.LIGHT].sparks)
	assert_eq(t.rows[HitSpray.PLAIN].stop_ticks, 0, "a plain hit holds nothing of its own")


func test_what_the_hit_did_moves_the_row() -> void:
	assert_eq(HitSpray.tier(&"katana", 0.2), HitSpray.LIGHT, "a blocked cut only glances")
	assert_eq(HitSpray.tier(&"claw", 1.0), HitSpray.PLAIN)
	assert_eq(HitSpray.tier(&"claw", 2.0), HitSpray.HEAVY, "an effective hit bites harder")
	assert_eq(HitSpray.tier(&"pistol", 2.0), HitSpray.PLAIN)
	assert_eq(HitSpray.tier(&"flamethrower", 2.0), &"")


func test_a_round_glances_back_and_a_blade_follows_through() -> void:
	var arena: CombatArena = _arena()
	var s: HitSpray = _spray(arena)
	var h: Fighter = _robot(arena)
	arena.hit_dir = Vector2.RIGHT
	arena.tick = 10
	arena.damaged.emit(h, 1.0, &"pistol", h.pos, 1.0)
	arena.tick = 20
	arena.damaged.emit(h, 1.0, &"claw", h.pos, 1.0)
	assert_eq(_got.size(), 2)
	assert_eq(_got[0], HitSpray.LIGHT)
	assert_almost_eq(_dirs[0].x, -1.0, 0.001, "back toward the shooter")
	assert_eq(_got[1], HitSpray.PLAIN)
	assert_almost_eq(_dirs[1].x, 1.0, 0.001, "along the cut")
	assert_not_null(s)


func test_a_body_sprays_once_per_gap() -> void:
	var arena: CombatArena = _arena()
	var s: HitSpray = _spray(arena)
	var h: Fighter = _robot(arena)
	for tick: int in [10, 11, 12, 13, 10 + HitSpray.GAP_TICKS]:
		arena.tick = tick
		arena.damaged.emit(h, 0.5, &"gatling", h.pos, 1.0)
	assert_eq(_got.size(), 2)
	assert_not_null(s)


func test_humans_do_not_spray() -> void:
	var arena: CombatArena = _arena()
	var s: HitSpray = _spray(arena)
	var human: Fighter = arena.spawn_guard(Vector2(4.0, 0.0))
	arena.damaged.emit(human, 1.0, &"claw", human.pos, 1.0)
	human.hp = 0.0
	arena.damaged.emit(human, 1.0, &"claw", human.pos, 1.0)
	assert_eq(_got.size(), 0)
	assert_not_null(s)


func test_the_killing_hit_is_the_biggest_answer() -> void:
	var arena: CombatArena = _arena()
	var s: HitSpray = _spray(arena)
	var h: Fighter = _robot(arena)
	h.hp = 0.0
	arena.damaged.emit(h, 1.0, &"pistol", h.pos, 1.0)
	assert_eq(_got, [HitSpray.KILL] as Array[StringName])
	var t: ImpactTable = ImpactTable.shipped()
	assert_gt(t.rows[HitSpray.KILL].sparks, t.rows[HitSpray.HEAVY].sparks)
	assert_gt(t.rows[HitSpray.KILL].flash_m, t.rows[HitSpray.HEAVY].flash_m)
	assert_eq(HitSpray.kill_of(&"rocket_launcher"), &"", "a blast has its own burst")
	assert_eq(HitSpray.kill_of(&"katana"), HitSpray.KILL_BLADE)
	assert_lt(
		t.rows[HitSpray.KILL_BLADE].flash_m, t.rows[HitSpray.KILL].flash_m, "the streak stays"
	)
	assert_eq(HitSpray.kill_of(&"flamethrower"), &"")
	assert_not_null(s)


func test_rivet_hurt_sprays_along_the_blow() -> void:
	var arena: CombatArena = _arena()
	var s: HitSpray = _spray(arena)
	arena.hit_dir = Vector2.DOWN
	arena.damaged.emit(arena.rivet, 5.0, &"robo-tazer", arena.rivet.pos, 1.0)
	assert_eq(_got.size(), 1)
	assert_eq(_got[0], HitSpray.RIVET)
	assert_almost_eq(_dirs[0].y, 1.0, 0.001)
	arena.tick += 30
	var hard: float = HitSpray.HARD_SHARE * arena.rivet.max_hp
	arena.damaged.emit(arena.rivet, hard, &"robo-tazer", arena.rivet.pos, 1.0)
	assert_eq(_got[1], HitSpray.RIVET_HARD, "a hit of 15 % of his hp is a hard one")
	assert_not_null(s)


func test_a_boss_is_a_robot_and_sprays() -> void:
	var arena: CombatArena = _arena()
	var s: HitSpray = _spray(arena)
	var boss: Fighter = Fighter.make(Fighter.Kind.BOSS, 900, Vector2(3.0, 0.0), 300.0)
	boss.brain_owned = true
	arena.tick = 30
	arena.damaged.emit(boss, 1.0, &"claw", boss.pos, 1.0)
	assert_eq(_got, [HitSpray.PLAIN] as Array[StringName])
	assert_eq(s.struck, boss)


func test_the_layer_keeps_the_struck_robot_to_seat_the_burst() -> void:
	ImpactFlag.mode = &"on"
	var arena: CombatArena = _arena()
	var host: Node2D = autofree(Node2D.new())
	var fx: ImpactFx = ImpactFx.attach(host, arena, 48.0)
	ImpactFlag.mode = &""
	var h: Fighter = _robot(arena)
	arena.damaged.emit(h, 1.0, &"claw", h.pos, 1.0)
	assert_eq(fx.bursts.size(), 1)
	assert_eq(fx.bursts[0].follow, h)
	fx.bursts[0].seat(Vector2(7.0, 3.0))
	assert_eq(fx.bursts[0].at, Vector2(7.0, 3.0))
	assert_almost_eq(fx.bursts[0].ground.y, 3.0 + fx.bursts[0].row.lift_m, 0.001)
