class_name DuelBuffer3D
extends RefCounted
## A tap during hit-stop arrives on the first live tick. A tap near the end of
## a committed animation survives a short recovery, never a full animation.
const JAB: int = 11
const STRIKE_GRACE: int = 7
const CANCEL_GRACE: int = 5
var _held: bool
var _jab: int
var _strike: int
var _action: int
var _life: int


## A light tap can swat the opening token on its way down. Release before
## tapping again. The opening jab never locks out another action.
func warmup(buttons: int, d: DuelFighter3D) -> int:
	var down: bool = buttons & d.STRIKE != 0
	_jab = maxi(0, _jab - 1)
	if d.parry or d.dodge or d.air:
		_jab = 0
	elif down and not _held and _jab <= 3:
		_jab = JAB
		d.cues.append(&"swing")
	_held = down
	return _jab


func offer(buttons: int, d: DuelFighter3D) -> void:
	_strike = maxi(0, _strike - 1)
	_life = maxi(0, _life - 1)
	if buttons & d.STRIKE and d.tick >= d.INTRO - STRIKE_GRACE + 1:
		_strike = STRIKE_GRACE
	var choice: int
	if buttons & d.JUMP and d.air < CANCEL_GRACE:
		choice = d.JUMP
	elif buttons & d.DODGE and d.air < CANCEL_GRACE:
		choice = d.DODGE
	elif buttons & d.GUARD and d.air < CANCEL_GRACE:
		choice = d.GUARD
	elif buttons & d.OHM and d.charge == 100:
		choice = d.OHM
	if choice:
		_action = choice
		_life = CANCEL_GRACE


func defence(in_air: bool) -> int:
	if not _life or (in_air and _action != DuelFighter3D.OHM):
		return 0
	_life = 0
	return _action


## Spend the buffered command and return the time before another cancel.
func commit(d: DuelFighter3D, stick: Vector2, aim: Vector2, action: int) -> int:
	if action == d.JUMP:
		d.air = d.AIR_TIME
		d.cues.append(&"jump")
		return 3
	if action == d.DODGE:
		d.dodge = d.score.dash_ticks
		d.dash_dir = stick.normalized() if stick.length() > .15 else aim.orthogonal()
		if d.move.id == &"pulse" and stick.length() <= .15:
			d.dash_dir = aim
		d.swing = 0
		d.cues.append(&"dash")
		return d.dodge + 2
	if action == d.GUARD:
		d.parry = d.score.guard_ticks
		d.swing = 0
		d.cues.append(&"guard")
		return d.parry + 3
	return 0


func take() -> bool:
	var active: bool = _strike > 0
	_strike = 0
	return active


func punch(d: DuelFighter3D, aim: Vector2) -> void:
	if not d.swing:
		return
	var contact: int = d.LENGTH[d.combo] - d.CONTACT[d.combo]
	if d.swing > contact and d.distance() > 2.45:
		d.player += aim * (.242 if d.combo == 3 else .275)
	if d.swing == contact and d.distance() <= 3.36:
		var damage: int = 41 if d.height() > 1.0 else (32 if d.combo == 3 else 17)
		var flank: bool = (
			d.move.id == &"vent"
			and d.left <= 0
			and -d.left <= DuelPattern3D.FIRE
			and not d.broken
			and absf(d.boss.direction_to(d.player).dot(d.facing)) < .61
		)
		if d.riposte or flank:
			d.hit(damage + 31, 26)
			d.riposte = 0
			d.cues.append(&"punish")
		else:
			d.hit(damage, 9 if d.combo == 3 else 4)
