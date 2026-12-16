class_name ThroneStage
extends SubViewport
## Draw just the coach into a square of transparent film. XZ are the game's XY, Y is up.
## One metre at the camera must still be one metre after the game's tilted canvas transform.

const SPAN_M: float = 10.0
const RES: int = 640
const RADIUS: float = KingCarStack.TYRE_M.x
## The parent cast canvas measures ground at 48 px/m. ViewMode lifts heights at 32 px/m.
const ELEVATION: Vector3 = Vector3(1, SimConst.PX_PER_M / BossView.INK_PX_PER_M, 1)

var _camera: Camera3D = Camera3D.new()
var _body: MeshInstance3D
var _boards: MeshInstance3D
var _slides: Array[MeshInstance3D] = []
var _wheels: Array[MeshInstance3D] = []
var _tyres: ThroneTyres = ThroneTyres.new()
var _step_reach: Vector2 = Vector2.ZERO
var _parked: bool = false
var _paintwork: ShaderMaterial
var _footprint: float = 0.0


static func attach(king: KingBodyView) -> void:
	if DisplayServer.get_name() == "headless" or not LaunchArgs.on("--throne-n41"):
		return
	if ViewMode.shared().has_lift() and not king.car_shell.is_valid():
		var stage: ThroneStage = ThroneStage.new()
		king.add_child(stage)
		king.car_shell = stage.paint


func _ready() -> void:
	size = Vector2i(RES, RES)
	own_world_3d = true
	transparent_bg = true
	msaa_3d = Viewport.MSAA_2X
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.size = SPAN_M
	add_child(_camera)
	_camera.current = true
	_paintwork = ThroneModel.finish()
	_body = _mount(ThroneModel.coach())
	_boards = _mount(ThroneModel.chassis())
	var slide: ArrayMesh = ThroneModel.slide()
	for i: int in 2:
		var step: MeshInstance3D = _mount(slide)
		step.visible = false
		_slides.append(step)
	var wheel: ArrayMesh = ThroneModel.wheel()
	for i: int in 4:
		_wheels.append(_mount(wheel))


func _mount(geometry: ArrayMesh) -> MeshInstance3D:
	var part: MeshInstance3D = MeshInstance3D.new()
	part.mesh = geometry
	part.material_override = _paintwork
	add_child(part)
	return part


## The same height-proportional shift as the painted stack. Keep the hub axle out of it.
static func suspension(heading: float, shift_px: Vector2) -> Basis:
	var frame: Basis = Basis(Vector3.UP, -heading)
	var travel: Vector2 = shift_px / (BossView.INK_PX_PER_M * KingCarStack.ROOF_M)
	frame.y = Vector3(travel.x, 1.0, travel.y)
	return frame.scaled(ELEVATION)


static func film_size(view: ViewMode) -> Vector2:
	return view.ground_of(Vector2.ONE * SPAN_M * BossView.INK_PX_PER_M)


static func camera_pose(view: ViewMode) -> Transform3D:
	var pitch: float = deg_to_rad(view.pitch_deg)
	return Transform3D(Basis(Vector3.RIGHT, -pitch), Vector3(0, sin(pitch), cos(pitch)) * SPAN_M)


## The sprung part begins at the sill. Its lower seam stays on the chassis and
## the roof still travels the full distance of the King's printed rig.
static func carriage(heading: float, shift_px: Vector2) -> Transform3D:
	var roof: float = KingCarStack.ROOF_M
	var frame: Basis = suspension(heading, shift_px * roof / (roof - ThroneModel.SILL_M))
	var pivot: Vector3 = Vector3.UP * ThroneModel.SILL_M
	return Transform3D(frame, pivot * ELEVATION - frame * pivot)


