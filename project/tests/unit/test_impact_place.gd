extends GutTest
## n39 impact, round 2: where a contact sits at the game's own scale and tilt. A body struck from
## one step away gets its answer on its FAR side (far_m; its near side is under Rivet's card), a
## melee kill's ring is only the front leaving along the blow, a hit from range keeps the plate
## that faces the shooter, and a soul's strike only throws sparks (its own teal frame speaks).

var _got: Array[StringName] = []
var _dirs: Array[Vector2] = []


func before_each() -> void:
	_got.clear()
	_dirs.clear()
	ImpactFlag.mode = &"on"


func after_each() -> void:
	ImpactFlag.mode = &""


func _arena() -> CombatArena:
	var bus: EventBus = autofree(EventBus.new())
	var rng: RandomNumberGenerator = RngRegistry.new(3).stream(&"combat")
	return CombatArena.new(CombatTuning.shipped(), bus, rng)


func _robot(arena: CombatArena, off: Vector2) -> Fighter:
	var h: Fighter = arena.spawn_guard(arena.rivet.pos + off)
	h.pos = arena.rivet.pos + off
	h.machine = true
	return h


func _spray(arena: CombatArena) -> HitSpray:
	var s: HitSpray = HitSpray.attach(arena, ImpactTable.shipped())
	@warning_ignore("return_value_discarded")
	s.sprayed.connect(
		func(kind: StringName, _at: Vector2, dir: Vector2) -> void:
			_got.append(kind)
			_dirs.append(dir)
	)
	return s


func test_a_robot_struck_from_one_step_away_is_answered_on_its_far_side() -> void:
	var arena: CombatArena = _arena()
	var host: Node2D = autofree(Node2D.new())
	var fx: ImpactFx = ImpactFx.attach(host, arena, 32.0)
	var h: Fighter = _robot(arena, Vector2(0.0, -1.0))  # north of Rivet: behind his card
	arena.hit_dir = Vector2.UP
	arena.tick = 10
	arena.damaged.emit(h, 1.0, &"claw", h.pos, 1.0)
	var row: ImpactTable.Row = fx.table.rows[HitSpray.PLAIN]
	assert_gt(row.far_m, 0.0)
	assert_eq(fx.bursts.size(), 1)
	var b: ClashBurst = fx.bursts[0]
	assert_almost_eq(b.shift.y, -row.far_m, 1e-5, "further from Rivet")
	assert_almost_eq(b.ground.y, h.pos.y - row.far_m, 1e-5)
	b.seat(Vector2(5.0, 5.0))  # the plate as drawn: the shift stays
	assert_almost_eq(b.at.y, 5.0 - row.far_m, 1e-5)


func test_a_hit_from_range_keeps_the_plate_that_faces_the_shooter() -> void:
	var arena: CombatArena = _arena()
	var s: HitSpray = _spray(arena)
	var h: Fighter = _robot(arena, Vector2(7.0, 0.0))
	arena.hit_dir = Vector2.RIGHT
	arena.tick = 10
	arena.damaged.emit(h, 1.0, &"pistol", h.pos, 1.0)
	assert_eq(s.away, Vector2.ZERO)
	assert_almost_eq(_dirs[0].x, -1.0, 0.001, "its sparks glance back toward the muzzle")


func test_a_round_fired_point_blank_sprays_away_from_rivet() -> void:
	var arena: CombatArena = _arena()
	var s: HitSpray = _spray(arena)
	var h: Fighter = _robot(arena, Vector2(1.2, 0.0))
	arena.hit_dir = Vector2.RIGHT
	arena.tick = 10
	arena.damaged.emit(h, 1.0, &"pistol", h.pos, 1.0)
	assert_almost_eq(s.away.x, 1.0, 0.001)
	assert_almost_eq(_dirs[0].x, 1.0, 0.001, "not back over his own card")


func test_rivet_s_own_hurt_leaves_along_the_blow() -> void:
	var arena: CombatArena = _arena()
	var s: HitSpray = _spray(arena)
	arena.hit_dir = Vector2.LEFT
	arena.tick = 10
	arena.damaged.emit(arena.rivet, 2.0, &"baton", arena.rivet.pos, 1.0)
	assert_almost_eq(s.away.x, -1.0, 0.001)


func test_a_melee_kill_s_ring_is_only_the_front_that_leaves() -> void:
	var t: ImpactTable = ImpactTable.shipped()
	for id: StringName in [HitSpray.KILL, HitSpray.KILL_BLADE, ClashWatch.FINISHER_ROBOT]:
		assert_lt(t.rows[id].ring_arc, TAU - 0.01, String(id))
		assert_gt(t.rows[id].far_m, 0.0, String(id))
	assert_almost_eq(t.rows[ClashWatch.PERFECT].ring_arc, TAU, 1e-4, "the earned ring is whole")


