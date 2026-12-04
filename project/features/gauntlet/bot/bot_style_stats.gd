class_name BotStyleStats
extends ArenaHook
## wk 04 AI-11: the play style's signature, one `style` block per wave row (never added for
## brawl, so a brawl run's result is unchanged): BotStyle counts its steered ticks, target
## distances and camp ticks near cover; this hook opens the row each wave and counts hostile
## kills, and of those the ones a Rivet melee weapon landed (the claw or a melee table weapon).

var _run: GauntletRun
var _style: BotStyle
var _wave: int = 0
var _melee: Dictionary[StringName, bool] = {PlayerMelee.WEAPON: true}
var _arena: CombatArena = null


func _init(run: GauntletRun, style: BotStyle) -> void:
	_run = run
	_style = style
	for weapon: StringName in MeleeTable.weapon_ids():
		_melee[weapon] = true


func step(stage: ArenaStage, _tick: int) -> void:
	if _arena == null:
		_arena = stage.arena
		@warning_ignore("return_value_discarded")
		_arena.kill_landed.connect(_on_kill)
	if DuelParry.on(_arena) and not _style.wave_stats.is_empty():
		_style.wave_stats["stance"] = _arena.duel.stance.tally.row()  # the run so far
	if _run.waves.is_empty() or _wave == _run.wave:
		return
	_wave = _run.wave
	_run.waves[-1]["style"] = _style.begin_wave()


func _on_kill(
	victim: Fighter, weapon: StringName, _dir: Vector2, _at: Vector2, _kind: StringName
) -> void:
	if _style.wave_stats.is_empty() or not _arena.hostiles.has(victim):
		return
	_style.wave_stats.kills += 1
	if _melee.has(weapon):
		_style.wave_stats.melee_kills += 1
