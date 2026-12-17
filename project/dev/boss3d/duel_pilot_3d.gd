class_name DuelPilot3D
extends RefCounted
## Human controls only. Use the same projected marks and timings that drive the HUD.


static func step(d: DuelState3D) -> void:
	if d.gear and d.tick >= d.INTRO - 1:
		_armed(d)
		return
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


## Keep a readable firing lane. The pilot commits the same commands as a
## person, including deliberately waiting for a charged shot or a cool barrel.
static func _armed(d: DuelState3D) -> void:
	var eta: int = d.eta()
	var blade: bool = d.gear.id == &"sword"
	var gap: float = 2.9 if blade else 8.7
	var aim: Vector2 = d.player.direction_to(d.boss)
	var along: float = clampf((d.distance() - gap) * .84, -1., 1.)
	var side: float = .15 if blade else (.08 if d.gear.id == &"pistol" else -.16)
	var move: Vector2 = aim * along + aim.orthogonal() * side
	var buttons: int = _shoot(d)
	# Spend a step closing the gap before the draw. Keep the three cuts for contact.
	if blade and d.distance() > d.gear.spec.reach + .12:
		buttons = 0
		if d.distance() > 2. * d.gear.spec.reach and not d.dodge:
			buttons = d.DODGE
			move = aim
	if DuelThreat3D.can_guard(d.move.id) and eta > 0 and eta <= 7 and not d.parry:
		buttons = d.GUARD
	elif DuelThreat3D.can_jump(d.move.id) and eta > 6 and eta <= 15:
		buttons |= d.JUMP
	elif d.move.id == &"sort" and _evade(d, eta):
		buttons = d.DODGE
		move = aim * signf(d.distance() - 7.) if not d.pattern.column else aim.orthogonal()
	elif (
		d.charge == 100
		and (eta < 0 or eta > 24)
		and not d.returning
		and (d.broken or not ServoReply3D.active(d))
	):
		if blade and d.distance() < 4.5 and not d.air:
			buttons = d.JUMP
		elif not blade or (d.air > 0 and d.air < 32):
			buttons = d.OHM
	d.step(move, buttons)


static func _shoot(d: DuelState3D) -> int:
	var buttons: int = d.STRIKE
	if d.gear.id == &"pistol" and d.gear.reply.casts > 0 and not d.broken:
		if d.gear.focus < ServoSpec3D.book().focus:
			buttons = 0
	if d.gear.id == &"machine_gun" and ServoReply3D.closed(d) and d.gear.reply.blocked >= 3:
		buttons = 0
	if (
		d.gear.id == &"pistol"
		and (
			d.gear.reload or (d.move.id == &"mailshot" and d.gear.reply.casts == 1 and d.left > 31)
		)
	):
		buttons = 0
	if (
		d.move.id == &"shear"
		and d.gear.reply.casts == 1
		and d.gear.reply.blocked >= 2
		and d.left >= -1
	):
		buttons = 0
	return buttons
