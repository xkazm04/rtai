class_name KrumpHook
extends ArenaHook
## Krump in the arena beyond the boss hook (station file krump.json, stepped after it): each tick
## KrumpShield turns back the rounds of Rivet's that would meet the raised shield in their next
## tick of flight, and KrumpEcho lands the backhand's second beat. Live only when the boss on
## the floor is Krump; otherwise it does nothing.

var _fight: BossFight = null
var _moves: KrumpMoves = null
var _looked: bool = false
var _rivet: Fighter = null
## Returned rounds that hit Rivet, and the hp they took (telemetry).
var _hits: int = 0
var _hp: float = 0.0
## The hp the backhand's second beat took (telemetry).
var _echo_hp: float = 0.0


func step(stage: ArenaStage, _tick: int) -> void:
	if not _looked:
		_looked = true
		_find(stage)
	if _moves == null:
		return
	var vel: Vector2 = _fight.brain.seen.vel if _fight.brain != null else Vector2.ZERO
	@warning_ignore("return_value_discarded")
	_moves.shield.step(stage.arena, _fight, _moves.ejected, vel)
	_echo_hp += _moves.echo.step(stage.arena, _fight)


func telemetry() -> Dictionary:
	if _moves == null:
		return {}
	return {
		"reflected": _moves.shield.reflected,
		"reflected_hits": _hits,
		"reflected_hp": _hp,
		"echo_hp": _echo_hp,
	}


func _on_damaged(
	victim: Fighter, amount: float, weapon: StringName, _at: Vector2, _k: float
) -> void:
	if victim == _rivet and weapon == KrumpShield.ROUND:
		_hits += 1
		_hp += amount


func _find(stage: ArenaStage) -> void:
	for h: ArenaHook in stage.hooks:
		var boss: BossHook = h as BossHook
		if boss != null and boss.fight != null and boss.fight.moves is KrumpMoves:
			_fight = boss.fight
			_moves = boss.fight.moves as KrumpMoves
			_rivet = stage.arena.rivet
			var err: Error = stage.arena.damaged.connect(_on_damaged)
			assert(err == OK)
