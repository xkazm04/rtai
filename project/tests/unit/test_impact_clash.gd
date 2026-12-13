extends GutTest
## n39 impact: the earned contacts of a duel are named from the duel's own signals (ClashWatch),
## answered once each by the layer (ImpactFx), and nothing exists with the flag off.

var _seen: Array[StringName] = []


func before_each() -> void:
	_seen.clear()
	ImpactFlag.mode = &"on"


func after_each() -> void:
	ImpactFlag.mode = &""


func _arena() -> CombatArena:
	var bus: EventBus = autofree(EventBus.new())
	var reg: RngRegistry = RngRegistry.new(3)
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), bus, reg.stream(&"combat"))
	arena.duel = Duel.make(true, false)
	return arena


func _defence(arena: CombatArena) -> BossDefence:
	var d: BossDefence = BossDefence.new(BossDefenceTable.shipped().rows[&"torque"], 7)
	arena.duel.brace = d.absorb
	return d


func _watch(arena: CombatArena) -> ClashWatch:
	var w: ClashWatch = ClashWatch.new(arena)
	w.bind()
	w.bind()  # twice: the second bind must not connect again
	@warning_ignore("return_value_discarded")
	w.clashed.connect(
		func(kind: StringName, _at: Vector2, _dir: Vector2) -> void: _seen.append(kind)
	)
	return w


func test_a_parry_without_an_earned_opening_is_plain() -> void:
	var arena: CombatArena = _arena()
	var w: ClashWatch = _watch(arena)
	arena.duel.parried.emit(Vector2(1.0, 0.0), Vector2.RIGHT)
	assert_eq(_seen, [ClashWatch.PARRY] as Array[StringName])
	assert_null(PerfectRead.defence(arena))
	assert_not_null(w)


func test_a_parry_that_earned_an_opening_is_perfect_once() -> void:
	var arena: CombatArena = _arena()
	var d: BossDefence = _defence(arena)
	var w: ClashWatch = _watch(arena)
	var foe: Fighter = arena.spawn_guard(Vector2(2.0, 0.0))
	foe.kind = Fighter.Kind.BOSS
	foe.brain_owned = true
	assert_eq(PerfectRead.defence(arena), d)
	assert_not_null(w)
	d.earned = 40
	arena.duel.stance.tally.parried.emit(foe)  # BossStance tells the tally first
	arena.duel.parried.emit(Vector2(1.0, 0.0), Vector2.RIGHT)
	arena.duel.stance.tally.broke.emit(foe)  # the opening, a tick later: not a second answer
	arena.duel.parried.emit(Vector2(1.0, 0.0), Vector2.RIGHT)  # a later, late parry
	assert_eq(_seen, [ClashWatch.PERFECT, ClashWatch.PARRY] as Array[StringName])


func test_an_opening_earned_without_a_parry_is_a_perfect_roll() -> void:
	var arena: CombatArena = _arena()
	var d: BossDefence = _defence(arena)
	var w: ClashWatch = _watch(arena)
	var foe: Fighter = arena.spawn_guard(Vector2(2.0, 0.0))
	arena.duel.stance.tally.broke.emit(foe)  # an ordinary stance break: its own, smaller answer
	assert_eq(_seen, [ClashWatch.BREAK_HUMAN] as Array[StringName])
	d.earned = 12
	arena.duel.stance.tally.broke.emit(foe)
	assert_eq(_seen[-1], ClashWatch.SLIP)
	assert_not_null(w)


func test_the_counter_strike_points_from_rivet_to_the_struck() -> void:
	var arena: CombatArena = _arena()
	var w: ClashWatch = _watch(arena)
	var foe: Fighter = arena.spawn_guard(Vector2(3.0, 0.0))
	foe.pos = arena.rivet.pos + Vector2(3.0, 0.0)
	var got: Array[Vector2] = []
	@warning_ignore("return_value_discarded")
	w.clashed.connect(func(_k: StringName, _at: Vector2, dir: Vector2) -> void: got.append(dir))
	foe.kind = Fighter.Kind.BOSS
	foe.brain_owned = true
	arena.duel.stance.tally.finished.emit(foe, foe.pos)
	assert_eq(_seen, [ClashWatch.RIPOSTE] as Array[StringName])
	assert_almost_eq(got[0].x, 1.0, 0.001)