func paint(ci: KingBodyView, at: Vector2, heading: float) -> void:
	var view: ViewMode = ViewMode.shared()
	var riding: bool = KingBeats.riding(ci.fight)
	var camera: Transform3D = camera_pose(view)
	var ppm: float = ci.get_global_transform_with_canvas().x.length() * BossView.INK_PX_PER_M
	set_print_scale(ppm)
	var shift: Vector2 = KingCarWalls.sway if riding else Vector2.ZERO
	var shell: Transform3D = carriage(heading, shift)
	if riding or not _parked or camera != _camera.transform or shell != _body.transform:
		_camera.transform = camera
		_body.transform = shell
		var marks: Array[Vector3] = []
		if riding and ci._rigs != null:
			marks = ci._rigs.rider_marks()
		set_steps(heading, reach(at, heading, marks))
		if riding:
			_tyres.track(ci.fight.body.pos, heading, ci.fight.now())
		else:
			_tyres.stop()
		for i: int in 4:
			_wheels[i].transform = axle(i, heading, _tyres.roll[i], _tyres.steer[i])
		render_target_update_mode = SubViewport.UPDATE_ONCE
	_parked = not riding
	ci.draw_set_transform(at, heading, Vector2.ONE)
	ThroneShadow.paint(ci, view, heading, shift, _step_reach)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_ink(ci, at, view)


## Sample the silhouette in screen directions, then draw the unmodified colour on top.
func draw_ink(ci: CanvasItem, at: Vector2, view: ViewMode) -> void:
	var span: Vector2 = film_size(view)
	var tex: Texture2D = get_texture()
	var origin: Vector2 = at - span * 0.5
	for i: int in 8:
		var dir: Vector2 = Vector2.from_angle(float(i) * PI / 4.0)
		var offset: Vector2 = view.ground_of(dir * KingCarWalls.INK_PX)
		ci.draw_texture_rect(tex, Rect2(origin + offset, span), false, BossView.INK_INK)
	ci.draw_texture_rect(tex, Rect2(origin, span), false)


func set_print_scale(ppm: float) -> void:
	var width: float = clampf(float(RES) / (SPAN_M * maxf(ppm, 1.0)), 1.0, 3.0)
	if not is_equal_approx(width, _footprint):
		_footprint = width
		_paintwork.set_shader_parameter(&"footprint", width)
		_parked = false


static func axle(i: int, heading: float, roll: float, steer: float = 0.0) -> Transform3D:
	var centre: Vector2 = KingCarSway.wheel(Vector2.ZERO, Vector2.from_angle(heading), i)
	var turn: Basis = Basis(Vector3.UP, -heading - steer) * Basis(Vector3.BACK, roll)
	return Transform3D(turn, Vector3(centre.x, RADIUS, centre.y)).scaled(ELEVATION)


## The two boards move independently. Ignore the pair pushing behind the rear axle.
## Read the visible rider positions so a crouch, loss of a rider or an interrupted
## lean works without a second copy of the fight's state machine.
static func reach(at: Vector2, heading: float, marks: Array[Vector3]) -> Vector2:
	var pair: Vector2 = Vector2.ZERO
	for mark: Vector3 in marks:
		var local: Vector2 = (
			(Vector2(mark.x, mark.y) - at).rotated(-heading) / BossView.INK_PX_PER_M
		)
		if local.x < 0.0:
			continue
		var extra: float = absf(local.y) - absf(KingRigs.RIDERS[2].y)
		var side: int = 0 if local.y > 0 else 1
		pair[side] = clampf(extra - 0.015, 0.0, KingRiderTells.LEAN_OUT_M)
	return pair


func set_steps(heading: float, pair: Vector2) -> void:
	_step_reach = pair
	_boards.basis = suspension(heading, Vector2.ZERO)
	for i: int in 2:
		_slides[i].visible = pair[i] > 0.0
		if _slides[i].visible:
			var frame: Basis = _boards.basis
			if i == 1:
				frame.z = -frame.z
			_slides[i].transform = Transform3D(frame, frame.z * pair[i])
