class_name StreetFace
extends RefCounted
## Somebody behind one window (n43 street): comes to the glass and goes again; on the alarm one
## look, then down; the first sign of life afterwards is the top of a head over the sill.

const PERIOD: int = 900

var rect: Rect2
var who: String
var salt: float
var upper: bool = false
## 0 = below the sill, 1 = at the glass.
var up: float = 0.0
## Card facing (0 = to the street) and mirrored.
var turn: int = 0
var flip: bool = false


func _init(window: Rect2, person: String, key: int, is_upper: bool) -> void:
	rect = window
	who = person
	upper = is_upper
	salt = StreetEnv.unit(key, 11)


## One tick; true when the drawing changed.
func step(env: StreetEnv, alarm: StreetAlarm) -> bool:
	var goal: float = 0.0
	match alarm.phase:
		StreetAlarm.Phase.CALM:
			var t: int = posmod(env.tick + int(salt * PERIOD), PERIOD)
			goal = 1.0 if t < int(PERIOD * (0.35 + 0.3 * salt)) else 0.0
		StreetAlarm.Phase.FLEE:
			goal = 1.0 if alarm.age(env.tick) < 14 + int(20.0 * salt) and up > 0.0 else 0.0
		StreetAlarm.Phase.PEEK:
			goal = 0.5 if salt < 0.7 and upper else 0.0
	var was: float = up
	up = move_toward(up, goal, 0.03 if goal > up else 0.12)
	return _look(env, alarm) or not is_equal_approx(up, was)


## Follows Rivet with the eyes when he is in the street below, else looks about.
func _look(env: StreetEnv, alarm: StreetAlarm) -> bool:
	var dx: float = 0.0
	if env.rivet != StreetEnv.NOWHERE and alarm.calm() and salt < 0.8:
		dx = clampf((env.rivet.x - rect.get_center().x) / 160.0, -1.0, 1.0)
	elif not alarm.calm():
		dx = clampf((alarm.from.x - rect.get_center().x) / 160.0, -1.0, 1.0)
	else:
		dx = sin((env.tick / 150 + salt * 9.0) * 2.1)
	var to: int = 1 if absf(dx) > 0.45 else 0
	var left: bool = dx < 0.0 and to == 1
	if to == turn and left == flip:
		return false
	turn = to
	flip = left
	return up > 0.0
