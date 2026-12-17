extends Node3D
## Cloudbreak. One command per decision and one optional timed input per cast.
var outcome: StringName = &""
var battle := CloudBattle03.new()
var carrier := CloudCarrier03.new()
var party: Array[CloudFighter03] = []
var enemy := CloudManta03.new()
var lens := CloudLens03.new()
var effects := CloudEffects03.new()
var trace := CloudTrace03.new()
var score := CloudScore03.new()
var hud := CloudHud03.new()
# A buffered event may become just_pressed one physics tick after delivery.
# A genuine new event always wins. Only suppress a second poll of the same edge.
var _previous_step: int
var _previous_confirm: bool
var _previous_click: bool
var _previous_swap: bool
var _step: int
var _swap: bool
var _prior: Camera3D
var _click: bool
var _confirm: bool
var _pointer := Vector2.INF
var _msaa: Viewport.MSAA
var _pilot := CloudPilot03.new()


func _ready() -> void:
	_prior = get_viewport().get_camera_3d()
	_msaa = get_viewport().msaa_3d
	get_viewport().msaa_3d = Viewport.MSAA_4X
	add_child(lens)
	lens.current = true
	lens.calm = PlayerSettings.shared().reduced_motion
	add_child(carrier)
	carrier.build(lens)
	add_child(enemy)
	enemy.build()
	for i: int in 3:
		var actor := CloudFighter03.new()
		add_child(actor)
		actor.build(i)
		party.append(actor)
	add_child(trace)
	trace.bind(party[0])
	add_child(effects)
	add_child(score)
	var layer := CanvasLayer.new()
	add_child(layer)
	hud.state = battle
	layer.add_child(hud)
	_pose()


func _exit_tree() -> void:
	get_viewport().msaa_3d = _msaa
	if is_instance_valid(_prior) and _prior.is_inside_tree():
		_prior.make_current()


func _pose() -> void:
	enemy.pose(battle)
	for bot: CloudFighter03 in party:
		var aim: Vector3 = enemy.prow.to_global(Vector3(0, 0, .53))
		if (
			bot.id == 1
			and battle.actor == 1
			and battle.kind == battle.Action.LINK
			and battle.stage == battle.Stage.CAST
		):
			var cast: float = (
				smoothstep(0, 18, battle.age)
				* (1. - smoothstep(battle.duration - 29, battle.duration, battle.age))
			)
			aim = aim.lerp(party[0].chest.global_position, cast)
		if (
			battle.actor == bot.id
			and battle.kind == battle.Action.SCRAP
			and battle.stage == battle.Stage.CAST
		):
			aim = enemy.collectors.outlet(bot.id)
		bot.pose(battle, aim)
	lens.pose(battle, party, enemy)
	carrier.drift(battle.tick * SimClock.TICK_DT, party)
	if not lens.calm:
		trace.update(battle)
	effects.update(battle, lens, party, enemy)
	hud.update(lens, party, enemy)


func advance(pilot: bool) -> void:
	if pilot:
		_pilot.decide(battle)
		battle.advance(_pilot.option, _pilot.tap)
	else:
		_input_tick()
	score.update(battle)
	outcome = battle.outcome
	_pose()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouse and not _click:
		_pointer = (event as InputEventMouse).position
	if event is InputEventJoypadMotion:
		return
	if event.is_action_pressed(&"fire"):
		_click = true
	elif event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"interact"):
		_confirm = true
	elif event.is_action_pressed(&"ui_left") or event.is_action_pressed(&"ui_right"):
		_swap = true
	elif event.is_action_pressed(&"move_up") or event.is_action_pressed(&"ui_up"):
		_step = -1
	elif event.is_action_pressed(&"move_down") or event.is_action_pressed(&"ui_down"):
		_step = 1


func _input_tick() -> void:
	var click: bool = _click or (not _previous_click and Input.is_action_just_pressed(&"fire"))
	var event_step: int = _step
	var pick: int = hud.pick(_pointer)
	var option: int = pick if _pointer.is_finite() or click else -1
	_poll_step()
	if _step:
		option = posmod(battle.cursor + _step, battle.COST.size())
	var accept: bool = (
		Input.is_action_just_pressed(&"ui_accept") or Input.is_action_just_pressed(&"interact")
	)
	var tap: bool = _confirm or (accept and not _previous_confirm)
	var flip: bool = (
		Input.is_action_just_pressed(&"ui_left") or Input.is_action_just_pressed(&"ui_right")
	)
	var change: bool = (
		_swap or (flip and not _previous_swap) or (click and pick == CloudRouteCard03.SWITCH)
	)
	tap = tap or (click and (pick >= 0 or battle.stage == battle.Stage.CAST))
	if _pointer.is_finite() or click:
		hud.mouse = true
	if _step or _confirm or _swap:
		hud.mouse = false
	var previous: bool = battle.flight.active
	battle.advance(option, tap, change)
	if battle.flight.active != previous:
		carrier.set_flare(battle.flight.active)
	_previous_step = event_step
	_previous_swap = _swap
	_previous_click = _click
	_previous_confirm = _confirm
	_swap = false
	_confirm = false
	_click = false
	_pointer = Vector2.INF
	_step = 0


func _poll_step() -> void:
	if (
		_step == 0
		and _previous_step != -1
		and (Input.is_action_just_pressed(&"move_up") or Input.is_action_just_pressed(&"ui_up"))
	):
		_step = -1
	elif (
		_step == 0
		and _previous_step != 1
		and (Input.is_action_just_pressed(&"move_down") or Input.is_action_just_pressed(&"ui_down"))
	):
		_step = 1


func report() -> Dictionary:
	var facts: Dictionary = {
		"turns": battle.turns,
		"links": battle.tuned,
		"volleys": battle.volleys,
		"hp": battle.hp,
		"attacks": battle.strikes,
		"covers": battle.guards,
		"perfect": battle.on_time,
		"taps": battle.taps,
		"retuned": battle.healed
	}
	if battle.salvage.ruined():
		facts["salvage"] = battle.salvage.taken
	if battle.flight.active:
		facts["flare"] = true
		facts["siphons"] = battle.flight.siphons
		facts["stolen"] = battle.flight.stolen
		facts["reclaimed"] = battle.flight.reclaimed
	return facts
