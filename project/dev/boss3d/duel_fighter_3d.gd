class_name DuelFighter3D
extends RefCounted
## XZ combat plane. The renderer follows these same positions through the camera handoff.
const STRIKE: int = 1
const DODGE: int = 2
const GUARD: int = 4
const OHM: int = 8
const JUMP: int = 16
const WAVE_SPEED: float = .31
const RUSH_TICKS: int = 18
const AIR_TIME: int = 44
const INTRO: int = 165

var score: DuelScore3D
var slam: int = 0
var air: int = 0
var hp: int
var hull: int
var strain: int = 0
var charge: int = 0
var phase: int = 1
var tick: int = 0
var player: Vector2 = Vector2(0, 6)
var boss: Vector2 = Vector2(0, -5)
var target: Vector2 = player
var origin: Vector2 = boss
var facing: Vector2 = Vector2.DOWN
var velocity: Vector2
var dash_dir: Vector2
var move: DuelScore3D.Move
var left: int
var duration: int
var dodge: int = 0
var parry: int = 0
var hurt: int = 0
var recoil: int = 0
var swing: int = 0
var combo: int = 0
var broken: int = 0
var returning: int = 0
var burst: int = 0
var freeze: int = 0
var returns: int = 0
var cues: Array[StringName] = []
var brain: DuelBrain3D = DuelBrain3D.new()
var pattern: DuelPattern3D = DuelPattern3D.new()
var stride: Vector2
var riposte: int = 0
var _lock: int = 0
var _chain: int = 0
var _spent: bool = false
var _queued: int = 0


func _init(boss_id: StringName) -> void:
	score = DuelScore3D.catalog()[boss_id]
	hp = score.player_hp
	hull = score.boss_hp
	move = score.moves[score.phase_one[0]]
	left = move.tell
	duration = left


func distance() -> float:
	return player.distance_to(boss)


func height(ahead: int = 0) -> float:
	var u: float = float(maxi(0, air - ahead)) / AIR_TIME
	return 7.6 * u * (1. - u)


func _decay() -> void:
	riposte = maxi(0, riposte - 1)
	air = maxi(0, air - 1)
	slam = maxi(0, slam - 1)
	dodge = maxi(0, dodge - 1)
	parry = maxi(0, parry - 1)
	hurt = maxi(0, hurt - 1)
	recoil = maxi(0, recoil - 1)
	swing = maxi(0, swing - 1)
	burst = maxi(0, burst - 1)
	_chain = maxi(0, _chain - 1)
	_lock = maxi(0, _lock - 1)


func _walk(stick: Vector2, buttons: int) -> void:
	var aim: Vector2 = player.direction_to(boss)
	if _lock == 0 and hurt < 26:
		if buttons & JUMP and not air:
			air = AIR_TIME
			_lock = 6
			cues.append(&"jump")
		elif buttons & DODGE and not air:
			dodge = score.dash_ticks
			dash_dir = stick.normalized() if stick.length() > 0.15 else aim.orthogonal()
			if move.id == &"pulse" and stick.length() <= .15:
				dash_dir = aim
			_lock = dodge + 10
			swing = 0
			cues.append(&"dash")
		elif buttons & GUARD and not air:
			parry = score.guard_ticks
			_lock = parry + 16
			swing = 0
			cues.append(&"guard")
		elif buttons & OHM and charge == 100:
			_discharge()
	velocity = velocity.move_toward(stick * score.speed, 1.2)
	if dodge > 0:
		player += dash_dir * .32
	elif hurt < 26:
		player += velocity * SimClock.TICK_DT * (0.46 if swing or parry else 1.0)
		if tick >= INTRO and _lock == 0 and buttons & STRIKE and swing == 0:
			combo = combo % 3 + 1 if _chain > 0 else 1
			swing = 30 if combo == 3 else 20
			_chain = swing + 30
			cues.append(&"swing")
		_strike(aim)
	_separate()


func can_slam() -> bool:
	return charge == 100 and air > 0 and _lock == 0 and hurt < 26 and distance() <= score.slam_range


func _discharge() -> void:
	var close: bool = can_slam()
	charge = 0
	swing = 0
	burst = 28
	_lock = 20
	if close:
		slam = burst
		air = 0
		cues.append(&"slam")
		_hit(score.slam_damage, 60)
		freeze = 8
	else:
		cues.append(&"burst")
		_hit(score.burst_damage, 28)


func _strike(aim: Vector2) -> void:
	var contact: int = 19 if combo == 3 else 14
	if swing > contact and distance() > 2.45:
		player += aim * .168
	if swing == contact and distance() <= 3.36:
		var damage: int = 41 if height() > 1.0 else (32 if combo == 3 else 17)
		var flank: bool = (
			move.id == &"vent"
			and left <= 0
			and -left <= DuelPattern3D.FIRE
			and not broken
			and absf(boss.direction_to(player).dot(facing)) < .61
		)
		if riposte or flank:
			_hit(damage + 31, 26)
			riposte = 0
			cues.append(&"punish")
		else:
			_hit(damage, 9 if combo == 3 else 4)


func _separate() -> void:
	player = player.limit_length(score.radius)
	if distance() < 2.08:
		var away: Vector2 = boss.direction_to(player)
		player = boss + (facing if away.is_zero_approx() else away) * 2.08
		player = player.limit_length(score.radius)


func _hit(damage: int, stress: int) -> void:
	if hull <= 0:
		return
	hull = maxi(0, hull - damage * (2 if broken else 1))
	charge = mini(100, charge + 5) if burst == 0 else charge
	recoil = 10
	freeze = 5 if stress >= 14 else 2
	cues.append(&"hit")
	if hull == 0:
		cues.append(&"win")
	elif phase == 1 and hull * 100 <= score.boss_hp * score.phase_percent:
		phase = 2
		_stun(90)
		cues.append(&"phase")
	elif broken == 0:
		strain += stress
		if strain >= score.break_limit:
			_stun(100)
			cues.append(&"break")


func _stun(ticks: int) -> void:
	strain = 0
	broken = ticks
	freeze = 8
	left = -100
