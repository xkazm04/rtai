class_name MailRide
extends RefCounted
## Pilot spring state is presentation only. Store delayed weight separate
## from the camera so the aircraft can bank against the rider's lean.

const PIVOT := Vector3(0, .691, -.172)
var body := Transform3D.IDENTITY
var head := Transform3D.IDENTITY
var yoke := Vector3.ZERO
var force: Vector3
var wave: float
var peek: float
var brace: float
var brake: float
var thrust: float
var recoil: float
var flap: float
var wave_at: float
var salute: float
var _spring := Vector3.ZERO
var _neck: Vector3
var _eyes: Vector3
var _flick: float


func advance(f: MailFlight, look: Vector2, hit: float, spin: float, calm: bool) -> void:
	var scale := .29 if calm else 1.
	var t := f.tick / 60.
	var bank := f.bank
	salute = (1. - smoothstep(24., 48., f.tick)) * scale
	wave_at = sin(t * 16.4) * salute
	var turn := f.roll.side * spin
	brake = lerpf(brake, float(f.brake), .21)
	thrust = lerpf(thrust, float(f.boost), .183)
	wave = scale * sin(t * 5.49)
	recoil = hit
	brace = spin + hit + f.heat * .0033
	var impulse := Vector3(bank.x, bank.y, thrust - brake)
	if f.hurt == 24:
		_spring += Vector3(.116, .08, -.41) * hit
	var settle := .078 * (impulse - force) - .348 * _spring
	_spring += settle
	force += _spring
	var lean := Vector3(
		-.133 * force.z - .28 * bank.y, -.134 * force.x, -.286 * force.x + .43 * turn
	)
	lean += Vector3(.357 * hit, .091 * wave, .023 * wave)
	var bob := .016 * wave - .065 * brace
	var shift := Vector3(.101 * force.x, bob, -.026 * force.z)
	body = Transform3D(Basis.from_euler(lean * scale), PIVOT + shift * scale)
	_glance(f, look, turn, scale)
	yoke = Vector3(bank.x * .076, .737 + bank.y * .085, -.496 + brake * .083 - thrust * .051)
	flap = sin(t * 16.43) * scale


func _glance(f: MailFlight, look: Vector2, turn: float, scale: float) -> void:
	var elapsed := f.tick - f.parcel.stamp
	var glance := 0.
	if f.parcel.event != &"":
		glance = smoothstep(.0, 19., elapsed) * (1. - smoothstep(41., 71., elapsed))
	var flip := 0.
	if f.hurt > 0:
		flip = -1. if f.bank.x > 0 else 1.
	peek = lerpf(peek, glance * scale, .18)
	var aim := Vector3(look.y * .292 + force.y * .176, -look.x * .663, .19 * force.x + turn * .265)
	aim.y = lerpf(aim.y, -2.682, peek)
	aim = aim.lerp(Vector3(-.07, -2.913, -.154 + .135 * wave_at), salute)
	aim += Vector3(.146 * brace - .263 * recoil + .114 * peek, .976 * recoil * flip, .224 * peek)
	_flick = lerpf(_flick, -.24 * thrust + brake * .182, .117)
	aim.x += _flick
	if f.tick == 0:
		_neck = aim
	_eyes += .093 * (aim - _neck) - .428 * _eyes
	_neck += _eyes
	var base := body * Vector3(0, .414, 0)
	var rot := body.basis.slerp(Basis.IDENTITY, .71) * Basis.from_euler(_neck)
	var neck := Vector3(.042 * force.x, .27 + .017 * wave, -.046 * force.z)
	head = Transform3D(rot, base + body.basis.slerp(Basis.IDENTITY, .34) * neck)


func hand(side: float) -> Vector3:
	var tangent := Vector3(0, -force.x * .119, force.x * .083)
	return yoke + (Vector3(.312, 0, 0) + tangent) * side


func wrist(side: float) -> Vector3:
	var grip := hand(side)
	if side < 0. or salute <= .001:
		return grip
	var raised := body * Vector3(.56 + wave_at * .117, .534, .176)
	return grip.lerp(raised, salute)
