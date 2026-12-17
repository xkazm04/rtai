class_name MailSquadron
extends RefCounted
## Assign attack runs and replace lost aircraft. Promotion can happen on
## a fresh spawn, or an active wingman can take the lead on the next beat.

var _next := 106
var _orders: int


func advance(f: MailFlight) -> void:
	var deploy := f.tick >= MailChart.ACE_TIME and f.kills >= MailChart.QUOTA and not f.captain
	for enemy: MailInterceptor in f.squad:
		if deploy and enemy.down >= 62:
			enemy.respawn(f.p.z, true)
			f.captain = enemy
			f.ace_tick = f.tick
			deploy = false
		elif enemy.down >= enemy.FALL:
			enemy.respawn(f.p.z, false)
		enemy.advance(f.p, f.tick, f.speed)
	if f.cleared():
		return
	if deploy and f.tick % 60 == 0:
		for enemy: MailInterceptor in f.squad:
			if not enemy.down and not enemy.attacking and not enemy.pass_by:
				enemy.promote()
				f.captain = enemy
				f.ace_tick = f.tick
				break
	if f.tick >= _next:
		_order(f)


func _order(f: MailFlight) -> void:
	var start: int = MailChart.CALL[_orders % MailChart.CALL.size()]
	if f.captain and _orders % 2 == 0:
		start = f.captain.slot
	for i: int in f.squad.size():
		var jet := f.squad[(start + i) % f.squad.size()]
		if not jet.down and not jet.attacking and not jet.pass_by and not jet.break_turn:
			jet.prepare(f.p)
			_orders += 1
			_next = f.tick + MailChart.gap(f.tick)
			return