func test_a_soul_s_strike_only_throws_sparks() -> void:
	assert_eq(HitSpray.kind_of(&"stomp_wave"), HitSpray.SOUL)
	assert_eq(HitSpray.tier(&"stomp", 2.0), HitSpray.SOUL, "never a tier harder")
	assert_eq(HitSpray.kill_of(&"ram"), HitSpray.KILL_SOUL)
	assert_eq(HitSpray.kill_of(&"dent_blast"), HitSpray.KILL_SOUL)
	assert_eq(HitSpray.kind_of(&"rocket_launcher"), HitSpray.SOUL, "a blast has its own burst")
	assert_eq(HitSpray.kind_of(&"car_ram"), HitSpray.SOUL, "a crash has its own frame")
	assert_eq(HitSpray.kill_of(&"car_blast"), HitSpray.KILL_SOUL)
	assert_eq(HitSpray.kill_of(&"rocket_launcher"), &"", "and its own death (blown apart)")
	var t: ImpactTable = ImpactTable.shipped()
	for id: StringName in [HitSpray.SOUL, HitSpray.KILL_SOUL]:
		var row: ImpactTable.Row = t.rows[id]
		assert_eq(row.flash_m, 0.0, "no cream star on a teal body")
		assert_eq(row.ring_m, 0.0, "the soul's own shock ring is the ring")
		assert_eq(row.stop_ticks, 0)
		assert_gt(row.sparks, 0)
		assert_true(row.cues.is_empty())


func test_a_parry_s_flare_sits_on_the_edge_of_rivet_s_card_toward_the_attacker() -> void:
	var arena: CombatArena = _arena()
	arena.duel = Duel.make(true, false)
	var host: Node2D = autofree(Node2D.new())
	var fx: ImpactFx = ImpactFx.attach(host, arena, 32.0)
	fx.watch.bind()
	var r: Fighter = arena.rivet
	arena.duel.parried.emit(r.pos + Vector2.UP * r.radius_m, Vector2.UP)  # the attacker: north
	var b: ClashBurst = fx.bursts[0]
	assert_lt(b.at.y, r.pos.y - 2.3, "above his head, not on his chest")
	assert_almost_eq(b.ground.y, r.pos.y - r.radius_m, 1e-5, "the ring still leaves his guard")
	arena.tick = 30
	arena.duel.parried.emit(r.pos + Vector2.RIGHT * r.radius_m, Vector2.RIGHT)
	assert_gt(fx.bursts[1].at.x, r.pos.x + 0.8, "beside him")
	arena.tick = 60
	arena.duel.parried.emit(r.pos + Vector2.DOWN * r.radius_m, Vector2.DOWN)
	assert_gt(fx.bursts[2].at.y, r.pos.y, "in front of his feet")


func test_in_a_boss_arena_the_flare_clears_his_taller_card() -> void:
	var r: Fighter = _arena().rivet
	var street: Vector2 = RivetCard.guard_edge(r, Vector2.UP)
	var pitch: Vector2 = RivetCard.guard_edge(r, Vector2.UP, true)
	assert_lt(pitch.y, street.y - 0.4, "higher: he is drawn 2.8 m tall there")
	assert_lt(pitch.y, r.pos.y - 2.8)


func test_quest_one_s_quartermaster_is_a_boss_and_a_human_he_never_sparks() -> void:
	var arena: CombatArena = _arena()
	var host: Node2D = autofree(Node2D.new())
	var fx: ImpactFx = ImpactFx.attach(host, arena, 32.0)
	var mertz: Fighter = arena.spawn_boss(arena.rivet.pos + Vector2(2.0, 0.0))
	assert_eq(mertz.kind, Fighter.Kind.BOSS)
	assert_false(ClashKind.act_boss(mertz))
	assert_false(HitSpray.robot(mertz))
	assert_null(ClashKind.boss_of(arena))
	arena.tick = 10
	arena.damaged.emit(mertz, 1.0, &"claw", mertz.pos, 1.0)
	mertz.hp = 0.0
	arena.tick = 30
	arena.damaged.emit(mertz, 1.0, &"claw", mertz.pos, 1.0)
	assert_eq(fx.bursts.size(), 0, "no spray, no boss_down: he bleeds")
	assert_eq(ClashKind.of_break(mertz), ClashWatch.BREAK_HUMAN)
	assert_eq(ClashKind.of_finish(mertz), ClashWatch.FINISHER_HUMAN)
