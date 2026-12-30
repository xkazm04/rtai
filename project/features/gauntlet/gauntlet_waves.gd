class_name GauntletWaves
extends GauntletOffers
## Street streaming runs first. Overlapping waves share the block and squad until it is clear.

var encounter: StringName = &"gauntlet"  # CL-08 wave_started id, &"survival" in SurvivalWaves
## --gauntlet-boss: the real boss wave (null in survival or with the flag off).
var bosses: GauntletBoss = null
## n45 --walk-in-n45: arrivals come from outside the picture (null = off).
var walk_in: SquadWalkIn = SquadWalkIn.shipped()
var _street: GauntletStreet
var _block: int = 0
var _next_wave_tick: int
var _live: Array[GauntletLiveWave] = []
var _rng: RngRegistry


static func attach(
	session: GauntletSession,
	run: GauntletRun,
	picker: GauntletPilot,
	limit: int,
	w: GauntletWaves = null
) -> GauntletWaves:
	if w == null:
		w = RouteWaves.shipped()
	w._run = run
	w._bonuses = session.bonuses
	w._street = session.street
	w._picker = picker
	w._limit = limit
	if RunPurse.on() and run.purse == null:  # wk 02 CL-09
		run.purse = RunPurse.shipped(Overclock.of(session.stage.arena))
	w.bind_choices(session.world.loop().choices)
	session.stage.hooks.append(w)
	w.setup(session.stage, session.world.context())
	return w


func setup(stage: ArenaStage, ctx: WorldContext) -> void:
	if _composer == null:
		_composer = GauntletComposer.shipped(ctx.rng)
	_rng = ctx.rng
	if walk_in != null:
		choices.register(SquadWalkIn.CHOICE, walk_in.set_picture)
	if encounter == &"gauntlet" and GauntletBoss.on():
		bosses = GauntletBoss.new()
		_composer.boss_rotation = GauntletBoss.rotation()
	draw = GauntletDraw.new(ctx.rng)
	@warning_ignore("return_value_discarded")
	stage.arena.wounded.connect(_wounded)
	@warning_ignore("return_value_discarded")
	stage.arena.kill_landed.connect(_wounded.unbind(3))
	@warning_ignore("return_value_discarded")
	(stage.arena as GauntletCombat).rivet_contact.connect(_contact)


func step(stage: ArenaStage, tick: int) -> void:
	if done or not pending.is_empty():
		return
	var dead: bool = not stage.arena.rivet.alive()
	if dead:
		_run.alive = false
		var newest: GauntletLiveWave = _newest_started()
		_run.death_wave = _run.wave if newest == null else newest.row["n"]
		done = true
	for i: int in range(_live.size() - 1, -1, -1):
		var wave: GauntletLiveWave = _live[i]
		if wave.start_tick < 0:
			continue
		wave.stats.sample(stage)
		var cleared: bool = wave.cleared()
		if cleared or dead:
			wave.finish(stage, _picker, tick, cleared)
			if cleared and _run.purse != null:
				@warning_ignore("return_value_discarded")
				_run.purse.credit(wave.row, wave.kinds(), _composer.scoring_tiers())
			_live.remove_at(i)
	if dead:
		return
	if _live.is_empty():
		_between(stage, tick)
		return
	_fill(stage, tick)
	if seconds_left(tick) == 0.0:
		_live[-1].row["timed_out"] = true
		_schedule(stage, tick)


func _between(stage: ArenaStage, tick: int) -> void:
	if is_finite(_street.forward_limit):
		(stage.arena as GauntletCombat).wave_live = false
		_street.forward_limit = INF
		_clear_block()
	elif _street.index > _block:
		_block = _street.index
		_pick_wave = _run.wave
		_street.hold_block(stage.arena)
		_schedule(stage, tick)


func live_wave_count() -> int:
	return _live.size() - int(not _live.is_empty() and _live[-1].start_tick < 0)


func _newest_started() -> GauntletLiveWave:
	var count: int = live_wave_count()
	return _live[count - 1] if count > 0 else null


func wave_seconds(tick: int) -> float:
	var wave: GauntletLiveWave = _newest_started()
	if wave != null:
		return wave.seconds(tick)
	return _run.waves[-1].get("seconds", 0.0) if not _run.waves.is_empty() else 0.0


func seconds_left(tick: int) -> float:
	if _live.is_empty() or _live[-1].start_tick < 0 or _at_limit() or _next_wave_tick < 0:
		return -1.0
	return maxi(0, _next_wave_tick - tick) * SimClock.TICK_DT


func _slots(arena: CombatArena) -> int:
	var slots: int = _capacity()
	for foe: Fighter in arena.hostiles:
		slots -= int(foe.alive())
	return maxi(0, slots)


func _capacity() -> int:
	return _street.max_alive


func _duration() -> int:
	return _street.wave_timeout_ticks(_run.wave)


func _make_wave(roster: Array[StringName], slots: int) -> GauntletLiveWave:
	var wave: GauntletLiveWave = GauntletLiveWave.new(roster, slots)
	wave.bosses = bosses
	wave.rng = _rng
	return wave


func _schedule(stage: ArenaStage, tick: int) -> void:
	var roster: Array[StringName] = _composer.compose(_run.wave + 1)
	(stage.arena as GauntletCombat).note_roster(encounter, roster)
	_live.append(_make_wave(roster, _slots(stage.arena)))
	_fill(stage, tick)


func _fill(stage: ArenaStage, tick: int) -> void:
	var slots: int = -1
	for wave: GauntletLiveWave in _live:
		if wave.remaining() == 0:
			continue
		if slots < 0:
			slots = _slots(stage.arena)
		if slots == 0:
			break
		var starting: bool = wave.start_tick < 0
		var block: GauntletSegment = _street.current() if _street != null else null
		wave.walk_in = walk_in
		if walk_in != null and _street != null:
			walk_in.far_x = _street.window[-1].end_x()
			if starting:
				walk_in.berths.begin(wave.kinds(), stage.arena.squad_ai.pit.roster)
		slots -= wave.spawn(stage, block, slots, tick, _run)
		SquadEntry.flank(wave, stage.arena)  # n39 --squad-tactics: some come up behind him
		if starting:
			(stage.arena as GauntletCombat).wave_live = true
			# Keep this deadline if a younger roster falls before an older survivor.
			var duration: int = _duration()
			_next_wave_tick = tick + duration if duration > 0 else -1
			stage.arena.announce_wave(encounter, _run.wave)
			Log.info(
				"gauntlet",
				"wave %d tick %d block %d, %d alive" % [_run.wave, tick, _block, live_wave_count()]
			)


func write_state(out: StreamPeerBuffer) -> void:
	GauntletWavesState.write(out, self, _run, _live, _next_wave_tick)


func _contact(victim: Fighter, counter: StringName) -> void:
	for wave: GauntletLiveWave in _live:
		wave.contact(victim, counter)


func _wounded(victim: Fighter, _weapon: StringName) -> void:
	_contact(victim, &"hits")
