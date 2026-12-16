class_name SquadCarBrace
extends Node2D
## A small upper-body rig over the officer's actual feet. Both palms take
## their support from the side of the car. When the car goes, the near
## officer pitches through the empty space. The far one turns to his mate.

const PPM: float = SimConst.PX_PER_M
const INK: Color = Color("#171318")
const CLOTH: Color = Color("#33405a")
const SHADOW: Color = Color("#212939")
const TAN: Color = Color("#eaa65e")
const CUFF: Color = Color("#6c412e")

var wrecked: bool = false
var _arms: Hands = Hands.new()
var _jerk: float = 0.0
var _chest: Vector2
var _hip: Vector2
var _contact: Vector2
var _inward: Vector2
var _span: Vector2
var _reach: float
var _stumble: float
var _height: float


func _init() -> void:
	show_behind_parent = true
	# The fingers need to overlap the sill. The trunk and legs retain the
	# source's exact depth behind the parked or burning car.
	_arms.z_as_relative = false
	_arms.z_index = RenderLayers.z(&"vehicles") + 1
	add_child(_arms)


func settle(h: Fighter, box: Rect2, age: int, escape: SquadCarBreak.Exit, height: float) -> void:
	var edge: Vector2 = h.pos.clamp(box.position, box.end)
	var mate: bool = escape != null and escape.paired and escape.side.x + escape.side.y > 0.0
	var a: float = float(age)
	var brace: float = smoothstep(0.0, SquadCarPose.DUCK_TICKS, a)
	if MotionPolicy.reduced():
		brace = 1.0
	_stumble = 0.0
	var look: Vector2 = h.facing
	_inward = h.pos.direction_to(edge)
	if escape != null:
		_inward = escape.face
		var lag: float = 3.0 if mate else 0.0
		var fall: float = smoothstep(lag, lag + 6.0, a)
		var up: float = smoothstep(lag + 7.0, SquadCarPose.CATCH_TICKS, a)
		_stumble = fall * (1.0 - up) * (0.68 if mate else 1.0)
		brace = 1.0 - up
		if mate:
			var glance: float = smoothstep(2.0, 7.0, a) * (1.0 - smoothstep(10.0, 16.0, a))
			look = Vector2.from_angle(lerp_angle(look.angle(), (-escape.side).angle(), glance))
	_height = height / PPM
	_span = _inward.orthogonal()
	_reach = brace
	_jerk = _stumble if wrecked else 0.0
	if wrecked:
		_stumble = 0.0
	var sink: float = (0.29 * brace + 0.24 * _stumble) * _height
	_hip = _inward * 0.13 * brace + Vector2.UP * (0.41 * _height - 0.24 * sink)
	_chest = _inward * (0.12 * brace + 0.32 * _stumble - 0.47 * _jerk)
	_chest += Vector2.UP * (0.62 * _height - 0.60 * sink)
	_contact = edge - h.pos + _inward * (0.05 + 0.20 * _stumble)
	_contact += ViewMode.shared().lift_px(1.1 - 0.77 * _stumble) / PPM
	_place_head(h.pos, look)
	global_transform = Transform2D(0.0, h.pos * PPM)
	_arms.queue_redraw()
	queue_redraw()


func _place_head(at: Vector2, look: Vector2) -> void:
	var cap: Sprite2D = get_parent() as Sprite2D
	var face: Vector2i = RigHeadCard.frame_of(look.angle())
	var size: Vector2 = cap.texture.get_size()
	var cell: Vector2 = size / Vector2(RigHeadCard.FRAMES, 1)
	cap.region_rect = Rect2(Vector2.ZERO, size * Vector2(1.0, 0.425))
	cap.frame_coords = Vector2i(face.x, 0)
	cap.flip_h = face.y == 1
	cap.offset = -cell * Vector2(0.5, 0.40)
	var lean: float = _inward.x * (0.12 * _reach + 0.36 * _stumble - 0.32 * _jerk)
	var k: float = _height * PPM / size.y
	cap.global_transform = Transform2D(lean, Vector2.ONE * k, 0.0, (at + _chest) * PPM)


func _draw() -> void:
	# Two knees beneath the shirt. The feet stay on the true root while
	# the collar tips through the edge and the hands take the weight.
	for side: float in [-1.0, 1.0]:
		var foot: Vector2 = _span * 0.20 * side + _inward * 0.11 * side
		var knee: Vector2 = foot.lerp(_hip, 0.45) + _inward * (0.12 + _reach * 0.14)
		_limb(foot, knee, 0.24, SHADOW)
		_limb(knee, _hip + _span * 0.12 * side, 0.29, CLOTH)
		_limb(foot, foot + _inward * 0.14, 0.19, Color("#292329"))
	_limb(_hip, _chest, 0.56, CLOTH)
	_limb(_hip - _span * 0.24, _hip + _span * 0.24, 0.12, INK)


func _arm(ci: Node2D, side: float) -> void:
	var cross: Vector2 = _span * side
	var shoulder: Vector2 = _chest + cross * 0.32
	var wrist: Vector2 = _hip + cross * 0.41 + _inward * 0.12
	var support: Vector2 = _contact + cross * (0.34 + 0.09 * _stumble)
	support -= _inward * (0.14 - 0.13 * side + 0.20 * (1.0 - side) * _stumble)
	wrist = wrist.lerp(support, _reach)
	var guard: Vector2 = _chest + cross * 0.16 + Vector2.UP * (0.15 + 0.15 * side)
	wrist = wrist.lerp(guard, _jerk)
	wrist = shoulder + (wrist - shoulder).limit_length(1.38)
	var elbow: Vector2 = shoulder.lerp(wrist, 0.51)
	elbow += cross * (0.13 - _stumble * 0.10 + 0.21 * _jerk)
	_stroke(ci, shoulder, elbow, 0.235, CLOTH)
	_stroke(ci, elbow, wrist, 0.174, TAN)
	var fingers: Vector2 = elbow.direction_to(wrist) * (0.11 + _stumble * 0.075)
	_stroke(ci, wrist, wrist + fingers, 0.15, TAN)
	ci.draw_line(
		(wrist + cross * 0.03) * PPM, (wrist + fingers + cross * 0.07) * PPM, CUFF, 1.0, true
	)


func _limb(a: Vector2, b: Vector2, width: float, colour: Color) -> void:
	_stroke(self, a, b, width, colour)


func _stroke(ci: Node2D, a: Vector2, b: Vector2, width: float, colour: Color) -> void:
	for pass_id: int in 2:
		var col: Color = INK if pass_id == 0 else colour
		var w: float = width + (0.068 if pass_id == 0 else 0.0)
		ci.draw_line(a * PPM, b * PPM, col, w * PPM, true)
		ci.draw_circle(a * PPM, w * 0.5 * PPM, col, true, -1.0, true)
		ci.draw_circle(b * PPM, w * 0.5 * PPM, col, true, -1.0, true)


class Hands:
	extends Node2D

	func _draw() -> void:
		var pose: SquadCarBrace = get_parent() as SquadCarBrace
		pose._arm(self, -1.0)
		pose._arm(self, 1.0)
