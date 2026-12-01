extends GutTest

var host: ArenaRobotRigs
var clock: RobotDeathDecay
var previous: ViewMode


func before_each() -> void:
	previous = ViewMode.shared()
	ViewMode.select("tilt70")
	LaunchArgs.parse(["--robot-wrecks=on"])
	host = add_child_autofree(ArenaRobotRigs.new())
	host.rigs = autofree(CharacterRigs.new())
	host.rigs.add_child(host.rigs.rest)
	host.rigs.add_child(host.rigs.pool())
	host.arena = CombatArena.new(
		CombatTuning.shipped(), Events, RngRegistry.new(5).stream(&"combat")
	)
	host.pipe = DeathPipe.make(ReactTable.shipped())
	clock = RobotDeathDecay.new()
	clock.local = true
	clock.decay = CorpseDecay.shipped()
	host.deaths.clock = clock
	host._bind_deaths()


func after_each() -> void:
	ViewMode._shared = previous
	LaunchArgs.parse()


func _spawn(kind: StringName) -> Fighter:
	var h: Fighter = Fighter.make(
		Fighter.Kind.GUARD, host.arena.hostiles.size() + 1, Vector2(3, 5), 10
	)
	h.machine = true
	h.archetype = kind
	h.facing = Vector2.LEFT
	host.arena.hostiles.append(h)
	host._process(0.0)
	return h


func _kill(h: Fighter, weapon: StringName) -> void:
	h.hp = 0.0
	h.hurt_tick = host.arena.tick
	h.hurt_dir = Vector2.LEFT
	host.arena.kill_landed.emit(h, weapon, Vector2.LEFT, h.pos, &"shot")
	host._process(0.0)


func _at(tick: int) -> void:
	host.arena.tick = tick
	host._process(0.0)


func test_wreck_lingers_after_street_clear_then_inks_and_sinks_on_human_ticks() -> void:
	var h: Fighter = _spawn(&"war_machine")
	_kill(h, &"rocket_launcher")
	var fx: RobotDeathFx = host.deaths.fx_of(h.id)
	assert_true(fx is RobotDeathBurst)
	host.arena.hostiles.clear()
	_at(360)
	assert_same(host.deaths.fx_of(h.id), fx)
	assert_eq(fx.scale, Vector2.ONE)
	assert_eq(fx.modulate, Color.WHITE)
	_at(378)
	assert_eq(fx.modulate, Color.WHITE.lerp(ArtIds.INK, 0.5))
	_at(396)
	assert_true(fx.modulate.is_equal_approx(ArtIds.INK))
	assert_almost_eq(fx.scale.x, 0.699414, 0.00001)
	assert_eq(fx.position, h.pos * SimConst.PX_PER_M)
	_at(431)
	assert_almost_eq(fx.scale.x, 0.050849, 0.00002)
	_at(432)
	assert_null(host.deaths.fx_of(h.id))
	assert_null(host.rig_for(h.id))
	assert_true(fx.is_queued_for_deletion())


func test_fallback_power_down_card_fades_once_and_revives_in_full_colour() -> void:
	var h: Fighter = _spawn(&"robot_gunner")
	_kill(h, &"untyped")
	var rig: CutRig = host.rig_for(h.id)
	var card: Sprite2D = RobotDeaths.card_of(rig)
	var base: Vector2 = card.scale
	_at(396)
	_at(396)
	assert_almost_eq(card.scale.x / base.x, 0.699414, 0.00001)
	assert_true(card.modulate.is_equal_approx(ArtIds.INK))
	_at(432)
	assert_false(card.visible)
	h.hp = 10.0
	_at(433)
	assert_true(card.visible)
	assert_eq(card.modulate, Color.WHITE)
	assert_false(clock.decay.bodies.has(h.id))


func test_hook_ledger_is_read_only_even_if_render_clock_runs_ahead() -> void:
	var stage: ArenaStage = ArenaStage.new(ArenaPlan.new(), ArenaStations.new())
	var hook: CorpseDecayHook = CorpseDecayHook.new()
	hook.decay = CorpseDecay.shipped()
	stage.hooks.append(hook)
	var shared: RobotDeathDecay = RobotDeathDecay.for_stage(stage)
	assert_same(shared.decay, hook.decay)
	shared.book(7, 0)
	assert_false(hook.decay.bodies.has(7))
	hook.decay.add(7, 0)
	hook.decay.step(396)
	shared.step(800)
	shared.revive(7)
	assert_eq(hook.decay.bodies.fade_k(7), 0.5)
	hook.on = false
	assert_null(RobotDeathDecay.for_stage(stage))
	stage.hooks.clear()
	assert_true(RobotDeathDecay.for_stage(stage).local)
	LaunchArgs.parse(["--robot-wrecks=off"])
	assert_null(RobotDeathDecay.for_stage(stage))


