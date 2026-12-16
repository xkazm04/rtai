class_name ExitGrip04
extends RefCounted
## Planar two-axle arcade model in a moving road frame, positive to the right.
## One driver command per fixed tick. Forces are divided by mass (m/s²).
const FRONT := 1.07
const REAR := .97
const TRACK := 2.57
const SUBSTEP := 1. / 120.
const MIN_SPEED := 9.5
const MIN_DRIFT_SPEED := 20.
const MAX_SPEED := 46.
const MAX_LOCK := .47
const GRIP := 55.
const SIDE_SPEED := 11.2
const WHEEL_IN := 11.
const WHEEL_OUT := 17.1
const WEIGHT_HEIGHT := .36
const TIRE_RATE := 218.
const BODY_INERTIA := 1.31
const ALIGNMENT := .015
const STABILITY := 2.9
const YAW_SPRING := 146.45
const YAW_DAMPING := 14.695

var speed: float = 34.6
var slide: float = 0.
var steering: float = 0.
var throttle: float = 0.
var pedal: float = 0.
var wheel: float = 0.
var yaw: float = 0.
var spin: float = 0.
var hand: float = 0.
var front_load: float = .475
var side_load: float = 0.
var longitudinal: float = 0.
var lateral: float = 0.
var rear_slip: float = 0.
var slip: float = 0.
var traction: float = 1.
var scrub: float = 0.
var _front: float = 0.
var _rear: float = 0.


func advance(command: Vector3, bend: float, air: bool, boost: bool) -> void:
	_controls(command, air)
	for i: int in 2:
		_motor(boost, air)
		if air:
			spin *= .954
			yaw = clampf(yaw + spin * SUBSTEP, -.623, .623)
			slide -= bend * speed * speed * .0036 * SUBSTEP
			continue
		_corner(bend)
	slip = yaw - atan2(slide, speed)
	scrub = clampf(absf(rear_slip) * 2.8 + hand * absf(steering) * .44, .0, 1.)


func _controls(command: Vector3, air: bool) -> void:
	var turn: float = clampf(command.x, -1., 1.)
	var releasing: bool = absf(turn) < absf(steering) or turn * steering < 0.
	var rate: float = WHEEL_OUT if releasing else WHEEL_IN
	var high_speed: float = smoothstep(19., MAX_SPEED, speed)
	steering = move_toward(steering, turn, (rate - 1.4 * high_speed) / 60.)
	throttle = move_toward(throttle, clampf(command.y, .0, 1.), .143)
	pedal = move_toward(pedal, clampf(-command.y, .0, 1.), .213)
	var kick: bool = command.z > .1 and speed > MIN_DRIFT_SPEED and not air
	hand = move_toward(hand, 1. if kick else 0., .114 if kick else .083)


func _motor(boost: bool, air: bool) -> void:
	# A little idle drive keeps coasting playable. Drag sets the sustained top speed.
	var engine: float = 4.46 + 10.68 * throttle
	var drag: float = .69 + .00853 * speed * speed
	var power: float = 13.1 if boost and pedal < .2 else 0.
	var brake: float = 17.94 * pedal + 3.8 * hand + 2.46 * scrub
	longitudinal = (-.97 if air else engine + power - drag - brake)
	if speed > 41. and not boost:
		longitudinal -= (speed - 41.) * 1.46
	speed = clampf(speed + longitudinal * SUBSTEP, MIN_SPEED, MAX_SPEED)
	var shift: float = longitudinal * WEIGHT_HEIGHT / (9.81 * (FRONT + REAR))
	var load: float = clampf(REAR / (FRONT + REAR) - shift, .311, .707)
	front_load = lerpf(front_load, load, .151)


func _corner(bend: float) -> void:
	var pull: float = bend * 3.21 * pow(speed / 40., 2.)
	var aim: float = atan2(steering * (SIDE_SPEED + hand * .82) - pull, speed)
	var travel: float = clampf(aim, -.397, .397)
	var flick: float = (steering * .175 + bend * .119) * hand
	# Neutral rack self-aligns with the lane. The handbrake loosens this assistance.
	var easing: float = (slide + pull) * (1. - hand) * (1. - absf(steering))
	var recover: float = clampf(easing * ALIGNMENT, -.25, .25)
	var heading: float = clampf(travel + flick - recover * .61, -.58, .58)
	# Speed-sensitive rack with counter-steer when the back axle swings out.
	var rack: float = (travel - yaw) * .824 - .055 * spin + steering * .052 - recover
	wheel = move_toward(wheel, clampf(rack, -MAX_LOCK, MAX_LOCK), .047)
	_axles()
	var torque: float = (FRONT * _front - REAR * _rear) / BODY_INERTIA
	var assist: float = YAW_SPRING * (heading - yaw) - spin * (YAW_DAMPING - 2.1 * hand)
	spin = clampf(spin + (torque * .544 + assist) * SUBSTEP, -2.72, 2.72)
	yaw = clampf(yaw + spin * SUBSTEP, -.637, .637)
	var curve_accel: float = bend * speed * speed / 65.
	lateral = clampf(_front + _rear - STABILITY * easing, -GRIP, GRIP) - curve_accel * .146
	slide = clampf(slide + lateral * SUBSTEP, -16.8, 16.8)
	var load: float = (lateral + curve_accel * .532) * WEIGHT_HEIGHT / (TRACK * 9.81)
	side_load = lerpf(side_load, clampf(load, -.49, .49), .173)


func _axles() -> void:
	var alpha: float = wheel + yaw - atan2(slide + spin * FRONT, speed)
	rear_slip = yaw - atan2(slide - spin * REAR, speed)
	var force: float = absf(longitudinal)
	var bias: float = .667 if longitudinal < 0. else .369
	var a: float = _grip(front_load, force * bias)
	var b: float = _grip(1. - front_load, force * (1. - bias)) * (1. - .648 * hand)
	_front = a * tanh(TIRE_RATE * alpha / a)
	_rear = b * tanh(TIRE_RATE * rear_slip * (1. - hand * .613) / b)
	traction = 1. - clampf((absf(_front) + absf(_rear)) / (a + b), .0, 1.)


func _grip(load: float, demand: float) -> float:
	var limit: float = GRIP * load
	return sqrt(maxf(6.25, limit * limit - demand * demand))


func strike(direction: float, loss: float, push: float) -> void:
	speed = maxf(MIN_SPEED, speed - loss)
	slide = clampf(slide * .229 + direction * push, -10., 10.)
	spin = clampf(spin * .4 + direction * push * .34, -2.72, 2.72)
	yaw = clampf(yaw + direction * .063, -.627, .627)
	hand *= .2
