class_name DentCabPilot
extends Node2D
## A wheel and two hands in one local frame. The hands on the upright card
## meet at the wheel, and turn around it. The straight-down rig uses real fists.

const PPM: float = SimConst.PX_PER_M
const GLOW: Color = Color(0.33, 1.0, 0.87)
const INK: Color = Color(0.09, 0.08, 0.07)
# Vertical half-span of the rim in each viewed pose. The two hands
# overlap most in profile and fill the width of the wheel head on.
const RIM_HEIGHT_M: PackedFloat32Array = [0.54, 0.44, 0.32, 0.34, 0.38]
const FINISH: Shader = preload("res://features/souls/dent_cab_ink.gdshader")

var _top: DentSpectralTop = DentSpectralTop.new()
var _body: Sprite2D = Sprite2D.new()
var _pending: String = ""
var _rear: bool = false
var _bend: DentSteerMesh
var _art: String = ""
var _twist: float = 0.0
var _rim: Vector2 = Vector2.ZERO
var _painted: Vector4
var _at_pitch: float = -1.0
var _at_art: String = ""


func _init() -> void:
	var art: String = ViewMode.shared().art
	if art in ["p55", "p70"]:
		_pending = GhostDrawn.path_of(art, "dent", "sp_act")
		StreetStrips.prefetch(_pending)
	var overhead: ShaderMaterial = ShaderMaterial.new()
	overhead.shader = FINISH
	_top.material = overhead
	add_child(_top)
	var coat: ShaderMaterial = ShaderMaterial.new()
	coat.shader = FINISH
	coat.set_shader_parameter(&"upright", true)
	_body.material = coat
	_body.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_body.hframes = 4
	_body.vframes = GhostDrawn.ROWS
	_bend = DentSteerMesh.new(_body)
	_body.centered = false
	add_child(_body)


## Many runs end without Dent ever taking a car. Collect this strip once
## the worker is done, then stay off the per-frame list.
func _process(_delta: float) -> void:
	if _pending.is_empty() or StreetStrips.collect_if_ready(_pending):
		set_process(false)


## His sheet is here: showing him decodes nothing.
func ready_to_show() -> bool:
	return _pending.is_empty() or StreetStrips.collect_if_ready(_pending)


## The centre of the wheel along the hood axis, in metres from the shadow.
static func mount_m(art: int) -> float:
	match VehicleProfile.archetype_of_variant(art, false):
		&"pickup":
			return 1.12
		&"ambulance":
			return 1.96
		&"van":
			return 1.48
	return 0.80


func drive(car: VehicleBody, seat: float, wave: float) -> void:
	var vm: ViewMode = ViewMode.shared()
	position = Vector2(mount_m(car.art), -0.10) * PPM
	if not vm.is_flat():
		position.x -= absf(car.head.y) * PPM * (0.58 if car.head.y > 0 else 0.08)
	# The mesh is local to the wheel. Held frames and reduced motion
	# can move a cab without bending the same two hundred vertices again.
	var pose: Vector4 = Vector4(car.head.x, car.head.y, seat, wave)
	if pose == _painted and vm.pitch_deg == _at_pitch and vm.art == _at_art:
		return
	_painted = pose
	_at_pitch = vm.pitch_deg
	_at_art = vm.art
	_twist = 0.47 * wave
	_body.visible = vm.art in ["p55", "p70"] and not vm.is_flat()
	_rear = _body.visible and RigHeadCard.frame_of(car.head.angle()).x == 4
	_top.visible = not _body.visible or _rear
	if _top.visible:
		_top.sit(_rear)
		_overhead(seat, wave)
	if _body.visible:
		_pose(vm, car.head.angle(), seat)
	queue_redraw()


