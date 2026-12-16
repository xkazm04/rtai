class_name DuelState3D
extends DuelFighter3D
const ARRIVAL: int = 150
var approach: int = 0
var caught: bool = false
var first_mark: Vector2


## The opening counter runs before the first attack route starts.
func _arrival(stick: Vector2, buttons: int) -> void:
	_decay()
	_walk(stick.limit_length(), buttons & (GUARD | DODGE))
	approach -= 1
	facing = boss.direction_to(player)
	if approach >= 30:
		target = player
	if approach == 30:
		cues.append(&"lock")
	if approach == 0:
		first_mark = target
		caught = parry > 0 and player.distance_to(target) <= score.opener_radius
		if caught:
			charge = 32
			returns += 1
			cues.append(&"counter")
		else:
			cues.append(&"impact")


## Time to first contact for a stationary player. Negative outside the committed attack.
func eta() -> int:
	if _spent or broken or ended():
		return -1
	if move.id == &"pulse":
		var gap: float = distance()
		var index: int = maxi(1, ceili((gap - move.reach) / WAVE_SPEED))
		# Use the same edge test as contact, even at a floating point boundary.
		if absf(gap - index * WAVE_SPEED) > move.reach:
			index += 1
		elif index > 1 and absf(gap - (index - 1) * WAVE_SPEED) <= move.reach:
			index -= 1
		return left + index - 1
	if move.id == &"rush":
		return _rush_eta()
	if player.distance_to(target) > move.reach:
		return -1
	return left


func destination() -> Vector2:
	return target.limit_length(score.radius - 2.2)


func _rush_eta() -> int:
	var end: Vector2 = destination()
	# Match discrete contacts, including a grazing miss between two positions.
	for i: int in range(maxi(0, 1 - left), RUSH_TICKS + 1):
		var at: Vector2 = origin.lerp(end, float(i) / RUSH_TICKS)
		if at.distance_to(player) <= move.reach:
			return left + i
	return -1


func step(stick: Vector2, buttons: int) -> void:
	cues.clear()
	if approach > 0:
		_arrival(stick, buttons)
		return
	if ended():
		_decay()
		return
	if freeze > 0:
		_queued |= buttons
		freeze -= 1
		return
	tick += 1
	_decay()
	var next: int = buttons | _queued
	_queued = 0
	_walk(stick.limit_length(), next)
	if air and _lock > 0 and charge == 100 and next & OHM:
		_queued |= OHM
	if tick < INTRO:
		target = player
		facing = boss.direction_to(player)
		return
	if tick == INTRO:
		origin = boss
		cues.append(&"tell")
	if returning > 0:
		returning -= 1
		if returning == 0:
			_hit(score.return_damage, 47)
	if broken > 0:
		broken -= 1
		if broken == 0:
			_next()
	elif hull > 0:
		_attack()
	_separate()


func _next() -> void:
	var route: Array[StringName] = score.phase_one if phase == 1 else score.phase_two
	_index = (_index + 1) % route.size()
	move = score.moves[route[_index]]
	duration = move.tell - (score.tell_reduction if phase == 2 else 0)
	left = duration
	origin = boss
	target = player
	facing = boss.direction_to(player)
	_spent = false
	cues.append(&"tell")


func _attack() -> void:
	left -= 1
	if left > 30:
		target = player
		facing = boss.direction_to(target)
	if left == 30:
		cues.append(&"lock")
	if left == 0:
		cues.append(&"impact")
	match move.id:
		&"drop":
			if left == 0 and player.distance_to(target) <= move.reach:
				_contact()
		&"rush":
			if left <= 0 and left >= -RUSH_TICKS:
				boss = origin.lerp(destination(), float(-left) / RUSH_TICKS)
				if distance() <= move.reach:
					_contact()
		&"pulse":
			if left <= 0 and absf(distance() - wave()) <= move.reach:
				_contact()
	if left < -24 and move.id == &"drop" and not broken:
		boss = boss.move_toward(-player.normalized() * minf(8., score.radius - 2.2), .15)
	if not broken and left <= -move.recovery + (score.recovery_reduction if phase == 2 else 0):
		_next()


func _contact() -> void:
	if _spent:
		return
	_spent = true
	if dodge or burst or hurt or (move.id == &"pulse" and height() > .56):
		return
	if parry > 0 and move.id != &"pulse":
		_lock = 0
		freeze = 5
		charge = mini(100, charge + 32)
		cues.append(&"counter")
		if move.id == &"drop":
			returning = 23
			returns += 1
		else:
			_hit(45, 34)
			_spent = true
		return
	hp = maxi(0, hp - move.damage)
	hurt = 36
	swing = 0
	freeze = 5
	player += boss.direction_to(player) * .65
	cues.append(&"hurt")
	if hp == 0:
		cues.append(&"loss")
