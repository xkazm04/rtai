class_name MindWatch
extends ArenaHook
## Judges each blow of the boss from outside his model: [tick, row, bet, answer, side, got
## through (hit or block), hit clean, parried]. Reads only, after BossHook's step.

var boss: BossHook = null
var lines: Array[Array] = []
var _x: BossExchange = null


func step(stage: ArenaStage, _tick: int) -> void:
	var f: BossFight = boss.fight
	if f == null or f.brain == null:
		return
	var live: bool = f.state in [BossFight.State.WINDUP, BossFight.State.ACTIVE]
	if live and (_x == null or (f.state == BossFight.State.WINDUP and f.t == 0)):
		_x = BossExchange.open(f)
	if _x == null:
		return
	if live:
		_x.watch(f, stage.arena.rivet.pos, stage.arena.rivet.radius_m)
		return
	_x.close(f)
	if _x.counts():
		lines.append(
			[
				f.now(),
				_x.row.id,
				_bet(f),
				_x.answer(),
				_x.side(),
				_x.landed or _x.blocked,
				_x.landed,
				_x.parried
			]
		)
	_x = null


func _bet(f: BossFight) -> StringName:
	return f.brain.mind.bet.kind if f.brain.mind != null else &""


func write_state(_out: StreamPeerBuffer) -> void:
	pass
