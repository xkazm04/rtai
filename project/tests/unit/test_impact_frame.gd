extends GutTest
## n39 impact, round 2: the held frame has one owner (HeldFrame). Two held contacts landing
## together share one frame and one stack of cues (the heavier keeps it), the street's perfect
## parry is budgeted for a crowd, another lane's longer stop is never added to, and the boss's
## parry star is the small one while the pass is on.


func before_each() -> void:
	ImpactFlag.mode = &"on"


func after_each() -> void:
	ImpactFlag.mode = &""


func _arena() -> CombatArena:
	var bus: EventBus = autofree(EventBus.new())
	var reg: RngRegistry = RngRegistry.new(3)
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), bus, reg.stream(&"combat"))
	arena.duel = Duel.make(true, false)
	return arena


func _fx(arena: CombatArena, clock: SimClock) -> ImpactFx:
	var host: Node2D = autofree(Node2D.new())
	ImpactFx.offer_cam(arena, FeelCam.attach(arena, clock))
	return ImpactFx.attach(host, arena, 48.0)


func test_two_held_contacts_on_one_tick_have_one_owner_the_heavier() -> void:
	var arena: CombatArena = _arena()
	var clock: SimClock = SimClock.new()
	var fx: ImpactFx = _fx(arena, clock)
	var played: Array[StringName] = []
	ImpactSound.offer(arena, func(id: StringName, _at: Vector2, _t: int) -> void: played.append(id))
	arena.tick = 100
	fx.land(ClashWatch.PERFECT, Vector2.ZERO, Vector2.RIGHT)  # stop 9
	var cues: int = played.size()
	fx.land(ClashWatch.BREAK_BOSS, Vector2.ZERO, Vector2.RIGHT)  # stop 7: dropped whole
	assert_eq(fx.bursts.size(), 1)
	assert_eq(fx.bursts[0].row.id, ClashWatch.PERFECT)
	assert_eq(played.size(), cues, "no second stack of cues")
	assert_false(fx.answered.has(ClashWatch.BREAK_BOSS))
	arena.tick = 102
	fx.land(ClashWatch.RIPOSTE, Vector2.ZERO, Vector2.RIGHT)  # stop 10: takes the frame
	assert_eq(fx.bursts.size(), 1)
	assert_eq(fx.bursts[0].row.id, ClashWatch.RIPOSTE)
	fx.land(HitSpray.PLAIN, Vector2.ZERO, Vector2.RIGHT)  # no hold of its own: always lands
	assert_eq(fx.bursts.size(), 2)
	arena.tick = 106
	fx.land(ClashWatch.BREAK_BOSS, Vector2.ZERO, Vector2.RIGHT)  # a later beat: its own frame
	assert_eq(fx.bursts.size(), 3)
	var longest: int = fx.table.rows[ClashWatch.RIPOSTE].stop_ticks
	assert_almost_eq(clock.held(), longest * SimClock.TICK_DT, 1e-6, "holds never add up")


func test_the_street_s_held_frame_is_budgeted() -> void:
	var arena: CombatArena = _arena()
	var clock: SimClock = SimClock.new()
	var fx: ImpactFx = _fx(arena, clock)
	var row: ImpactTable.Row = fx.table.rows[ClashWatch.PERFECT_STREET]
	assert_gt(row.stop_gap, 0)
	assert_lt(row.stop_ticks, fx.table.rows[ClashWatch.PERFECT].stop_ticks)
	assert_lt(row.flash_m, fx.table.rows[ClashWatch.PERFECT].flash_m)
	arena.tick = 200
	fx.land(ClashWatch.PERFECT_STREET, Vector2.ZERO, Vector2.RIGHT)
	assert_eq(fx.frame.topped, 1)
	arena.tick = 200 + row.stop_gap - 1  # a second cop parried inside the gap: no second hold
	fx.land(ClashWatch.PERFECT_STREET, Vector2.ZERO, Vector2.RIGHT)
	assert_eq(fx.frame.topped, 1)
	assert_eq(fx.bursts.size(), 2, "its burst still draws")
	arena.tick = 200 + row.stop_gap * 2
	fx.land(ClashWatch.PERFECT_STREET, Vector2.ZERO, Vector2.RIGHT)
	assert_eq(fx.frame.topped, 2)


func test_another_lane_s_longer_stop_on_the_same_tick_is_not_added_to() -> void:
	var arena: CombatArena = _arena()
	var clock: SimClock = SimClock.new()
	var fx: ImpactFx = _fx(arena, clock)
	clock.hold(20 * SimClock.TICK_DT)  # a car crash, a soul's stomp
	fx.land(ClashWatch.PERFECT, Vector2.ZERO, Vector2.RIGHT)
	assert_almost_eq(clock.held(), 20 * SimClock.TICK_DT, 1e-6)


func test_the_boss_s_parry_star_is_the_small_one_with_the_pass_on() -> void:
	assert_true(ImpactFlag.small_star())
	assert_almost_eq(ImpactFlag.star(0.9), 0.405, 1e-6, "the street's StanceMarks star too")
	ImpactFlag.mode = &"off"
	assert_false(ImpactFlag.small_star())
	assert_eq(ImpactFlag.star(0.9), 0.9, "the base's 0.9 m street star")


