class_name BossBotRiposte
extends RefCounted
## Roll through a blow the duellist read, staying close enough to turn and answer.
## Only the main boss has a defence row. An add gets the original sidestep.


static func wants(f: BossFight, style: BossBotStyle) -> bool:
	return style != null and style.duel != null and f.brain != null and f.brain.defence != null


static func roll(f: BossFight, me: Fighter) -> Vector2:
	if BossBotDuel.eta(f, me.pos, me.radius_m) >= f.brain.defence.row.dodge_ticks:
		return Vector2.ZERO
	var toward: Vector2 = me.pos.direction_to(f.body.pos)
	return toward if toward != Vector2.ZERO else -f.aim
