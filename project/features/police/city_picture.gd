class_name CityPicture
extends RefCounted
## n45 (part of --in-picture-n45, sim, free roam only): the ground the city's camera shows, told to
## the city sim each tick (set_shown), so an officer on the street begins to fire only from inside
## it. On foot it is InPicture's. In a car the camera draws back with the speed and looks ahead:
## the same maths on the same numbers (camera.json's `speed` row, CarCamera), stepped on sim ticks.

const CAR: StringName = &"car"
const BLOCK: String = "speed"
## Faster than this (m/s) he was put somewhere else.
const JUMP_MPS: float = 90.0

var _ppm: float = 0.0
var _look: Vector2 = Vector2.ZERO
var _was: Vector2 = Vector2.INF
var _ease: float = 0.0
var _per_mps: float = 0.0
var _speed: Dictionary = {}


static func shipped() -> CityPicture:
	return CityPicture.new() if LaunchArgs.on(InPicture.FLAG) else null


func _init() -> void:
	var rig: CameraRig = CameraRig.new()
	_speed = rig.modes[CAR][BLOCK]
	_per_mps = rig.modes[CAR]["look_ahead_m_per_mps"]
	_ease = rig.look_ease
	_ppm = _speed["ppm_rest"]


## Once a tick after the sim's step: what the picture shows from `at` in the next one.
func step(sim: CitySimBackend, at: Vector2, seated: bool) -> void:
	var r: Rect2 = shown(at, seated)
	sim.set_shown(r.position.x, r.position.y, r.end.x, r.end.y)


func shown(at: Vector2, seated: bool) -> Rect2:
	var vel: Vector2 = (at - _was) / SimClock.TICK_DT if _was != Vector2.INF else Vector2.ZERO
	_was = at
	if vel.length() > JUMP_MPS:
		vel = Vector2.ZERO
	if not seated:
		_ppm = _speed["ppm_rest"]
		_look = Vector2.ZERO
		return InPicture.ground(InPicture.PPM, InPicture.PLAY_K, InPicture.HEAD_M, InPicture.FEET_M)
	var rest: float = _speed["ppm_rest"]
	var top: float = _speed["ppm_top"]
	var top_mps: float = _speed["top_mps"]
	var follow: float = _speed["zoom_follow"]
	var rate: float = _speed["max_rate"]
	var cap: float = _speed["look_ahead_max_m"]
	var want: float = CarCamera.target_ppm(rest, top, top_mps, vel.length())
	_ppm = CarCamera.approach(_ppm, want, follow, rate, SimClock.TICK_DT)
	_look = _look.lerp((vel * _per_mps).limit_length(cap), _ease)
	var r: Rect2 = InPicture.ground(_ppm, InPicture.PLAY_K, InPicture.HEAD_M, InPicture.FEET_M)
	return Rect2(r.position + _look, r.size)


func write_state(out: StreamPeerBuffer) -> void:
	out.put_float(_ppm)
	out.put_float(_look.x)
	out.put_float(_look.y)
