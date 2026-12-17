class_name DuelState3D
extends DuelFighter3D
const ARRIVAL: int = 96
var approach: int = 0
var jab: int
var caught: bool = false
var first_mark: Vector2
# Local display preferences. Excluded from decisions and contact.
var show_areas: bool = false
var show_timing: bool = false


func ended() -> bool:
	return hp <= 0 or hull <= 0


func wave() -> float:
	return WAVE_SPEED * (1 - left)


## The opening counter runs before the first attack route starts.
func _arrival(stick: Vector2, buttons: int) -> void:
	_decay()
	_walk(stick.limit_length(), buttons & (GUARD | DODGE | JUMP))
	jab = _buffer.warmup(buttons, self)
	approach -= 1
	facing = boss.direction_to(player)
	if approach >= 30:
		target = player
	if approach == 30:
		cues.append(&"lock")
	if approach == 0:
		first_mark = target
		var swat: bool = jab >= 5 and jab <= 9
		caught = (parry > 0 or swat) and player.distance_to(target) <= score.opener_radius
		if caught:
			charge = 32
			returns += 1
			cues.append(&"counter")
		else:
			cues.append(&"impact")


## Time to first contact for a stationary player. Negative when safely outside.
func eta() -> int:
	if (_spent and move.id != &"sort") or broken or ended():
		return -1
	return DuelThreat3D.eta(self)


func destination() -> Vector2:
	return target.limit_length(score.radius - 2.2)


## Brake on the last third of a ram. Every observer samples this same path.
func rush_at(elapsed: int) -> Vector2:
	var t: float = clampf(float(elapsed) / RUSH_TICKS, 0., 1.)
	return origin.lerp(destination(), smoothstep(0., 1., t))


func step(stick: Vector2, buttons: int) -> void:
	cues.clear()
	stride = Vector2.ZERO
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
	brain.observe(self)
	tick += 1
	_decay()
	var next: int = buttons | _queued
	_queued = 0
	_walk(stick.limit_length(), next)
	if air and _lock > 0 and charge == 100 and next & OHM:
		_queued |= OHM
	if tick < INTRO:
		jab = _buffer.warmup(next, self)
		target = player
		facing = boss.direction_to(player)
		return
	if tick == INTRO:
		jab = 0
		origin = boss
		pattern.side = brain.hand()
		cues.append(&"tell")
	_resolve()
	_separate()


func _resolve() -> void:
	if returning > 0:
		returning -= 1
		if returning == 0:
			hit(score.return_damage, 47)
	if broken > 0:
		broken -= 1
		if broken == 0:
			_next()
	elif hull > 0:
		_attack()


func _next() -> void:
	var response: DuelScore3D.Move = gear.reply.choose(self) if gear else null
	move = response if response else brain.choose(self)
	duration = move.tell - (score.tell_reduction if phase == 2 else 0)
	left = duration
	origin = boss
	pattern.side = brain.hand()
	pattern.column = move.id == &"sort" and absf(brain.orbit) < .24 and distance() > 6.
	_track()
	_spent = false
	cues.append(&"tell")


func _track() -> void:
	target = brain.aim(self)
	facing = boss.direction_to(target)
	pattern.overdrive = phase == 2
	pattern.shearing = move.id == &"shear"
	pattern.aim(boss, facing, target, score.radius)


func _attack() -> void:
	left -= 1
	var id: StringName = move.id
	var lock: int = DuelThreat3D.lock_time(id)
	if left > lock:
		_track()
	if left == lock:
		cues.append(&"lock")
	var elapsed: int = -left
	var last: int = DuelThreat3D.last(id)
	if elapsed >= 0 and elapsed <= last:
		if id == &"rush":
			_shift(rush_at(elapsed))
		if left == 0 or (id == &"sort" and elapsed % pattern.INTERVAL == 0):
			cues.append(&"impact")
			_spent = false
		if not _spent and DuelThreat3D.touches(self, elapsed):
			_contact()
	if broken or ended():
		return
	var recovery: int = move.recovery - (score.recovery_reduction if phase == 2 else 0)
	# Keep a real punish window before moving. A released pulse stays centred on its takeoff.
	if id != &"pulse" and elapsed > last + 15:
		_shift(brain.recover(self))
		facing = boss.direction_to(player)
	if elapsed >= recovery:
		_next()


func _shift(point: Vector2) -> void:
	stride = (point - boss) / SimClock.TICK_DT
	boss = point


func _contact() -> void:
	if _spent:
		return
	_spent = true
	if move.id == &"vent" and (dodge or burst):
		_spent = false
	if dodge and dodge > score.dash_ticks - 6 and not riposte:
		riposte = 52
		charge = mini(100, charge + 16)
		cues.append(&"slip")
	if dodge or burst or hurt or (DuelThreat3D.can_jump(move.id) and height() > DuelThreat3D.CLEAR):
		return
	if parry > 0 and DuelThreat3D.can_guard(move.id):
		_lock = 0
		freeze = 6
		charge = mini(100, charge + 32)
		cues.append(&"counter")
		if ServoReply3D.ranged(self):
			returning = 14
			returns += 1
		elif move.id == &"drop":
			returning = 23
			returns += 1
		else:
			hit(45, 34)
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