func _pose(vm: ViewMode, heading: float, seat: float) -> void:
	if vm.art != _art:
		_art = vm.art
		_body.texture = StreetStrips.get_tex(GhostDrawn.path_of(_art, "dent", "sp_act"))
	var face: Vector2i = RigHeadCard.frame_of(heading)
	var row: int = face.x
	var cell: Vector2 = _body.texture.get_size() / Vector2(4, GhostDrawn.ROWS)
	var left: Vector2 = (DentStringSteer.LEFT_55 if _art == "p55" else DentStringSteer.LEFT_70)[row]
	var right: Vector2 = (DentStringSteer.RIGHT_55 if _art == "p55" else DentStringSteer.RIGHT_70)[row]
	var anchor: Vector2 = (left + right) * 0.5
	_body.frame_coords = Vector2i(3, row)
	_body.flip_h = face.y == 1
	if _body.flip_h:
		anchor.x = cell.x - anchor.x
	_body.offset = -anchor
	var turn: float = heading - snappedf(heading, PI / 4.0)
	var k: float = DentSpectralDrawn.texel_scale(vm.art) * 1.18
	var ground: Transform2D = Transform2D(-heading, Vector2.ZERO).scaled_local(
		vm.ground_of(Vector2.ONE)
	)
	var lean: float = _twist * 0.18 + (1.0 - seat) * 0.15 * cos(heading)
	var drop: Vector2 = Vector2.UP * (1.0 - seat) * PPM * 0.18
	_body.transform = ground * Transform2D(turn + lean, drop).scaled_local(Vector2.ONE * k)
	if _rear:
		_body.position += Vector2.LEFT * 0.70 * PPM
		_bend.bend([], [])
	else:
		_rim = Vector2(0.24, RIM_HEIGHT_M[row]) * PPM
		_steer((left - right) * 0.5, seat, heading, lean)


## The pose turns around the middle of the palms. Mirroring exchanges the
## two hands. Limit the pull at the cuff in the near-profile views.
func _steer(a: Vector2, seat: float, heading: float, lean: float) -> void:
	if _body.flip_h:
		a.y = -a.y
	# In three-quarter views the near wrist rests ahead of the far one.
	# Resolve that position before the torso leans, then turn both grips
	# through the same angle as the steering wheel.
	var rest: Vector2 = _body.transform.basis_xform(a.rotated(-lean)) / _rim
	var turn: float = _twist + clampf(atan2(rest.x, -rest.y) * 0.55, -0.48, 0.48)
	var grips: PackedVector2Array = [a, -a]
	var shifts: PackedVector2Array = []
	for i: int in 2:
		var side: float = -1.0 if i == 0 else 1.0
		var point: Vector2 = Vector2.from_angle(PI * 0.5 * side + turn) * _rim
		var reach: float = lerpf(0.15, 0.18, absf(sin(heading)))
		var world: Vector2 = point - _body.transform * grips[i]
		var delta: Vector2 = _body.transform.affine_inverse().basis_xform(
			world.limit_length(PPM * reach)
		)
		@warning_ignore("return_value_discarded")
		shifts.append(delta * (0.75 + seat * 0.25))
	_bend.bend(grips, shifts)


func _overhead(seat: float, wave: float) -> void:
	_top.position = Vector2(-1.16 - 0.16 * (1.0 - seat), -wave * 0.04) * PPM
	_top.scale = Vector2.ONE * 1.35
	_rim = Vector2(0.26, RIM_HEIGHT_M[4] if _rear else 0.36) * PPM
	_top.hold_wheel(-_top.position / _top.scale / PPM, _rim / _top.scale / PPM, _twist)


func _draw() -> void:
	var ring: PackedVector2Array = []
	for i: int in 25:
		@warning_ignore("return_value_discarded")
		ring.append(Vector2.from_angle(i * TAU / 24) * _rim)
	draw_polyline(ring, INK, 4.0, true)
	draw_polyline(ring, GLOW, 1.6, true)
	for i: int in 3:
		var end: Vector2 = Vector2.from_angle(_twist + i * TAU / 3) * _rim
		draw_line(Vector2.ZERO, end, INK, 3.0, true)
		draw_line(Vector2.ZERO, end, GLOW, 1.0, true)
	draw_circle(Vector2.ZERO, 4.0, INK, true, -1.0, true)
	draw_circle(Vector2.ZERO, 2.0, GLOW, true, -1.0, true)
