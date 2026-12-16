class_name RewireTheatre09
extends Node3D
## Screen-space table, orthographic actors and commands share a 1280 × 800 design space.
const SIZE := Vector2(1280, 800)
const UNIT: float = 112.
const ENAMEL = preload("res://dev/servo3d/express/enamel.gdshader")
const STAGE = RewireClock09.Stage
var courier := RewireCourier09.new()
var dealer := RewireDealer09.new()
var lens := Camera3D.new()
var vault := RewireVault09.new()
var sun := DirectionalLight3D.new()
var art := RewireFloor09.new()
var front := CanvasLayer.new()
var rear := CanvasLayer.new()
var calm: bool
var _payout := RewirePayout09.new()
var _prior: Camera3D
var _aliasing: Viewport.MSAA
var _aa: Viewport.ScreenSpaceAA
var _scale: float = 1.
var _corner: Vector2
var _window: Vector2
var _pulse: float
var _fov: float = 1.


func _ready() -> void:
	_prior = get_viewport().get_camera_3d()
	_aliasing = get_viewport().msaa_3d
	get_viewport().msaa_3d = Viewport.MSAA_4X
	_aa = get_viewport().screen_space_aa
	get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	calm = PlayerSettings.shared().reduced_motion
	rear.layer = -1
	front.layer = 3
	add_child(rear)
	rear.add_child(art)
	add_child(lens)
	lens.current = true
	lens.projection = Camera3D.PROJECTION_ORTHOGONAL
	lens.keep_aspect = Camera3D.KEEP_HEIGHT
	lens.position = Vector3(0, .894, 12)
	lens.look_at(Vector3(0, -.392, 0))
	_rig()
	add_child(front)
	_resize()


func _rig() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_CANVAS
	env.background_canvas_max_layer = -1
	env.glow_enabled = true
	env.glow_intensity = .499
	env.glow_bloom = .081
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	add_child(sun)
	sun.rotation_degrees = Vector3(-43, -32, 0)
	sun.light_energy = .94
	var kit := DuelKit3D.new()
	for material: ShaderMaterial in kit.armor:
		material.shader = ENAMEL
	add_child(courier)
	courier.build(kit)
	add_child(dealer)
	dealer.position = Vector3(3.19, 0, 0)
	dealer.build(kit.armor[1])
	add_child(vault)
	add_child(_payout)
	_payout.build(dealer, calm)


func _exit_tree() -> void:
	get_viewport().msaa_3d = _aliasing
	get_viewport().screen_space_aa = _aa
	if is_instance_valid(_prior) and _prior.is_inside_tree():
		_prior.make_current()


func _resize() -> void:
	_window = get_viewport().get_visible_rect().size
	_scale = minf(_window.x / SIZE.x, _window.y / SIZE.y)
	_corner = (_window - SIZE * _scale) * .5
	front.scale = Vector2.ONE * _scale
	rear.scale = front.scale
	front.offset = _corner
	rear.offset = _corner
	art.span = _window / _scale


func project(world: Vector3) -> Vector2:
	return (lens.unproject_position(world) - _corner) / _scale


func point(pixel: Vector2) -> Vector2:
	return (pixel - _corner) / _scale


func pose(d: RewireClock09) -> void:
	if _window != get_viewport().get_visible_rect().size:
		_resize()
	courier.pose(d)
	dealer.pose(d)
	_payout.pose(d, courier, dealer)
	vault.pose(d, courier)
	if d.shoe.night != art.night:
		_swap(d.shoe.night)
	var impact: bool = d.stage in [STAGE.PLAY, STAGE.REPLY] and d.age == d.contact
	_pulse = 1. if impact else move_toward(_pulse, 0., .079)
	var focused: bool = d.stage in [STAGE.PLAY, STAGE.REPLY]
	_fov = lerpf(_fov, 1.043 if focused and not calm else 1., .084)
	lens.size = _window.y / (_scale * UNIT * _fov)
	lens.h_offset = .042 * _pulse * cos(d.tick * 1.721) if not calm else 0.
	lens.v_offset = .031 * _pulse * sin(d.tick * 1.389) if not calm else 0.
	art.hero = project(courier.position * Vector3(1, 0, 1))
	art.lift = courier.position.y
	art.dealer = project(dealer.position)
	art.left = project(Vector3(-3.062, 0, 0))
	art.right = art.dealer
	art.cool = float(d.block > 0)
	art.heat = float(d.flipped)
	art.clock = d.tick * SimClock.TICK_DT
	art.flare = 0. if calm else _pulse * _pulse
	art.queue_redraw()


func _swap(night: bool) -> void:
	art.night = night
	sun.rotation_degrees = Vector3(-61, -21, -8) if night else Vector3(-43, -32, 0)
	sun.light_energy = .565 if night else .94
