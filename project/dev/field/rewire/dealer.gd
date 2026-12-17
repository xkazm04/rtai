class_name RewireDealer09
extends Node3D
## Poses are evaluated from the live action and intent. Every card is a rigid body in the fan.
const STAGE = RewireClock09.Stage
const CARD = RewireShoe09.Card
var trunk: MeshInstance3D
var visor: MeshInstance3D
var eyes: Array[MeshInstance3D] = []
var shoulder: Array[MeshInstance3D] = []
var wrist: Array[MeshInstance3D] = []
var grip: Array[MeshInstance3D] = []
var fan: Array[MeshInstance3D] = []
var held: MeshInstance3D
var direction: float
var paint: ShaderMaterial
var _readying: float
var _strike: float
var _recoil: float
var _slump: float
var _shock: float
var _clock: float
var _victory: float


func build(coat: ShaderMaterial) -> void:
	paint = coat
	@warning_ignore("return_value_discarded")
	RewireRegister09.new().base().mount(self, paint)
	trunk = RewireRegister09.new().body().mount(self, paint, Vector3.UP * .372)
	visor = RewireRegister09.new().head().mount(trunk, paint, Vector3.UP * 1.104)
	for i: int in 2:
		var side: float = i * 2 - 1
		var eye := RewireRegister09.new().eye(side)
		eyes.append(eye.mount(visor, paint, Vector3(.19 * side, -.014, .394)))
		shoulder.append(RewireSleeve09.new().upper().mount(self, paint))
		wrist.append(RewireSleeve09.new().lower().mount(self, paint))
		grip.append(RewireSleeve09.new().palm(side).mount(self, paint))
	held = RewireSleeve09.new().ticket(true).mount(grip[0], paint, Vector3(0, .437, 0))
	for i: int in 6:
		fan.append(RewireSleeve09.new().ticket(false).mount(grip[1], paint))


func pose(d: RewireClock09) -> void:
	_clock = d.tick * .052
	var t: float = d.age - d.contact
	var own: float = float(d.stage == STAGE.REPLY)
	var direct: bool = d.stage == STAGE.PLAY and RewireShoe09.attacks(d.card)
	_readying = own * smoothstep(-58, -29, t) * (1. - smoothstep(-26, -6, t))
	_strike = own * smoothstep(-26, -7, t) * (1. - smoothstep(8., 39., t))
	var hit: bool = direct or (own > 0. and (d.flipped or d.backfire > 0))
	if own > 0. and t > 0:
		t -= mini(floori(t / d.AGAIN), d.HITS[d.index()] - 1) * d.AGAIN
	_recoil = float(hit) * sin(PI * clampf(t / 25., 0., 1.))
	_slump = float(d.stage == STAGE.END and d.hp > 0 and d.vault < 3) * smoothstep(0., 39., d.age)
	_victory = (
		float(d.stage == STAGE.END and (d.hp <= 0 or d.vault >= 3)) * smoothstep(0., 22., d.age)
	)
	_shock = float(d.card == CARD.BREAKER and direct) * _recoil
	_body(d)
	for i: int in 2:
		_hands(i, i * 2 - 1)
	_fan(d)
	var burning: float = 1. - smoothstep(0., 13., t)
	paint.set_shader_parameter(&"flash", burning * .612 * float(t >= 0 and hit))
	paint.set_shader_parameter(&"powered", float(d.flipped) * .96)


func _body(d: RewireClock09) -> void:
	rotation.y = direction * (.427 + .48 * _strike)
	var hum: float = sin(_clock)
	trunk.rotation.z = .174 * _readying - .18 * _strike - .227 * _recoil - .32 * _slump
	trunk.rotation.x = .062 + .047 * hum + .256 * _strike - .31 * _recoil + .48 * _slump
	trunk.rotation.y = -.051 + .241 * _readying - .339 * _strike
	trunk.position.y = .377 + .018 * hum - .118 * _slump
	trunk.rotation.z -= _shock * .362
	trunk.position.y -= _shock * .267
	trunk.position.x = -.212 * _recoil * direction
	visor.position.y = 1.104 + .035 * sin(_clock * .861) - .136 * _slump
	visor.rotation.z = .639 * _shock + .109 + .059 * hum - .348 * _recoil - .283 * _slump
	visor.rotation.y = -.18 + .08 * sin(.461 * _clock) + .153 * _strike
	visor.rotation.x = .044 * sin(_clock * .579) + .101 - .16 * _strike + .63 * _slump
	var blink: float = absf(sin(d.tick * .0114))
	for eye: MeshInstance3D in eyes:
		eye.scale.y = (
			(.11 + .89 * smoothstep(.03, .127, blink)) * (1. - .94 * _slump) + _recoil * .35
		)


func _hands(i: int, side: float) -> void:
	var sway: float = .06 * sin(_clock + .8 * side)
	var anchor: Vector3 = trunk.transform * Vector3(.531 * side, .449, 0)
	var goal := Vector3(.902 * side, 1.03 + sway, .665)
	var elbow := Vector3(.931 * side, .638 + sway, .187)
	if i == 0:
		goal += Vector3(-.02, .049, .12)
		goal += Vector3(.261, .394, -.289) * _readying + Vector3(-.471, -.112, .223) * _strike
		elbow += Vector3(.143, .462, -.211) * _readying + Vector3(-.19, .115, .114) * _strike
	else:
		goal += Vector3(.138, -.21, .04)
		goal += Vector3(.074, -.07, -.127) * _strike
	goal.y += .422 * _victory - .661 * _slump
	goal.x += .121 * side * _recoil
	elbow.y += .332 * _victory - .311 * _slump
	_link(shoulder[i], anchor, elbow, .374)
	_link(wrist[i], elbow, goal, .477)
	grip[i].position = goal
	grip[i].rotation = Vector3(.093, .169 * side + .211, side * .091 + sway + _slump * side * .738)


func _link(section: MeshInstance3D, a: Vector3, b: Vector3, span: float) -> void:
	section.position = a
	section.basis = Basis(Quaternion(Vector3.DOWN, (b - a).normalized()))
	section.scale = Vector3(1., a.distance_to(b) / span, 1.)


func _fan(d: RewireClock09) -> void:
	held.rotation.z = .139 + .061 * sin(_clock) + .181 * _readying
	held.visible = d.stage != STAGE.REPLY or d.age < d.contact - 19 or d.age > d.duration() - 17
	for i: int in fan.size():
		var angle: float = (float(i) - 2.5) * (.306 + .066 * sin(_clock * .754) + _slump * .113)
		var ray := Vector3(sin(angle), cos(angle), 0)
		fan[i].position = ray * (.409 + .055 * _strike) + Vector3(-.044, .064, -.09 + .025 * i)
		fan[i].rotation.z = -angle
