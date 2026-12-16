class_name DuelPose3D
extends RefCounted
## Presentation curves follow DuelFighter3D's remaining ticks and contact frames.
var stride: float = 0.
var walk: Vector2
var slide: Vector2
var speed: float = 0.
var tuck: float = 0.
var land: float = 0.
var dive: float = 0.
var brace: float = 0.
var toss: float = 0.
var bolt: float = 0.
var pound: float = 0.
var surge: float = 0.
var pain: float = 0.
var won: float = 0.
var lost: float = 0.
var lead: float = 1.
var heavy: float = 0.
var wind: float = 0.
var snap: float = 0.
var hook: float = 0.
var _last: Vector2
var _placed: bool = false
var _air: bool = false
var _uppercut: bool = false
var _end: float = 0.


func update(d: DuelState3D, yaw: float) -> void:
	_end = _end + 1. if d.ended() else 0.
	won = smoothstep(5, 28, _end) if d.hull <= 0 else 0.
	lost = smoothstep(2, 24, _end) if d.hp <= 0 else 0.
	pain = smoothstep(21, 33, d.hurt) * (1. - lost)
	dive = move_toward(dive, 1. if d.dodge else 0., .27)
	if d.dodge:
		slide = d.dash_dir.rotated(yaw)
	tuck = smoothstep(0., 1.56, d.height())
	land = 1. if _air and not d.air else maxf(0, land - .098)
	_air = d.air > 0
	brace = move_toward(brace, 1. if d.parry else 0., .26)
	toss = smoothstep(9, 18, d.returning) * (1. - smoothstep(18, 23, d.returning))
	pound = smoothstep(2, 22, d.slam)
	bolt = smoothstep(0, 18, d.burst) if not d.slam else 0.
	surge = smoothstep(18, 26, d.burst) * bolt
	_strike(d)
	_walk(d, yaw)


func _walk(d: DuelState3D, yaw: float) -> void:
	# Facing is locked to the boss, so travel can also be lateral or backwards.
	var motion: Vector2 = d.velocity * SimClock.TICK_DT
	if _placed:
		motion = d.player - _last
	_last = d.player
	_placed = true
	motion = (motion.rotated(yaw) / (d.score.speed * SimClock.TICK_DT)).limit_length()
	if d.ended() or d.dodge or d.hurt >= 26 or d.air:
		motion = Vector2.ZERO
	walk = walk.lerp(motion, .34)
	speed = walk.length()
	if speed > .014:
		stride = fposmod(stride + .026 + .028 * speed, 1.)


func _strike(d: DuelState3D) -> void:
	if &"swing" in d.cues:
		_uppercut = d.riposte > 0
	if &"punish" in d.cues:
		_uppercut = true
	lead = -1. if d.combo == 2 else 1.
	heavy = 1. if d.combo == 3 else 0.
	var length: float = 20. + 10. * heavy
	var contact: float = 6. + 5. * heavy
	var t: float = length - d.swing
	var reach: float = smoothstep(contact * .49, contact, t)
	wind = smoothstep(0., contact * .48, t) * (1. - reach)
	snap = reach * (1. - smoothstep(contact + 2., length - 1., t))
	hook = snap * smoothstep(contact - 1., contact + 6., t)


func chest() -> Vector3:
	var x: float = .09 * walk.x + .21 * dive * slide.x - .056 * lead * snap
	var z: float = .098 * walk.y + .21 * dive * slide.y - .104 * wind
	z += .225 * snap + .115 * pound - .142 * pain + .183 * lost
	var dip: float = maxf(.18 * land, .11 * brace - .12 * toss)
	dip = maxf(dip, maxf(.19 * pound, .176 * dive))
	dip = maxf(dip, (.075 + .098 * heavy) * wind)
	if _uppercut:
		dip = maxf(dip, .26 * wind)
		z += .16 * snap
	dip = maxf(dip, .346 * lost)
	dip = maxf(dip, .116 * surge)
	var bounce: float = -.041 * cos(2. * TAU * (stride - .124)) * speed
	return Vector3(x, 1.068 + bounce - dip + .048 * snap * heavy, z)


func twist() -> Vector3:
	var pitch: float = .22 * walk.y + dive * (.31 + .34 * slide.y)
	pitch += .16 * wind + .24 * snap - .21 * heavy * hook - .39 * pain
	pitch += .39 * pound + .24 * land + .12 * tuck + .23 * bolt - .45 * surge
	var yaw: float = .16 + .26 * sin(TAU * stride) * walk.y + .35 * walk.x
	yaw += lead * ((.65 + .24 * heavy) * wind - .94 * snap - .4 * hook)
	var bank: float = -.15 * walk.x - .64 * dive * slide.x
	bank += lead * (.12 * wind + (.54 * heavy - .24) * snap) - .17 * tuck + .18 * pain
	if _uppercut:
		pitch += .29 * wind - .39 * snap
		bank += .35 * lead * hook
	var angles := Vector3(pitch, yaw * (1. - .81 * brace), bank)
	angles = angles.lerp(Vector3(-.12, .43, .14), won)
	return angles.lerp(Vector3(.76, -.21, .29), lost)


func fist(side: float) -> Vector3:
	var step: float = side * sin(TAU * (stride - .33)) * speed
	var p := Vector3(.54 * side, -.39 + .27 * speed, .31 - .52 * step)
	p = p.lerp(Vector3(.68 * side, .27 + .42 * side, -.09), tuck)
	p = p.lerp(Vector3(.71 * side, -.26, -.44), dive)
	p = p.lerp(Vector3(.49 * side, .081, .61), brace)
	p = p.lerp(Vector3(.64 * side, .76, .68), toss)
	p = p.lerp(Vector3(.39 * side, .31, .87), bolt)
	p = p.lerp(Vector3(1.13 * side, .19, -.19), surge)
	p = p.lerp(Vector3(.48 * side, -.71, .35), pound)
	if side == lead:
		p = p.lerp(Vector3(.83 * side, .19 - .54 * heavy, -.39), wind)
		var upper: float = .52 + .42 * hook if _uppercut else heavy * (.32 + .39 * hook)
		var arc: float = side * (.31 - .78 * hook)
		p = p.lerp(Vector3(arc, .259 + upper, 1.13 - .63 * upper), snap)
	else:
		p = p.lerp(Vector3(.49 * side, .26, .53), wind)
		p = p.lerp(Vector3(.75 * side, -.23, -.42), snap)
	p = p.lerp(Vector3(.81 * side, .22, .21), pain)
	var cheer := Vector3(.65, .86, .08) if side > 0 else Vector3(-.57, -.31, .23)
	p = p.lerp(cheer, won)
	return p.lerp(Vector3(.61 * side, -.53, .42), lost)
