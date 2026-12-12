class_name BossBotPress
extends RefCounted
## Always close and cut. Same cadence and spacing as the duellist, fire held on the way in.
## No attack state, guard, roll or hazard reader. Only scenery can turn this walk aside.


static func sample(
	me: Fighter, boss: Fighter, actions: PlayerActions, tick: int, walls: ArenaWalls = null
) -> TickInput:
	var to: Vector2 = boss.pos - me.pos
	var aim: Vector2 = to.normalized() if to.length() > 0.01 else Vector2.RIGHT
	var gap: float = to.length() - boss.radius_m
	var band: float = gap - me.radius_m - BossBotDuel.SKIN_M
	var across: Vector2 = aim.orthogonal()
	var move: Vector2 = aim * clampf(band, -1.0, 1.0) + across * BossBotDuel.STRAFE
	if walls != null and walls.blocks(me.pos, boss.pos):
		move = BossBot.sidestep(walls, me.pos, across) + aim * 0.25
	var stick: Vector2 = move.limit_length(1.0) * TickInput.AXIS_MAX
	var buttons: int = actions.draw_sidearm(tick) | PlayerCommand.pack_aim(aim, actions)
	if gap <= BossBotDuel.SWING_M or is_equal_approx(gap, BossBotDuel.SWING_M):
		if tick % BossBotDuel.SWING_EVERY == 0:
			buttons |= 1 << actions.bit(&"melee")
	else:
		buttons |= 1 << actions.bit(&"fire")
	return TickInput.new(buttons, roundi(stick.x), roundi(stick.y))
