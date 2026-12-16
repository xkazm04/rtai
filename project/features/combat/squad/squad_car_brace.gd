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
var _brace_hand: float = 1.0
var _resist: float = 0.0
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
	_resist = 0.0
	var brace: float = smoothstep(0.0, SquadCarPose.DUCK_TICKS, a)
	if MotionPolicy.reduced():
		brace = 1.0
	_stumble = 0.0
	var look: Vector2 = h.facing
	_inward = h.pos.direction_to(edge)
	if escape != null:
		_inward = escape.face
		_brace_hand = -1.0 if escape.side.dot(_inward.orthogonal()) > 0 else 1.0
		var lag: float = 3.0 if mate else 0.0
		var fall: float = smoothstep(lag, lag + 6.0, a)
		var up: float = smoothstep(lag + 7.0, SquadCarPose.CATCH_TICKS, a)
		_resist = smoothstep(lag, lag + 3.0, a) * (1.0 - up)
		_stumble = fall * (1.0 - up) * (0.68 if mate else 1.0)
		brace = 1.0 - up
		if mate:
			var glance: float = smoothstep(2.0, 7.0, a) * (1.0 - smoothstep(10.0, 16.0, a))
			look = Vector2.from_angle(lerp_angle(look.angle(), (-escape.side).angle(), glance))
	_pose(edge - h.pos, brace, height / PPM)
	_place_head(h.pos, look)
	global_transform = Transform2D(0.0, h.pos * PPM)
	_arms.queue_redraw()
	queue_redraw()


func _pose(edge: Vector2, brace: float, height: float) -> void:
	_height = height
	_span = _inward.orthogonal()
	_reach = brace
	_jerk = _stumble if wrecked else 0.0
	if wrecked:
		_stumble = 0.0
	var sink: float = (0.29 * brace + 0.24 * _stumble) * _height
	_hip = _inward * 0.13 * brace + Vector2.UP * (0.41 * _height - 0.24 * sink)
	_chest = _inward * (0.12 * brace + 0.32 * _stumble - 0.47 * _jerk)
	_chest += _span * _brace_hand * (0.18 * _stumble - 0.10 * _jerk)
	_chest += Vector2.UP * (0.62 * _height - 0.60 * sink)
	_contact = edge + _inward * (0.05 + 0.20 * _stumble)
	_contact += ViewMode.shared().lift_px(1.1 - 0.77 * _stumble) / PPM


func _place_head(at: Vector2, look: Vector2) -> void:
	var cap: Sprite2D = get_parent() as Sprite2D
	var face: Vector2i = RigHeadCard.frame_of(look.angle())
	var size: Vector2 = cap.texture.get_size()
	var cell: Vector2 = size / Vector2(RigHeadCard.FRAMES, 1)
	cap.region_rect = Rect2(Vector2.ZERO, size * Vector2(1.0, 0.425))
	cap.frame_coords = Vector2i(face.x, 0)
	cap.flip_h = face.y == 1
	cap.offset = -cell * Vector2(0.5, 0.40)
	var lean: float = _span.x * _brace_hand * 0.32 * (_stumble - _jerk)
	lean += _inward.x * (0.12 * _reach + 0.36 * _stumble - 0.32 * _jerk)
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


## The arm nearest his mate reaches through, the outer arm counterbalances.
## The still-solid wreck reverses that reach to cover the head instead.
func _hand(side: float) -> Vector2:
	var cross: Vector2 = _span * side
	var support: Vector2 = _contact + cross * 0.33
	support -= _inward * (0.14 - 0.11 * side)
	var grip: Vector2 = Vector2(_inward.x * 0.59, 0.13 - absf(_inward.x) * 0.16)
	var wrist: Vector2 = _hip + cross * 0.08 + grip
	var hand: Vector2 = wrist.lerp(support, _reach)
	if _brace_hand == side:
		var guard: Vector2 = _chest - cross * 0.07 + Vector2.UP * 0.31
		hand += Vector2.DOWN * 0.20 * _stumble - cross * 0.13 * _stumble
		hand = hand.lerp(guard, _jerk)
	else:
		var balance: Vector2 = _chest + cross * 0.85 + Vector2.DOWN * 0.26
		balance += _inward * (0.20 if wrecked else 0.05)
		hand = hand.lerp(balance, _resist)
	return hand


func _arm(ci: Node2D, side: float) -> void:
	var cross: Vector2 = _span * side
	var shoulder: Vector2 = _chest + cross * 0.28
	var wrist: Vector2 = shoulder + (_hand(side) - shoulder).limit_length(1.34)
	var elbow: Vector2 = shoulder.lerp(wrist, 0.47)
	var shielding: bool = _brace_hand == side
	var wide: float = 0.14 - _stumble * 0.10 + 0.15 * _jerk
	if not shielding:
		wide *= 1.0 - _resist
	elbow += cross * wide + Vector2.DOWN * (0.06 + (0.23 * _jerk if shielding else 0.0))
	_stroke(ci, shoulder, elbow, 0.24, CLOTH)
	_stroke(ci, elbow, wrist, 0.17, TAN)
	var along: Vector2 = elbow.direction_to(wrist)
	var turn: Vector2 = along
	if not shielding:
		turn = along.lerp(cross, 0.57 * _resist).normalized()
	_palm(ci, wrist, turn, side)


func _palm(ci: Node2D, wrist: Vector2, direction: Vector2, side: float) -> void:
	var axis: Vector2 = direction.orthogonal() * side
	# One ink silhouette from the heel of the hand to the open thumb.
	if direction.is_zero_approx():
		return
	var reach: float = 0.19 + 0.05 * _resist
	var fingers: Vector2 = wrist + direction * reach
	var palm: PackedVector2Array = [
		(wrist - axis * 0.07 - direction * 0.04) * PPM,
		(wrist - axis * 0.17 + direction * 0.05) * PPM,
		(wrist - axis * 0.15 + direction * 0.10) * PPM,
		(wrist - axis * 0.09 + direction * 0.085) * PPM,
		(fingers - axis * 0.077) * PPM,
		(fingers + axis * 0.055) * PPM,
		(fingers + axis * 0.105 - direction * 0.055) * PPM,
		(wrist + axis * 0.08 - direction * 0.04) * PPM
	]
	ci.draw_colored_polygon(palm, TAN)
	ci.draw_polyline(palm, INK, 1.7, true)
	ci.draw_line((fingers - direction * 0.09) * PPM, fingers * PPM, CUFF, 1.0, true)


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
