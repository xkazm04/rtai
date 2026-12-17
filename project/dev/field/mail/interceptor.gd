class_name MailInterceptor
extends RefCounted
## A pilot alternates between a weaving formation, lining up a strafe
## and peeling away beside Rivet. A wreck cannot be targeted twice.

const PLATING := 7
const SHIELD := 34
const TELL := 60
const FALL := 155
const PASS := 46
var slot: int
var hp := PLATING
var ace: bool
var p: Vector3
var velocity: Vector3
var flash: int
var down: int
var tell: int
var pass_by: int
var side: float
var entry: Vector3
var attacking: bool
var release: bool
var sorties: int
var break_turn: int


func _init(id: int) -> void:
	slot = id
	p = MailChart.FORMATION[id]
	if id == 0:
		p = Vector3(-9.7, 7.01, -3.2)


func prepare(at: Vector3) -> void:
	attacking = true
	tell = TELL
	side = -1. if p.x < at.x else 1.
	entry = p - Vector3.BACK * at.z


func shoot(damage: int) -> void:
	hp = maxi(0, hp - damage)
	flash = 5
	if ace and hp > 0 and hp <= SHIELD / 2. and hp + damage > SHIELD / 2.:
		break_turn = 58
	if hp == 0:
		attacking = false
		tell = 0
		pass_by = 0
		down = 1


func advance(at: Vector3, tick: int, speed: float) -> void:
	p.z -= speed / 60.
	release = false
	flash = maxi(0, flash - 1)
	if down > 0:
		down += 1
		velocity += Vector3(0., -.68, .68)
		p += velocity / 60.
		return
	var before := p
	var clock := tick / 60. + sorties * 1.71
	var goal := MailChart.path(clock, slot, ace) + Vector3.BACK * at.z
	if attacking:
		_strafe(at)
	elif break_turn and not pass_by:
		break_turn -= 1
		var strength := sin(PI * break_turn / 58.)
		goal.x = lerpf(goal.x, -.77 * goal.x, strength)
		goal.y += 12. * strength
		goal.z -= 27. * strength
		p = p.lerp(goal, .156)
	elif pass_by:
		_break_away(at, goal)
	else:
		var pursuit := .077
		if slot == 0:
			pursuit *= smoothstep(.0, 22., tick)
		p = p.lerp(goal, pursuit)
	velocity = (p - before) * 60.


func promote() -> void:
	ace = true
	hp = SHIELD


func respawn(z: float, leader: bool) -> void:
	ace = leader
	sorties += 1
	hp = PLATING
	if leader:
		promote()
	down = 0
	var root: Vector3 = MailChart.FORMATION[slot]
	p = Vector3(root.x * 1.5, 23., z - 141.)
	velocity = Vector3.ZERO


func _strafe(at: Vector3) -> void:
	tell -= 1
	var line := Vector3(at.x * .56 + side * 13., at.y * .6 + 8., -32.)
	p = entry.lerp(line, smoothstep(0., TELL, TELL - tell)) + Vector3.BACK * at.z
	if tell == 0:
		attacking = false
		pass_by = PASS
		release = true
		entry = p - Vector3.BACK * at.z


func _break_away(at: Vector3, goal: Vector3) -> void:
	pass_by -= 1
	var u := 1. - pass_by / float(PASS)
	var near := Vector3(at.x + side * 9.5, at.y + 6., at.z - 7.)
	if u < .5:
		p = (entry + Vector3.BACK * at.z).lerp(near, smoothstep(.0, .5, u))
	else:
		p = near.lerp(goal, smoothstep(.5, 1., u))
