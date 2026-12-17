class_name MailFlight
extends RefCounted
## Pure 60 Hz interception model. Use the same command for a human or a pilot.
## The reticle locks to a small angular aperture. Enemy rounds aim at a snapshot
## of your position, so a change of heading after release defeats the salvo.

const MAX_HULL := 7
const DEADLINE := MailChart.DEADLINE
const LOCK := 18
const RACK := 262
const SALVO := 39
const CYCLE := 7
const DANGER := 8.
var roll := MailRoll.new()
var squad: Array[MailInterceptor] = []
var tick: int
var p := Vector3.ZERO
var velocity: Vector2
var speed := MailChart.SPEED
var bank := Vector2(-.66, .0)
var hull := MAX_HULL
var hurt: int
var rack: int
var lock: int
var cannon: int
var target: MailInterceptor
var aim: Vector3
var sight: Vector3
var fired: int
var landed: int
var rockets: int
var kills: int
var repaired: int
var evaded: int
var shots: int
var lead: bool
var ace_tick: int
var salvo: int
var danger: Vector3
var chain: int
var score: int
var captain: MailInterceptor
var outcome: StringName = &""
var _squadron := MailSquadron.new()


func _init() -> void:
	for slot: int in MailChart.FORMATION.size():
		squad.append(MailInterceptor.new(slot))


func advance(c: MailControls) -> void:
	if not outcome.is_empty():
		return
	tick += 1
	hurt = maxi(0, hurt - 1)
	rack = maxi(0, rack - 1)
	cannon = maxi(0, cannon - 1)
	roll.advance(c, p.x)
	_motion(c)
	_attack()
	_sight(c)
	_fire(c)
	if hull <= 0 or (tick >= DEADLINE and not cleared()):
		outcome = &"loss"
	elif cleared() and captain.down >= 76:
		outcome = &"win"


func cleared() -> bool:
	return captain != null and captain.hp <= 0


func _motion(c: MailControls) -> void:
	var requested := c.steer.limit_length() * MailChart.RATE
	velocity = velocity.move_toward(requested, 3.13)
	var arena := MailChart.BOUNDS
	var q := MailChart.xy(p) + velocity / 60.
	var clipped := q.clamp(arena.position, arena.end)
	if clipped.x != q.x:
		velocity.x = 0.
	if clipped.y != q.y:
		velocity.y = 0.
	bank = bank.lerp(velocity / MailChart.RATE, .121)
	speed = MailChart.SPEED + 26. * roll.strength()
	p = Vector3(clipped.x, clipped.y, p.z - speed / 60.)


func _attack() -> void:
	if salvo:
		salvo -= 1
		if salvo == 0:
			_impact()
	_squadron.advance(self)
	for enemy: MailInterceptor in squad:
		if enemy.release:
			salvo = SALVO
			lead = enemy.ace or (tick >= 1200 and shots % 4 == 2)
			danger = p
			if lead:
				danger += Vector3(velocity.x, velocity.y, .0) * .33
			shots += 1


func _impact() -> void:
	if cleared():
		return
	if roll.active() or MailChart.xy(danger - p).length() > DANGER:
		evaded += 1
		if roll.active():
			roll.landed += 1
			score += 100
		return
	hull -= 1
	chain = 0
	hurt = 30


func _sight(c: MailControls) -> void:
	var candidate: MailInterceptor
	var best := 1.
	var from := c.aim_from if c.independent else p
	var dir := c.aim_dir if c.independent else Vector3.FORWARD
	sight = from + dir * 65.
	for enemy: MailInterceptor in squad:
		if enemy.down or enemy.p.z > p.z - 3.:
			continue
		var distance := dir.dot(enemy.p - from)
		if distance < 0.:
			continue
		var span := 4.217 if enemy.ace else 3.1
		var radius := span + distance * (.046 if c.independent else .071)
		var error := enemy.p.distance_to(from + dir * distance) / radius
		if error < best:
			candidate = enemy
			best = error
	if candidate != target:
		lock = 0
	target = candidate
	if target:
		lock = mini(lock + 1, LOCK)
	aim = target.p if target else from + dir * 131.


func _fire(c: MailControls) -> void:
	if cleared():
		return
	var damage := 0
	if c.fire and not cannon:
		fired += 1
		cannon = CYCLE
		if target:
			damage = 1
			landed += 1
	if c.missile and target and lock >= LOCK and not rack:
		rack = RACK
		rockets += 1
		damage += 6
	if not damage:
		return
	target.shoot(damage)
	if target.down:
		kills += 1
		chain += 1
		score += (1500 if target.ace else 300) + mini(chain, 5) * 50
		if chain % 4 == 0 and hull < MAX_HULL:
			hull += 1
			repaired += 1
		if target.ace:
			salvo = 0
		target = null
		lock = 0


func report() -> Dictionary:
	return {
		"kills": kills,
		"ace_down": cleared(),
		"shots": fired,
		"hits": landed,
		"missiles": rockets,
		"attacks": shots,
		"dodged": evaded,
		"rolls": roll.attempts,
		"perfect_rolls": roll.landed,
		"repaired": repaired,
		"hull": hull,
		"score": score
	}
