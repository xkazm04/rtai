class_name DuelStage3D
extends Node3D
## Compose a boss with one style. A direct scene or test may override either selection.
@export var boss_id: StringName
@export var art: StringName
var duel: DuelState3D
var camera: DuelCamera3D = DuelCamera3D.new()
var kit: DuelKit3D = DuelKit3D.new()
var worker: DuelWorker3D = DuelWorker3D.new()
var rig: DuelRig3D
var style: DuelStyle3D
var fx: DuelFx3D = DuelFx3D.new()
var intro: DuelIntro3D = DuelIntro3D.new()
var hud: DuelHud3D = DuelHud3D.new()
var audio: DuelSound3D
var preview: bool = false
var demo: bool = false
var _menu: DuelPause3D
var _prior_msaa: Viewport.MSAA


func _ready() -> void:
	_select()
	camera.rig = rig
	_prior_msaa = get_viewport().msaa_3d
	get_viewport().msaa_3d = Viewport.MSAA_4X
	add_child(camera)
	add_child(worker)
	add_child(rig)
	add_child(fx)
	if preview:
		duel.tick = 159
	else:
		PlayerActions.shipped(true).install()
		PlayerSettings.shared().apply()
		duel.approach = DuelState3D.ARRIVAL
		InputTap.mount(get_tree())
		@warning_ignore("return_value_discarded")
		PlayerActions.install_menu_pad()
		audio = DuelSound3D.new()
		add_child(audio)
		if not demo:
			duel.show_areas = SettingsStore.shared().b(&"hud_boss_areas")
			duel.show_timing = SettingsStore.shared().b(&"hud_boss_timing")
			_menu = DuelPause3D.new()
			_menu.state = duel
			hud.drill = _menu.drill
			add_child(_menu)
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	layer.add_child(intro)
	hud.lettering = style.make_lettering()
	layer.add_child(hud)
	layer.visible = not preview
	worker.setup(kit)
	rig.setup(kit)
	intro.rig = rig
	_mount()
	_pose()


func _exit_tree() -> void:
	get_viewport().msaa_3d = _prior_msaa


func _select() -> void:
	if boss_id.is_empty():
		boss_id = DuelCatalog3D.selected_boss
		if art.is_empty():
			art = DuelCatalog3D.selected_art
	duel = DuelState3D.new(boss_id)
	if art.is_empty():
		art = duel.score.style
	rig = DuelCatalog3D.rig_for(duel.score.rig)
	style = DuelCatalog3D.style_for(art)


func _mount() -> void:
	style.rig = rig
	style.hero = worker
	style.lens = camera
	style.preview = preview
	var deck: MeshInstance3D = MeshInstance3D.new()
	var surface: PlaneMesh = PlaneMesh.new()
	surface.size = Vector2(54, 54)
	deck.mesh = surface
	add_child(deck)
	add_child(style)
	style.setup(deck, kit.armor, camera)


func _physics_process(_delta: float) -> void:
	if preview:
		return
	if not demo and duel.ended() and Input.is_action_just_pressed(&"ui_accept"):
		get_tree().reload_current_scene.call_deferred()
		return
	if demo:
		advance_pilot()
		return
	var study: DuelDrill3D = _menu.drill
	var active: DuelState3D = study.current if study.current else _menu.state
	if duel != active:
		camera.face(active)
		duel = active
	var stick: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	var yaw: float = -atan2(camera.back.x, camera.back.y)
	stick = stick.rotated(yaw * smoothstep(43., 156., duel.tick))
	if study.current:
		study.step(stick, _actions())
		if study.current != duel:
			duel = study.current
			camera.face(duel)
	else:
		duel.step(stick, _actions())
	_pose()


func advance_pilot() -> void:
	DuelPilot3D.step(duel)
	_pose()


func _actions() -> int:
	var buttons: int = 0
	if Input.is_action_pressed(&"fire") or Input.is_action_pressed(&"melee"):
		buttons |= DuelState3D.STRIKE
	if Input.is_action_just_pressed(&"guard"):
		buttons |= DuelState3D.GUARD
	if Input.is_action_just_pressed(&"dash") or Input.is_action_just_pressed(&"roll"):
		buttons |= DuelState3D.DODGE
	if Input.is_action_just_pressed(&"sprint"):
		buttons |= DuelState3D.JUMP
	if Input.is_action_just_pressed(&"interact"):
		buttons |= DuelState3D.OHM
	return buttons


func _pose() -> void:
	worker.animate(duel)
	rig.animate(duel)
	camera.animate(duel)
	intro.update(duel, camera)
	worker.visible = duel.tick >= DuelIntro3D.CUT
	rig.visible = worker.visible
	fx.visible = worker.visible
	fx.animate(duel, worker, rig)
	if not preview:
		hud.update(duel)
		audio.play(duel)
	else:
		camera.rotate_y(.16)
	kit.armor[0].set_shader_parameter(&"flash", smoothstep(27, 36, duel.hurt))
	kit.armor[0].set_shader_parameter(&"powered", minf(1, duel.parry + duel.dodge + duel.burst))
	kit.armor[1].set_shader_parameter(&"flash", smoothstep(6, 10, duel.recoil))
	kit.armor[2].set_shader_parameter(&"powered", minf(1, duel.returning))
	style.update(duel)
