class_name RewireTheatre09
extends Node3D
## Screen-space table, orthographic actors and commands share a 1280 × 800 design space.
const SIZE := Vector2(1280, 800)
const STAGING = preload("res://dev/field/rewire/staging.gd")
const UNIT: float = STAGING.UNIT
const TILT: float = STAGING.TILT
const ENAMEL = preload("res://dev/servo3d/express/enamel.gdshader")
const STAGE = RewireClock09.Stage
var courier := RewireCourier09.new()
var dealer := RewireDealer09.new()
var lens := Camera3D.new()
var vault := RewireVault09.new()
var sun := DirectionalLight3D.new()
var circuit := RewireCircuit09.new()
var contact := preload("res://dev/field/rewire/contact.gd").new()
var art := RewireFloor09.new()
var front := CanvasLayer.new()
var rear := CanvasLayer.new()
var calm: bool
var _table := Node2D.new()
var _payout := RewirePayout09.new()
var _prior: Camera3D
var _aliasing: Viewport.MSAA
var _aa: Viewport.ScreenSpaceAA
var _scale: float = 1.
var _corner: Vector2
var _window: Vector2
var _pulse: float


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
	rear.add_child(_table)
	_table.add_child(circuit)
	contact.art = art
	contact.circuit = circuit
	_table.add_child(contact)
	add_child(lens)
	lens.current = true
	lens.projection = Camera3D.PROJECTION_ORTHOGONAL
	lens.keep_aspect = Camera3D.KEEP_HEIGHT
	var target := Vector3(0, (circuit.ORIGIN.y - SIZE.y * .5) / (UNIT * cos(TILT)), 0)
	lens.position = target + Vector3(0, sin(TILT), cos(TILT)) * 20.
	lens.look_at(target)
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
	var spread: Vector2 = STAGING.place(d, courier, dealer, calm)
	courier.pose(d)
	dealer.pose(d)
	circuit.update(d)
	contact.queue_redraw()
	_payout.pose(d, courier, dealer)
	vault.pose(d, courier)
	if d.shoe.night != art.night:
		_swap(d.shoe.night)
	var impact: bool = d.stage in [STAGE.PLAY, STAGE.REPLY] and d.age == d.contact
	_pulse = 1. if impact else move_toward(_pulse, 0., .079)
	_frame(d)
	art.hero = _table.to_local(project(courier.position * Vector3(1, 0, 1)))
	art.lift = courier.position.y
	art.dealer = _table.to_local(project(dealer.position * Vector3(1., 0., 1.)))
	art.left = _table.to_local(project(courier.anchor)) + spread
	art.right = art.dealer - spread
	art.cool = float(d.block > 0)
	art.heat = float(d.flipped)
	art.clock = d.tick * SimClock.TICK_DT
	art.flare = 0. if calm else _pulse * _pulse
	art.queue_redraw()


func _swap(night: bool) -> void:
	art.night = night
	sun.rotation_degrees = Vector3(-61, -21, -8) if night else Vector3(-43, -32, 0)
	sun.light_energy = .565 if night else .94


# The 3D camera changes scale and centre at the same time as the 2D
# projection of the mat. The framing settles before orders can be issued.
func _frame(d: RewireClock09) -> void:
	var zoom: float = 1.
	var shift := Vector2.ZERO
	if not calm and d.stage in [STAGE.PLAY, STAGE.REPLY]:
		var power: float = (
			smoothstep(0., 29., d.age) * (1. - smoothstep(d.duration() - 28., d.duration(), d.age))
		)
		var active: bool = (
			d.stage == STAGE.REPLY
			or RewireShoe09.attacks(d.card)
			or d.card in [RewireShoe09.Card.REWIRE, RewireShoe09.Card.MAGNET]
		)
		var a: Vector2 = circuit.cell(d.grid.hero)
		var b: Vector2 = circuit.cell(d.grid.house)
		if STAGING.moving_foe(d, calm):
			b = circuit.cell(d.grid.contact).lerp(b, smoothstep(0., 23., d.age - d.contact))
		var middle: Vector2 = a.lerp(b, .5) if active else a
		middle.y -= 72.
		var strength: float = .455 if active else .163
		strength = minf(strength, 357. / (absf(a.y - b.y) + 157.) - 1.)
		if d.stage == STAGE.PLAY and d.card == RewireShoe09.Card.KEY:
			strength = 0.
			power = 0.
		zoom += power * minf(strength, 220. / maxf(1., a.distance_to(b)))
		shift = (Vector2(640, 281) - SIZE * .5 - (middle - SIZE * .5) * zoom) * power
		shift += Vector2(cos(d.tick * 1.721), sin(d.tick * 1.389)) * 5. * _pulse
	elif d.stage == STAGE.END:
		var power: float = 1. if calm else smoothstep(0., 38., d.age)
		var middle: Vector3 = courier.anchor.lerp(dealer.position, .57)
		var ground := Vector2(middle.x, middle.z * sin(TILT))
		var screen: Vector2 = circuit.ORIGIN + ground * UNIT - SIZE * .5
		zoom += (.64 if d.vault >= 3 else .881) * power
		shift = (Vector2(0., -47.) - screen * zoom) * power
	_table.scale = Vector2.ONE * zoom
	_table.position = SIZE * .5 * (1. - zoom) + shift
	lens.size = _window.y / (_scale * UNIT * zoom)
	lens.h_offset = -shift.x / (UNIT * zoom)
	lens.v_offset = shift.y / (UNIT * zoom)