func test_a_duel_made_after_the_watch_is_bound_late() -> void:
	var arena: CombatArena = _arena()
	arena.duel = null
	var w: ClashWatch = _watch(arena)
	arena.duel = Duel.make(true, false)  # BossDefence.enrol at the boss's mount
	w.bind()
	arena.duel.parried.emit(Vector2.ZERO, Vector2.RIGHT)
	assert_eq(_seen.size(), 1)


func test_the_layer_answers_with_a_burst_a_held_frame_and_the_cues() -> void:
	var arena: CombatArena = _arena()
	var d: BossDefence = _defence(arena)
	var clock: SimClock = SimClock.new()
	var host: Node2D = autofree(Node2D.new())
	ImpactFx.offer_cam(arena, FeelCam.attach(arena, clock))
	var fx: ImpactFx = ImpactFx.attach(host, arena, 48.0)
	var played: Array[StringName] = []
	ImpactSound.offer(arena, func(id: StringName, _at: Vector2, _t: int) -> void: played.append(id))
	fx.watch.bind()
	d.earned = 40
	arena.tick = 40
	arena.duel.parried.emit(Vector2(1.0, 0.0), Vector2.RIGHT)
	var row: ImpactTable.Row = fx.table.rows[ClashWatch.PERFECT]
	assert_eq(fx.bursts.size(), 1)
	assert_eq(fx.answered[ClashWatch.PERFECT], 1)
	assert_eq(fx.cam().kicks, 1)
	assert_almost_eq(clock.held(), row.stop_ticks * SimClock.TICK_DT, 1e-6, "the held frame")
	assert_eq(played, [row.cues[0]] as Array[StringName], "the low layer waits for the release")
	arena.tick = 55  # the counter lands inside the camera's stop cooldown: it still holds
	clock.hold(0.0)
	var boss: Fighter = Fighter.make(Fighter.Kind.BOSS, 900, Vector2(2.0, 0.0), 300.0)
	boss.brain_owned = true
	arena.duel.stance.tally.finished.emit(boss, boss.pos)
	assert_eq(fx.answered[ClashWatch.RIPOSTE], 1)
	assert_gt(clock.held(), 0.0)


func test_no_layer_and_no_cue_player_with_the_flag_off() -> void:
	ImpactFlag.mode = &"off"
	var arena: CombatArena = _arena()
	var host: Node2D = autofree(Node2D.new())
	assert_null(ImpactFx.attach(host, arena, 48.0))
	ImpactFx.ensure(host, arena, 48.0)
	ImpactFx.offer_cam(arena, FeelCam.attach(arena, null))
	assert_false(arena.has_meta(ImpactFx.CAM_KEY))
	ImpactSound.offer(arena, func(_id: StringName, _at: Vector2, _t: int) -> void: pass)
	assert_false(arena.has_meta(ImpactSound.KEY))
	assert_eq(host.get_child_count(), 0)


func test_reduced_motion_holds_nothing() -> void:
	var arena: CombatArena = _arena()
	var clock: SimClock = SimClock.new()
	var cam: FeelCam = FeelCam.attach(arena, clock)
	cam.reduced_motion = true
	ImpactFx.offer_cam(arena, cam)
	var host: Node2D = autofree(Node2D.new())
	var fx: ImpactFx = ImpactFx.attach(host, arena, 48.0)
	fx.land(ClashWatch.PERFECT, Vector2.ZERO, Vector2.RIGHT)
	assert_eq(clock.held(), 0.0)
	assert_eq(fx.bursts.size(), 1, "the burst still draws")


func test_ensure_mounts_one_layer_per_arena() -> void:
	var host: Node2D = add_child_autofree(Node2D.new())
	var arena: CombatArena = _arena()
	ImpactFx.ensure(host, arena, 48.0)
	ImpactFx.ensure(host, arena, 48.0)
	assert_eq(host.get_child_count(), 1)
	var first: Node = host.get_child(0)
	ImpactFx.ensure(host, _arena(), 48.0)  # a new fight: a new layer, the old one leaves
	assert_true(first.is_queued_for_deletion())
	assert_ne(host.get_node(NodePath(ImpactFx.NODE)), first)
