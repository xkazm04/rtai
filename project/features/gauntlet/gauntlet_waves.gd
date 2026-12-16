class_name GauntletWaves
extends ArenaHook
## Street streaming runs first. Overlapping waves share the block and squad until it is clear.

signal pick_offered(ids: Array[StringName])

var done: bool = false
var encounter: StringName = &"gauntlet"  # CL-08 wave_started id, &"survival" in SurvivalWaves
var draw: GauntletDraw
var manual_picks: bool = false
var pending: Array[StringName] = []
var owed_total: int = 0
var owed_index: int = 0
var owed_remaining: int:
	get:
		return owed_total - owed_index + int(not pending.is_empty())
var spend: RestSpend = RestSpend.new()  # wk 02 CL-10
## --gauntlet-boss: the real boss wave (null in survival or with the flag off).
var bosses: GauntletBoss = null
var _run: GauntletRun
var _bonuses: GauntletBonusApply
var _street: GauntletStreet
var _picker: GauntletPilot
var _composer: GauntletComposer
var _limit: int
var _block: int = 0
var _pick_wave: int
var _next_wave_tick: int
var _live: Array[GauntletLiveWave] = []
var _counter: Dictionary = BossCounter.config()  # wk 02 CL-07; {} when off
var _rng: RngRegistry


static func attach(
	session: GauntletSession,
	run: GauntletRun,
	picker: GauntletPilot,
	limit: int,
	w: GauntletWaves = null
) -> GauntletWaves:
	if w == null:
		w = GauntletWaves.new()
	w._run = run
	w._bonuses = session.bonuses
	w._street = session.street
	w._picker = picker
	w._limit = limit
	if RunPurse.on() and run.purse == null:  # wk 02 CL-09
		run.purse = RunPurse.shipped(Overclock.of(session.stage.arena))
	session.stage.hooks.append(w)
	w.setup(session.stage, session.world.context())
	return w


func setup(stage: ArenaStage, ctx: WorldContext) -> void:
	if _composer == null:
		_composer = GauntletComposer.shipped(ctx.rng)
	_rng = ctx.rng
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


func _clear_block() -> void:
	owed_total = 0
	owed_index = 0
	_next_offer()
	while not manual_picks and not pending.is_empty():
		RestSpend.auto(self, _picker, _run.purse)
		if not choose(_picker.pick(pending)):
			Log.error("gauntlet", "bot could not take its offered upgrade")
			break


func pick_wave() -> int:
	return _pick_wave


## wk 02 CL-04: this session's composer, read only (BossIntel previews the next boss from it).
func composer() -> GauntletComposer:
	return _composer


## wk 02 CL-10: the run's scrap (null with --purse off).
func purse() -> RunPurse:
	return _run.purse


## wk 02 CL-06: the wave Rivet fights next (run.wave + 1), for the pick screen's boss intel.
func next_wave() -> int:
	return _run.wave + 1


func _next_offer() -> void:
	var held: Array[StringName] = _bonuses.owned()
	while _pick_wave < _run.wave:
		_pick_wave += 1
		var reserve: Dictionary = BossCounter.reserve(
			_counter, _composer, _run.wave + 1, _pick_wave
		)
		pending = draw.offer(_pick_wave, _run.picks, held, reserve)
		spend.new_offer()
		if not pending.is_empty():
			owed_total = owed_index + draw.offer_count(_pick_wave, _run.wave, _run.picks, held)
			owed_index += 1
			if manual_picks:
				pick_offered.emit(pending)
			return
	done = _at_limit()


func choose(index: int) -> bool:
	if index < 0 or index >= pending.size():
		return false
	var id: StringName = pending[index]
	if not _bonuses.apply(draw.rows[id]):
		return false
	var hand: Array[StringName] = pending
	pending = draw.take(pending, id, _run.picks, pick_wave(), _bonuses.mastery_free())
	pending = spend.after_take(hand, id, pending, _run.picks, _run.purse)
	if pending.is_empty():
		_next_offer()
	elif manual_picks:
		pick_offered.emit(pending)
	return true


## wk 02 CL-10: spend scrap on a new hand for this offer (same draw and counter reserve).
func reroll() -> bool:
	if pending.is_empty() or not spend.charge_reroll(_run.purse):
		return false
	var reserve: Dictionary = BossCounter.reserve(_counter, _composer, _run.wave + 1, _pick_wave)
	pending = draw.offer(_pick_wave, _run.picks, _bonuses.owned(), reserve)
	if manual_picks:
		pick_offered.emit(pending)
	return true


## wk 02 CL-10: spend scrap so this hand stays open for a second card.
func buy_extra() -> bool:
	return not pending.is_empty() and spend.charge_extra(_run.purse, pending.size())


func _at_limit() -> bool:
	return _limit > 0 and _run.wave >= _limit


func _contact(victim: Fighter, counter: StringName) -> void:
	for wave: GauntletLiveWave in _live:
		wave.contact(victim, counter)


func _wounded(victim: Fighter, _weapon: StringName) -> void:
	_contact(victim, &"hits")