func test_the_blow_that_takes_rivet_s_last_hp_is_his_heaviest_answer() -> void:
	var arena: CombatArena = _arena()
	var clock: SimClock = SimClock.new()
	var fx: ImpactFx = _fx(arena, clock)
	var r: Fighter = arena.rivet
	arena.hit_dir = Vector2.LEFT
	arena.tick = 50
	r.hp = 0.0
	arena.damaged.emit(r, 3.0, &"baton", r.pos, 1.0)  # a small blow, but the last
	var row: ImpactTable.Row = fx.table.rows[HitSpray.RIVET_DOWN]
	assert_eq(fx.answered[HitSpray.RIVET_DOWN], 1)
	assert_almost_eq(clock.held(), row.stop_ticks * SimClock.TICK_DT, 1e-6)
	assert_gt(row.sparks, fx.table.rows[HitSpray.RIVET_HARD].sparks)
	assert_gt(row.chips, fx.table.rows[HitSpray.RIVET_HARD].chips)
	assert_true(row.cues.is_empty(), "the game's own death cue speaks")


func test_the_blow_that_defeats_a_boss_is_the_heaviest_contact_of_all() -> void:
	var arena: CombatArena = _arena()
	var clock: SimClock = SimClock.new()
	var fx: ImpactFx = _fx(arena, clock)
	var boss: Fighter = arena.spawn_guard(arena.rivet.pos + Vector2(2.0, 0.0))
	boss.kind = Fighter.Kind.BOSS
	boss.brain_owned = true
	boss.radius_m = 1.5
	arena.hit_dir = Vector2.RIGHT
	arena.tick = 80
	boss.hp = 0.0
	arena.damaged.emit(boss, 2.0, &"claw", boss.pos, 1.0)
	var row: ImpactTable.Row = fx.table.rows[HitSpray.BOSS_DOWN]
	assert_eq(fx.answered[HitSpray.BOSS_DOWN], 1)
	assert_false(fx.answered.has(HitSpray.KILL_BLADE), "not a street robot's kill")
	assert_almost_eq(clock.held(), row.stop_ticks * SimClock.TICK_DT, 1e-6)
	for id: StringName in fx.table.rows:
		assert_lte(fx.table.rows[id].stop_ticks, row.stop_ticks, "%s holds longer" % id)
	assert_lt(fx.bursts[0].ground.y, boss.pos.y, "on his chest, not at his feet")


func test_resting_plating_lies_under_the_bodies() -> void:
	var arena: CombatArena = _arena()
	var fx: ImpactFx = _fx(arena, SimClock.new())
	assert_false(fx.ground.z_as_relative)
	assert_lt(fx.ground.z_index, RenderLayers.z(&"actors"))
	assert_eq(fx.table.rows[ClashWatch.PERFECT].chips, 0, "a parry strikes no plating off")


func test_a_boss_coming_back_in_his_next_phase_sheds_sparks_once() -> void:
	var arena: CombatArena = _arena()
	var clock: SimClock = SimClock.new()
	var fx: ImpactFx = _fx(arena, clock)
	var boss: Fighter = arena.spawn_guard(arena.rivet.pos + Vector2(2.0, 0.0))
	boss.kind = Fighter.Kind.BOSS
	boss.brain_owned = true
	ImpactFlag.phase(arena, 0)  # the phase the fight opens in: nothing
	fx.watch.bind()
	assert_eq(fx.bursts.size(), 0)
	arena.tick = 300
	ImpactFlag.phase(arena, 1)
	fx.watch.bind()
	fx.watch.bind()
	assert_eq(fx.answered[ClashWatch.BOSS_PHASE], 1, "once")
	assert_eq(clock.held(), 0.0, "not Rivet's contact: nothing holds")
	ImpactFlag.mode = &"off"
	ImpactFlag.phase(arena, 2)
	assert_eq(ImpactFlag.phase_of(arena).x, 1, "nothing is noted with the pass off")


func test_a_boss_s_add_dies_a_robot_s_death_not_a_boss_s_defeat() -> void:
	var arena: CombatArena = _arena()
	var clock: SimClock = SimClock.new()
	var fx: ImpactFx = _fx(arena, clock)
	var gang: BossSpec = BossSpec.shipped(&"king_gang")
	var adds: BossAdds = BossAdds.new()
	var pts: Array[Vector2] = [arena.rivet.pos + Vector2(2.0, 0.0)]
	assert_eq(adds.spawn(arena, gang, RngRegistry.new(3).stream(gang.rng), pts, 1), 1)
	var add: Fighter = arena.hostiles[0]
	assert_eq(add.kind, Fighter.Kind.BOSS, "an add runs on a BossFight of its own")
	assert_false(ClashKind.act_boss(add))
	assert_true(HitSpray.robot(add), "the King's gang are bots: sparks, never red")
	assert_null(ClashKind.boss_of(arena))
	assert_eq(ClashKind.of_break(add), ClashWatch.BREAK_ROBOT)
	assert_eq(ClashKind.of_finish(add), ClashWatch.FINISHER_ROBOT)
	arena.hit_dir = Vector2.RIGHT
	arena.tick = 80
	add.hp = 0.0
	arena.damaged.emit(add, 2.0, &"claw", add.pos, 1.0)
	assert_false(fx.answered.has(HitSpray.BOSS_DOWN), "the King's 12-tick defeat stays his")
	var kills: int = fx.answered.get(HitSpray.KILL_BLADE, 0)
	assert_eq(kills, 1)
	assert_lt(clock.held(), fx.table.rows[HitSpray.BOSS_DOWN].stop_ticks * SimClock.TICK_DT)
