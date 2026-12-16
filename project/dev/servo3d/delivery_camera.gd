class_name DeliveryCamera
extends Camera3D

const RUSH_LEAD: int = 6

var back: Vector2 = Vector2.DOWN
var trauma: float = 0.0
var _yaw: float = 0
var _zoom: float = 0
var _wide: float = 0
var _end: float = 0


func animate(d: DeliveryDuel) -> void:
	var dir: Vector2 = d.boss.direction_to(d.player)
	_yaw = lerp_angle(_yaw, atan2(dir.x, dir.y), .145)
	back = Vector2(sin(_yaw), cos(_yaw))
	var side: Vector2 = Vector2(back.y, -back.x)
	_zoom = lerpf(_zoom, 1. - smoothstep(2., 11., _focus_range(d)), .18)
	_wide = lerpf(_wide, smoothstep(11., 20., d.distance()), .12)
	_end = minf(1., _end + .013) if d.ended() else 0.
	# Give the full-width arena breathing room after the reveal.
	var settle: float = smoothstep(165, 222, d.tick) * (1. - _zoom)
	var eye: Vector2 = d.player + back * (5.24 + 2.76 * _zoom + 1.55 * _wide + .55 * settle)
	eye += side * (3.35 + .35 * _zoom - .4 * settle)
	var aim: Vector2 = d.player.lerp(d.boss, .49) + side * .24
	var from: Vector3 = DeliveryKit.at(eye, 1.75 + 3.65 * _zoom + .99 * settle + .38 * _wide)
	var to: Vector3 = DeliveryKit.at(aim, 1.58 + .60 * _zoom)
	_frame(d, from, to)
	trauma *= .81
	if &"hurt" in d.cues or &"break" in d.cues or &"win" in d.cues:
		trauma = .18
	elif &"hit" in d.cues or &"counter" in d.cues:
		trauma = .082
	h_offset = trauma * sin(d.tick * 2.7)
	v_offset = trauma * cos(d.tick * 1.6)


## Look a few steps down the committed rush so the close framing arrives with Servo.
func _focus_range(d: DeliveryDuel) -> float:
	if d.move.id != &"rush" or d.left > RUSH_LEAD or d.left <= -d.RUSH_TICKS:
		return d.distance()
	var travel: float = minf(1., float(RUSH_LEAD - d.left) / d.RUSH_TICKS)
	return d.player.distance_to(d.origin.lerp(d.destination(), travel))


func _frame(d: DeliveryDuel, eye: Vector3, aim: Vector3) -> void:
	fov = 48 + 6 * _zoom - 3 * _end
	if d.tick < 156:
		# Orbit the midpoint. A straight line cuts too close to see either fighter.
		var rise: float = smoothstep(43., 156., d.tick)
		var center: Vector2 = (d.player + d.boss) * .5
		var start: Vector3 = DeliveryKit.at(center * smoothstep(.5, 2., center.length()))
		var overhead: Vector3 = Vector3(0, 25 + 4 * _wide, .1)
		var offset: Vector3 = overhead.slerp(eye - aim, rise)
		aim = start.lerp(aim, rise)
		eye = aim + offset
		fov = lerpf(54, fov, rise)
	position = eye
	look_at(aim, Vector3.UP)