func test_a_view_opened_after_a_death_keeps_the_original_linger() -> void:
	var h: Fighter = _spawn(&"robot_gunner")
	h.hp = 0.0
	h.hurt_tick = 40
	_at(436)
	assert_eq(clock.decay.bodies.fade_k(h.id), 0.5)
	_at(472)
	assert_false(RobotDeaths.card_of(host.rig_for(h.id), false).visible)


func test_early_fade_and_shutdown_holder_use_the_same_ledger() -> void:
	var holder: Node2D = autofree(Node2D.new())
	for id: int in 13:
		clock.book(id, 0)
	clock.step(0)
	assert_true(clock.tint_shutdown(holder, 0, 18))
	assert_eq(holder.modulate, Color.WHITE.lerp(ArtIds.INK, 0.5))
	assert_true(clock.tint_shutdown(holder, 0, 36))
	assert_true(holder.modulate.is_equal_approx(ArtIds.INK))
	assert_eq(clock.decay.bodies.fade_k(1), 0.0)
	assert_false(clock.tint_shutdown(holder, 0, 72))
	clock.revive(1)
	assert_false(clock.decay.bodies.has(1))


func test_electric_signature_fades_its_real_chassis_and_releases_it() -> void:
	var h: Fighter = _spawn(&"robot_gunner")
	var view: KillView = autofree(KillView.new())
	var table: SignatureKillTable = SignatureKillTable.load_table()
	var kills: SignatureKills = SignatureKills.new(table, RngRegistry.new(11).stream(&"kills"))
	var stage: ArenaStage = ArenaStage.new(ArenaPlan.new(), ArenaStations.new())
	var hook: BrutalityHook = BrutalityHook.new()
	stage.hooks.append(hook)
	clock = RobotDeathDecay.for_stage(stage)
	hook.view = view
	clock.step(0)
	assert_same(view.wreck_clock, clock)
	view.bind(kills)  # a shutdown can arrive before a rig exists
	var event: KillEvent = KillEvent.of_fighter(h, Vector2.LEFT, &"electro_baton")
	event.shutdown = true
	assert_true(kills.on_kill(event))
	clock.book(h.id, 0)
	var serial: int = kills.consumed[h.id]
	var body: Node2D = view._groups[serial][SignatureKill.BODY]
	assert_true(body is RobotShutdownFx)
	kills.tick = 396
	view._process(0.0)
	assert_almost_eq(view.body_sink(serial), 0.699414, 0.00001)
	assert_true(view._holders[serial].modulate.is_equal_approx(ArtIds.INK))
	kills.tick = 432
	view._process(0.0)
	assert_true(body.is_queued_for_deletion())
	assert_false(view._holders.has(serial))
	await get_tree().process_frame


func test_all_type_wrecks_follow_the_same_fade_root() -> void:
	for type: StringName in RobotDeathType.kinds():
		var h: Fighter = _spawn(&"war_machine")
		var rig: CutRig = host.rig_for(h.id)
		h.hp = 0.0
		clock.book(h.id, 0)
		var fx: RobotDeathFx = host.deaths.play(h, rig, RobotDeathType.kinds()[type], Vector2.LEFT)
		host.arena.tick = 396
		host.deaths.sweep(host.gone)
		assert_true(fx.modulate.is_equal_approx(ArtIds.INK), type)
		assert_almost_eq(fx.scale.x, 0.699414, 0.00001, type)
		host.arena.tick = 0


func test_comparison_keeps_an_untyped_card_after_the_street_clear() -> void:
	host.deaths.clock = null
	var h: Fighter = _spawn(&"robot_gunner")
	_kill(h, &"untyped")
	var card: Sprite2D = RobotDeaths.card_of(host.rig_for(h.id))
	host.arena.hostiles.clear()
	_at(440)
	assert_true(card.visible)
	assert_eq(card.modulate, Color.WHITE)
