class_name DeliveryStage
extends Node3D
## Single live simulation shared by all art studies. Only the stage and surface treatments change.
@export var treatment: GDScript
@export var comic: bool = false
var duel: DeliveryDuel = DeliveryDuel.new()
var camera: DeliveryCamera = DeliveryCamera.new()
var kit: DeliveryKit = DeliveryKit.new()
var worker: DeliveryWorker = DeliveryWorker.new()
var hub: DeliveryHub = DeliveryHub.new()
var style: Node3D
var fx: DeliveryFx = DeliveryFx.new()
var intro: DeliveryIntro = DeliveryIntro.new()
var hud: DeliveryHud = DeliveryHud.new()
var audio: DeliverySound
var preview: bool = false
var demo: bool = false


func _ready() -> void:
	PlayerActions.shipped(true).install()
	PlayerSettings.shared().apply()
	get_viewport().msaa_3d = Viewport.MSAA_4X
	add_child(camera)
	add_child(worker)
	add_child(hub)
	add_child(fx)
	if preview:
		duel.tick = 159
	else:
		duel.approach = DeliveryDuel.ARRIVAL
		InputTap.mount(get_tree())
		@warning_ignore("return_value_discarded")
		PlayerActions.install_menu_pad()
		audio = DeliverySound.new()
		add_child(audio)
		if not demo:
			add_child(DeliveryPause.new())
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	layer.add_child(intro)
	hud.comic = comic
	layer.add_child(hud)
	layer.visible = not preview
	worker.setup(kit)
	hub.setup(kit)
	var deck: MeshInstance3D = MeshInstance3D.new()
	var surface: PlaneMesh = PlaneMesh.new()
	surface.size = Vector2(54, 54)
	deck.mesh = surface
	add_child(deck)
	var instance: Variant = treatment.new()
	if instance is Node3D:
		style = instance
	add_child(style)
	@warning_ignore("return_value_discarded")
	style.call(&"setup", deck, kit.armor, camera)
	_pose()


func _physics_process(_delta: float) -> void:
	if preview:
		return
	if not demo and duel.ended() and Input.is_action_just_pressed(&"ui_accept"):
		get_tree().reload_current_scene.call_deferred()
		return
	if demo:
		DeliveryPilot.step(duel)
	else:
		var stick: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
		var yaw: float = -atan2(camera.back.x, camera.back.y)
		duel.step(stick.rotated(yaw * smoothstep(43., 156., duel.tick)), _actions())
	_pose()


func _actions() -> int:
	var buttons: int = 0
	if Input.is_action_pressed(&"fire") or Input.is_action_pressed(&"melee"):
		buttons |= DeliveryDuel.STRIKE
	if Input.is_action_just_pressed(&"guard"):
		buttons |= DeliveryDuel.GUARD
	if Input.is_action_just_pressed(&"dash") or Input.is_action_just_pressed(&"roll"):
		buttons |= DeliveryDuel.DODGE
	if Input.is_action_just_pressed(&"sprint"):
		buttons |= DeliveryDuel.JUMP
	if Input.is_action_just_pressed(&"interact"):
		buttons |= DeliveryDuel.OHM
	return buttons


func _pose() -> void:
	worker.animate(duel)
	hub.animate(duel)
	camera.animate(duel)
	intro.update(duel, camera)
	worker.visible = duel.tick >= DeliveryIntro.CUT
	hub.visible = worker.visible
	fx.visible = worker.visible
	fx.animate(duel, worker, hub)
	hud.update(duel)
	if not preview:
		audio.play(duel)
	else:
		camera.rotate_y(.16)
	kit.armor[0].set_shader_parameter(&"flash", smoothstep(27, 36, duel.hurt))
	kit.armor[0].set_shader_parameter(&"powered", minf(1, duel.parry + duel.dodge + duel.burst))
	kit.armor[1].set_shader_parameter(&"flash", smoothstep(6, 10, duel.recoil))
	kit.armor[2].set_shader_parameter(&"powered", minf(1, duel.returning))
	@warning_ignore("return_value_discarded")
	style.call(&"update", duel)
