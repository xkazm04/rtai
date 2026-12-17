class_name RewireVault09
extends Node3D
## Assembled once in runs where the player takes a Vault Key.
const STAGE = RewireClock09.Stage
const CARD = RewireShoe09.Card
var frame: MeshInstance3D
var door: MeshInstance3D
var wheel: MeshInstance3D
var key: MeshInstance3D
var lights: Array[MeshInstance3D] = []
var _issued: int
var _turn: float
var _old: int
var _target: float
var _paint: ShaderMaterial


func _build(d: RewireClock09, mat: ShaderMaterial) -> void:
	_issued = d.tick
	_paint = mat.duplicate() as ShaderMaterial
	frame = RewireStrongbox09.new().frame().mount(self, _paint)
	door = RewireStrongbox09.new().gate().mount(frame, _paint, Vector3(-.583, 0, .487))
	wheel = RewireStrongbox09.new().lock().mount(door, _paint, Vector3(.578, 0, .17))
	key = RewireStrongbox09.new().key().mount(self, _paint)
	@warning_ignore("return_value_discarded")
	RewireStrongbox09.new().coins().mount(frame, _paint)
	for i: int in 3:
		var lamp := RewireMetal09.new()
		lamp.box(Vector3.ZERO, Vector3(.138, .079, .063), lamp.SPARK)
		lights.append(lamp.mount(frame, _paint, Vector3(.244 * (i - 1), .472, .398)))


func pose(d: RewireClock09, hero: RewireCourier09) -> void:
	if not frame:
		if not d.shoe.additions.has(CARD.KEY):
			return
		_build(d, hero.paint)
	var t: float = d.tick - _issued
	var done: bool = d.stage == STAGE.END and d.vault >= 3 and d.hp > 0
	var final: float = smoothstep(0., 29., d.age) if done else 0.
	var swing: float = sin(t * .038)
	frame.position = Vector3(-8.31 + swing * .068, 1.17 + .045 * cos(t * .059), .7)
	frame.position.x += 8.31 * final
	frame.position.y += 2.1 * (1. - smoothstep(0., 31., t)) - .22 * final
	frame.rotation = Vector3(.072, .129 * swing, .021 * cos(t * .06))
	frame.scale = Vector3.ONE * (1. + final * .557)
	door.rotation.y = -1.846 * smoothstep(.561, 1., final)
	if d.vault != _old:
		_old = d.vault
		_target += TAU / 3.
	_turn = lerpf(_turn, _target, .189)
	wheel.rotation.z = -_turn
	for i: int in 3:
		lights[i].visible = i < d.vault
	_paint.set_shader_parameter(&"powered", .083 * (_target - _turn) + .241 * final)
	_paint.set_shader_parameter(&"flash", .0)
	key.visible = d.stage == STAGE.PLAY and d.card == CARD.KEY and d.age >= 10
	if key.visible:
		_insert(d, hero)


func _insert(d: RewireClock09, hero: RewireCourier09) -> void:
	var t: float = d.age - d.contact
	var u: float = smoothstep(-39., 0., t)
	var pull: float = smoothstep(13., 29., t)
	var socket: Vector3 = wheel.to_global(Vector3(0, 0, .152))
	var begin: Vector3 = hero.fist()
	var pos: Vector3 = begin.lerp(socket, u)
	pos.y += sin(PI * u) * .46
	pos.z += sin(PI * u) * .651 + pull * .911
	key.global_position = pos
	key.rotation = Vector3(0, smoothstep(.53, 1., u) * 1.449, -_turn)
	key.scale = Vector3.ONE * maxf(.001, (1. - pull) * smoothstep(0., .157, u))
