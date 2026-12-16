class_name DuelPilot3D
extends RefCounted
## Human controls only. Use the same projected marks and timings that drive the HUD.


static func step(d: DuelState3D) -> void:
	var buttons: int = d.STRIKE if d.tick > d.INTRO + 72 else 0
	if _first_wave(d):
		buttons = 0
	var eta: int = d.eta()
	var stick: Vector2 = _steer(d)
	if d.approach == 8:
		buttons |= d.GUARD
	elif d.tick < d.INTRO:
		buttons = 0
	elif DuelThreat3D.can_jump(d.move.id) and eta == 12:
		buttons |= d.JUMP
	elif DuelThreat3D.can_guard(d.move.id) and eta == 7:
		buttons |= d.GUARD
	elif _evade(d, eta):
		buttons = d.DODGE
		stick = _escape(d)
	elif d.charge == 100 and (eta < 0 or eta > 28 or d.air):
		if d.phase == 2 and d.distance() < 4 and d.air == 0:
			buttons |= d.JUMP
		elif d.air == 0 or d.air <= d.AIR_TIME - 14:
			buttons |= d.OHM
	d.step(stick, buttons)


static func _evade(d: DuelState3D, eta: int) -> bool:
	if eta <= 0 or eta > 4 or d.air or d.dodge:
		return false
	if d.move.id == &"rush" or d.move.id == &"drop":
		return false
	return true


static func _escape(d: DuelState3D) -> Vector2:
	if d.move.id == &"sort":
		return d.player.direction_to(d.boss)
	var side: Vector2 = d.pattern.right()
	if (d.player + side * 4.).length() > d.score.radius:
		side *= -1.
	return side


## Bait the first charge by opening a gap on landing from the wave.
static func _first_wave(d: DuelState3D) -> bool:
	return d.move.id == &"pulse" and d.tick < d.INTRO + 145


static func _steer(d: DuelState3D) -> Vector2:
	if d.tick < d.INTRO + 72:
		return Vector2.ZERO
	var aim: Vector2 = d.player.direction_to(d.boss)
	if _first_wave(d) and d.left <= -47:
		return -aim
	if d.move.id == &"rush" and not d.broken and d.tick < d.INTRO + 256:
		return Vector2.ZERO if d.left > 0 else aim * .34
	if d.move.id == &"vent" and d.left < 36 and d.left > -38:
		var relative: Vector2 = d.player - d.pattern.origin
		var axis: Vector2 = d.pattern.right()
		var lateral: float = relative.dot(axis)
		var flank: Vector2 = axis * (3. if lateral >= 0. else -3.)
		return (d.boss + flank - d.player).limit_length()
	if d.distance() > 2.8:
		return aim
	return Vector2.ZERO
