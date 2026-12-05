class_name KrumpHook
extends ArenaHook
## Krump's medal shield in the arena (station `boss_krump`, after the boss hook's): each tick it
## lets KrumpShield turn back the rounds of Rivet's that would meet the raised shield in their
## next tick of flight. Live only when the boss on the floor is Krump; otherwise it does nothing.

var _fight: BossFight = null
var _moves: KrumpMoves = null
var _looked: bool = false


func step(stage: ArenaStage, _tick: int) -> void:
	if not _looked:
		_looked = true
		_find(stage)
	if _moves == null:
		return
	var vel: Vector2 = _fight.brain.seen.vel if _fight.brain != null else Vector2.ZERO
	@warning_ignore("return_value_discarded")
	_moves.shield.step(stage.arena, _fight, _moves.ejected, vel)


func _find(stage: ArenaStage) -> void:
	for h: ArenaHook in stage.hooks:
		var boss: BossHook = h as BossHook
		if boss != null and boss.fight != null and boss.fight.moves is KrumpMoves:
			_fight = boss.fight
			_moves = boss.fight.moves as KrumpMoves
