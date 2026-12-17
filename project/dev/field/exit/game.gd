extends Node3D
## Last Exit. The field host owns pause, retry and the clock.
var outcome: StringName = &""
var chase := ExitChase04.new()

var _path := preload("res://dev/field/exit/road_view.gd").new()
var _deck := ExitDeck04.new()
var _traffic := ExitTraffic04.new()
var _bay := preload("res://dev/field/exit/bay.gd").new()
var _crowd := preload("res://dev/field/exit/performers.gd").new()
var _sound := preload("res://dev/field/exit/engine.gd").new()
var _calm: bool = false
var _effects := preload("res://dev/field/exit/effects.gd").new()
var _hud := preload("res://dev/field/exit/hud.gd").new()
var _frame := preload("res://dev/field/exit/suspension.gd").new()
var _contact := preload("res://dev/field/exit/contact.gd").new()
var _treads := preload("res://dev/field/exit/skids.gd").new()
var _wreck := preload("res://dev/field/exit/wreck.gd").new()
var _sampling := preload("res://dev/field/lens.gd").new()
var _lens := preload("res://dev/field/exit/camera.gd").new()
var _paint := ShaderMaterial.new()


func _ready() -> void:
	_sampling.mount(get_window(), 1600. * 1000.)
	_calm = PlayerSettings.shared().reduced_motion
	add_child(_sound)
	add_child(_lens)
	add_child(_bay)
	_bay.build(_path)
	add_child(_crowd)
	_crowd.build(_path, _calm)
	add_child(_deck)
	add_child(_traffic)
	_deck.build(_path)
	_paint.shader = preload("res://dev/field/exit/lacquer.gdshader")
	_paint.set_shader_parameter(&"rust", preload("res://dev/field/exit/patina.png"))
	_paint.set_shader_parameter(&"city", preload("res://dev/field/exit/skyline_light.png"))
	_traffic.build(_path, chase, _paint)
	add_child(_frame)
	_frame.build(_paint)
	add_child(_treads)
	add_child(_contact)
	_contact.build(_path, _calm)
	add_child(_wreck)
	_wreck.build(_paint)
	_hud.chase = chase
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(_effects)
	_effects.path = _path
	_effects.calm = _calm
	_effects.build(_frame, _frame.coach, _lens, chase)
	layer.add_child(_hud)
	_sync()


func hide_capture_hud() -> void:
	_hud.hide()


func _exit_tree() -> void:
	_sampling.release()


func advance(pilot: bool) -> void:
	if outcome != &"":
		return
	var control: Vector3 = chase.pilot() if pilot else controls(InputDevice.shared().pad)
	var horn: bool = chase.drivers.horn(chase) if pilot else Input.is_action_just_pressed(&"car")
	outcome = chase.advance(control, horn)
	_sync()


func report() -> Dictionary:
	return {
		"place": chase.rivals.place,
		"spinouts": chase.rivals.spinouts,
		"rollovers": chase.rivals.flips,
		"overtakes": chase.rivals.overtakes,
		"crowd_hits": chase.crowd.hits,
		"run_over": chase.crowd.crushed,
		"rival_hits": chase.crowd.rival_hits,
		"horns": chase.crowd.horns,
		"first_horn": chase.crowd.first_horn,
		"first_wheel_hit": chase.crowd.first_wheel_hit,
		"crowns": chase.collected,
		"crowd_dodges": chase.crowd.dodges,
		"parcels": chase.collected,
		"target": ExitChase04.PACKETS,
		"distance_m": roundi(chase.s),
		"gap_m": roundi(chase.truck - chase.s),
		"collisions": chase.struck,
		"drift_boosts": chase.slides,
		"slip_ticks": chase.style,
		"near_misses": chase.passes,
		"tugs_wrecked": chase.smashed,
		"rail_scuffs": chase.scuffs,
		"jumps": chase.jumps,
		"avoided": chase.dodged,
		"boosts": chase.boosts,
		"fork": chase.bridge,
		"manifest": chase.collected >= ExitChase04.PACKETS,
		"tail": chase.truck - chase.s <= ExitChase04.TAIL
	}


static func controls(pad: bool) -> Vector3:
	var x: float = Input.get_axis(&"move_left", &"move_right")
	var y: float = Input.get_axis(&"move_down", &"move_up")
	# Let a pad driver take the whole steering range without sacrificing throttle.
	if pad:
		x = signf(x) * pow(maxf(0., (absf(x) - .08) / .92), 1.21)
	var pedals: float = Input.get_axis(&"guard", &"fire")
	if absf(pedals) > .08:
		y = pedals
	if Input.is_action_pressed(&"interact"):
		y = 1.
	if Input.is_action_pressed(&"melee"):
		y = -1.
	return Vector3(x, y, float(Input.is_action_pressed(&"handbrake")))


func _sync() -> void:
	_paint.set_shader_parameter(&"run", chase.s * .321)
	_frame.sync(_path, chase, _calm)
	_traffic.sync(chase)
	_treads.sync(chase, _frame)
	_wreck.sync(chase, _path.frame(chase.s, chase.route, chase.x), _calm)
	_deck.pavement.set_shader_parameter(&"buggy", _frame.position - Vector3.UP * chase.lift * .78)
	_deck.pavement.set_shader_parameter(&"axle", _frame.basis.x)
	_deck.pavement.set_shader_parameter(&"brake", maxf(chase.grip.pedal, .41 * chase.grip.hand))
	_deck.pavement.set_shader_parameter(&"pink_car", _traffic.pink.position)
	_deck.pavement.set_shader_parameter(&"cyan_car", _traffic.cyan.position)
	_line()
	_bay.sync(chase)
	_crowd.sync(chase)
	_contact.sync(chase)
	_hud.sync()
	_lens.follow(_path.frame(chase.s, chase.route, chase.x), chase, _calm)
	_effects.sync()
	_sound.sync(chase)


func _line() -> void:
	var target := Vector4(chase.s, chase.x, chase.s + 40., 0.)
	var schedule: ExitFreight04 = chase.freight
	for i: int in range(schedule.next, schedule.items.size()):
		var d: ExitFreight04.Drop = schedule.items[i]
		if d.s < chase.s + 8. or d.side != chase.route:
			continue
		if d.kind in [ExitFreight04.Kind.BLOCK, ExitFreight04.Kind.TUG]:
			continue
		target.z = maxf(chase.s + .1, d.s)
		target.w = d.x
		break
	_deck.pavement.set_shader_parameter(&"line", target)
	var age: int = chase.crowd.RELOAD - chase.crowd.horn
	_deck.pavement.set_shader_parameter(&"horn", float(age) if not _calm else 120.)
