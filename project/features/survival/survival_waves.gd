class_name SurvivalWaves
extends GauntletWaves
## A clear yard opens the shared pick flow. The following tick can begin another roster
## without moving Rivet. A timeout uses the inherited overlap and live-cap rules.

var _ring: SurvivalRing
var _spacing: int
var _max_alive: int
var _early_ticks: int
var _late_ticks: int
var _late_from: int
var _bounds: Rect2


func _init(yard: SurvivalYard) -> void:
	var layout: DataTable = yard.layout
	_ring = yard.ring
	_bounds = yard.interior
	_spacing = layout.integer(layout.raw, "spawn_spacing_ticks")
	_early_ticks = layout.integer(layout.raw, "wave_timeout_s") * SimClock.TICK_RATE
	_late_ticks = layout.integer(layout.raw, "wave_timeout_late_s") * SimClock.TICK_RATE
	_late_from = layout.integer(layout.raw, "wave_timeout_late_from")
	_max_alive = yard.rules.integer(yard.rules.raw, "max_alive")
	var roster: DataTable = DataTable.open(EnemyRoster.TABLE, EnemyRoster.SCHEMA)
	_composer = GauntletComposer.new(
		yard.world.context().rng, yard.rules, roster.array(roster.raw, "archetypes")
	)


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
		return
	combat.retire_wave()
	for i: int in range(combat.hostiles.size() - 1, -1, -1):
		if combat.squad_ai.owns(combat.hostiles[i]) and not combat.hostiles[i].alive():
			combat.hostiles.remove_at(i)
	combat.squad_ai.clear_wave()
	_pick_wave = _run.wave
	_schedule(stage, tick)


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
