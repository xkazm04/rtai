class_name SurvivalWaves
extends GauntletWaves
## A cleared field offers cards and a bounded repair break. Timeouts still stack immediately.

var _ring: SurvivalRing
var _spacing: int
var _max_alive: int
var _early_ticks: int
var _late_ticks: int
var _late_from: int
var _bounds: Rect2
var _rest_min: int
var _rest_max: int
var _rest_left: int = 0


func _init(yard: SurvivalYard, breather: bool = true) -> void:
	encounter = &"survival"  # wk 02 CL-08
	var layout: DataTable = yard.layout
	_ring = yard.ring
	_bounds = yard.interior
	if breather:
		_rest_max = CombatTuning.ticks(layout.num(layout.raw, "breather_max_s"))
		_rest_min = mini(_rest_max, CombatTuning.ticks(layout.num(layout.raw, "breather_min_s")))
	_spacing = layout.integer(layout.raw, "spawn_spacing_ticks")
	_early_ticks = layout.integer(layout.raw, "wave_timeout_s") * SimClock.TICK_RATE
	_late_ticks = layout.integer(layout.raw, "wave_timeout_late_s") * SimClock.TICK_RATE
	_late_from = layout.integer(layout.raw, "wave_timeout_late_from")
	_max_alive = yard.rules.integer(yard.rules.raw, "max_alive")
	var roster: DataTable = DataTable.open(EnemyRoster.TABLE, EnemyRoster.SCHEMA)
	_composer = GauntletComposer.new(
		yard.world.context().rng, yard.rules, roster.array(roster.raw, "archetypes")
	)


func setup(stage: ArenaStage, ctx: WorldContext) -> void:
	var look: bool = LaunchArgs.on(SurvivalCamera.FLAG)  # n45 survival-look
	if look and walk_in != null:
		walk_in = SurvivalWalkIn.new(_bounds)
	super.setup(stage, ctx)
	if look:
		draw = SurvivalDraw.new(ctx.rng)


func step(stage: ArenaStage, tick: int) -> void:
	var rivet: Fighter = stage.arena.rivet
	var inside: Rect2 = _bounds.grow(-rivet.radius_m)
	rivet.pos = rivet.pos.clamp(inside.position, inside.end)
	super.step(stage, tick)


func _between(stage: ArenaStage, tick: int) -> void:
	var combat: GauntletCombat = stage.arena as GauntletCombat
	if combat.wave_live:
		combat.wave_live = false
		_clear_block()
		_rest_left = 0 if done else _rest_max
		return
	if resting():
		var hurt: bool = combat.rivet.hp < combat.rivet.max_hp and combat.can_repair()
		if _rest_max - _rest_left < _rest_min or hurt:
			_rest_left -= 1
			return
		_rest_left = 0
	combat.retire_wave()
	for i: int in range(combat.hostiles.size() - 1, -1, -1):
		if combat.squad_ai.owns(combat.hostiles[i]) and not combat.hostiles[i].alive():
			combat.hostiles.remove_at(i)
	combat.squad_ai.clear_wave()
	_pick_wave = _run.wave
	_schedule(stage, tick)


func write_state(out: StreamPeerBuffer) -> void:
	super.write_state(out)
	out.put_32(_rest_left)


func resting() -> bool:
	return _rest_left > 0 and not done and pending.is_empty()


## Foes of the waves on the field who still stand or have yet to come.
func foes_left() -> int:
	var count: int = 0
	for wave: GauntletLiveWave in _live:
		count += wave.remaining()
		for foe: Fighter in wave.members:
			count += int(foe.alive())
	return count


func _capacity() -> int:
	return _max_alive


func _duration() -> int:
	if _run.wave_timeout_s > 0:
		return _run.wave_timeout_s * SimClock.TICK_RATE
	return _early_ticks if _run.wave < _late_from else _late_ticks


func _make_wave(roster: Array[StringName], slots: int) -> GauntletLiveWave:
	var wave: GauntletLiveWave = GauntletLiveWave.new(roster, mini(slots, 1))
	wave.spawn_point = _ring.for_roster(roster.size())
	wave.spacing_ticks = _spacing
	return wave
