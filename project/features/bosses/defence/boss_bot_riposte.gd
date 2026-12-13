class_name BossBotRiposte
extends RefCounted
## Roll through a blow the duellist read, staying close enough to turn and answer.
## Only the main boss has a defence row. An add gets the original sidestep.


static func wants(f: BossFight, style: BossBotStyle) -> bool:
	if style == null or style.duel == null or f.brain == null or f.brain.defence == null:
		return false
	return not BossDefenceOwn.answers(f.brain.defence)  # n39 unify: no opening to roll for


static func roll(f: BossFight, me: Fighter) -> Vector2:
	if BossBotDuel.eta(f, me.pos, me.radius_m) >= f.brain.defence.row.dodge_ticks:
		return Vector2.ZERO
	var toward: Vector2 = me.pos.direction_to(f.body.pos)
	return toward if toward != Vector2.ZERO else -f.aim
