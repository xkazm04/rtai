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
var cast: float
var step_in: float
var spin: float
var spring: float
var _last: Vector2
var _placed: bool = false
var _air: bool = false
var _uppercut: bool = false
var _end: float = 0.


func update(d: DuelState3D, yaw: float) -> void:
	_end = _end + 1. if d.ended() else 0.
	won = smoothstep(5, 28, _end) if d.hull <= 0 else 0.
	lost = smoothstep(2, 24, _end) if d.hp <= 0 else 0.
	pain = smoothstep(22, 32, d.hurt) * (1. - lost)
	spring = sin(PI * (1. - float(d.dodge) / d.score.dash_ticks)) if d.dodge else 0.
	dive = move_toward(dive, 1. if d.dodge else 0., .49)
	if d.dodge:
		slide = d.dash_dir.rotated(yaw)
	tuck = smoothstep(0., 1.56, d.height())
	land = 1. if _air and not d.air else maxf(0, land - .098)
	_air = d.air > 0
	brace = move_toward(brace, 1. if d.parry else 0., .48)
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
	# Start winding on the input frame. Collision and recoil sample this same clock.
	var contact: float = d.CONTACT[1 if d.jab else d.combo]
	var length: float = DuelBuffer3D.JAB if d.jab else d.LENGTH[d.combo]
	var live: int = maxi(d.swing, d.jab)
	var t: float = length - live
	var reach: float = smoothstep(contact - 2.8, contact, t)
	wind = smoothstep(-1.6, contact - 2., t) * (1. - reach) if live else 0.
	snap = reach * (1. - smoothstep(contact + 2., length - .2, t)) if live else 0.
	hook = snap * smoothstep(contact - .9, contact + 4., t)
	cast = wind * heavy
	step_in = (
		smoothstep(-.4, contact, t) * (1. - smoothstep(contact + 1., length, t)) if live else 0.
	)
	spin = snap * (1. if d.combo == 2 else 0.)


func chest() -> Vector3:
	var x: float = .09 * walk.x + .21 * dive * slide.x - .056 * lead * snap
	var z: float = .098 * walk.y + .21 * dive * slide.y - .104 * wind
	x += .12 * lead * wind - .17 * spin + .16 * lead * hook
	z += .347 * snap + .115 * pound - .236 * pain + .183 * lost + .15 * hook
	z += .12 * spring * slide.y
	var dip: float = maxf(.18 * land, .11 * brace - .12 * toss)
	dip = maxf(dip, maxf(.23 * pound, .182 * dive + .095 * spring))
	dip = maxf(dip, (.091 + .069 * heavy) * wind + .089 * heavy * snap)
	if _uppercut:
		dip = maxf(dip, .26 * wind)
		z += .16 * snap
	dip = maxf(dip, .346 * lost)
	dip = maxf(dip, .116 * surge)
	var bounce: float = -.041 * cos(2. * TAU * (stride - .124)) * speed
	return Vector3(x, 1.068 + bounce - dip + .18 * cast + .097 * _rise(), z)


func _rise() -> float:
	return snap + .36 * hook if _uppercut else 0.


func twist() -> Vector3:
	var pitch: float = .22 * walk.y + dive * (.31 + .34 * slide.y)
	pitch += -.11 * wind + .31 * snap + .24 * heavy * hook - .54 * pain
	pitch += .49 * spring * slide.y - .38 * cast
	pitch += .39 * pound + .24 * land + .12 * tuck + .23 * bolt - .45 * surge
	var yaw: float = .16 + .26 * sin(TAU * stride) * walk.y + .35 * walk.x
	yaw += lead * ((.78 + .38 * heavy) * wind - .94 * snap - .4 * hook)
	var bank: float = -.15 * walk.x - .74 * dive * slide.x - .43 * spring * slide.x
	bank += lead * (.12 * wind + (.59 * heavy - .28) * snap + .41 * cast) - .17 * tuck + .18 * pain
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
	p = p.lerp(Vector3(.73 * side, -.28 + .51 * side * slide.x, -.58), dive)
	p = p.lerp(Vector3(.49 * side, .081, .61), brace)
	p = p.lerp(Vector3(.64 * side, .76, .68), toss)
	p = p.lerp(Vector3(.39 * side, .31, .87), bolt)
	p = p.lerp(Vector3(1.13 * side, .19, -.19), surge)
	p = p.lerp(Vector3(.48 * side, -.71, .35), pound)
	if side == lead:
		p = p.lerp(Vector3(.91 * side, .32 - .57 * float(_uppercut), -.43), wind)
		p = p.lerp(Vector3(.36 * side, .94, -.18), cast)
		var upper: float = .47 + .59 * hook if _uppercut else heavy * (.21 - .83 * hook)
		var arc: float = side * (.19 + .51 * spin - (.78 + .51 * spin) * hook)
		p = p.lerp(Vector3(arc, .259 + upper, 1.26 - .63 * absf(upper)), snap)
	else:
		p = p.lerp(Vector3(.49 * side, .26, .53), wind)
		p = p.lerp(Vector3(.75 * side, -.23, -.42), snap)
		p = p.lerp(Vector3(.44 * side, .69, .08), cast)
	p = p.lerp(Vector3(.81 * side, .22, .21), pain)
	var cheer := Vector3(.65, .86, .08) if side > 0 else Vector3(-.57, -.31, .23)
	p = p.lerp(cheer, won)
	return p.lerp(Vector3(.61 * side, -.53, .42), lost)
