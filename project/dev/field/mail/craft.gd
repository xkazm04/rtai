class_name MailCraft
extends Node3D

var ride := MailRide.new()
var _hull: MeshInstance3D
var _plates: MeshInstance3D
var _head: MeshInstance3D
var _body: MeshInstance3D
var _bar: MeshInstance3D
var _lamps: Array[MeshInstance3D] = []
var _arms: Array[MailGrip] = []
var _flaps: Array[MeshInstance3D] = []
var _paint := MailMetal.enamel(true)
var _passenger := MailPassenger.new()
var _spoilers := MailSpoilers.new()
var _scarf := MailScarf.new()


func _ready() -> void:
	_paint.set_shader_parameter(&"grit", 24.)
	_hull = MailMetal.mount(self, MailAirframe.new().build(), _paint)
	_body = MailMetal.mount(self, MailRivet.new().body(), _paint)
	_head = MailMetal.mount(self, MailRivet.new().head(), _paint)
	add_child(_spoilers)
	add_child(_passenger)
	add_child(_scarf)
	_scarf.setup(_paint)
	var bar := MailMetal.new()
	bar.drum(Vector3.ZERO, .044, .847, bar.TIRES, bar.AXLE)
	bar.box(Vector3.DOWN * .113, Vector3(.104, .271, .096), bar.SLATE)
	_bar = MailMetal.mount(self, bar.finish(), _paint)
	_plates = MailMetal.mount(self, MailAirframe.new().registration(), _paint)
	_plates.visible = false
	var lamp := MailRivet.new().eye()
	for s: float in [-1., 1.]:
		_lamps.append(MailMetal.mount(_head, lamp, _paint, Vector3(.121 * s, -.019, -.36)))
		var part := MailAirframe.new().aileron(s)
		_flaps.append(MailMetal.mount(self, part, _paint, Vector3(1.405 * s, .061, .389)))
		var arm := MailGrip.new()
		_arms.append(arm)
		add_child(arm)
		arm.setup(s, _paint)


func pose(f: MailFlight, look: Vector2, hit: float, spin: float, calm: bool) -> void:
	ride.advance(f, look, hit, spin, calm)
	_plates.visible = spin > .18
	_body.transform = ride.body
	_head.transform = ride.head
	_bar.position = ride.yoke
	_bar.basis = Basis(Quaternion(Vector3.RIGHT, ride.hand(-1.).direction_to(ride.hand(1.))))
	_scarf.advance(ride)
	_spoilers.advance(f, ride, calm)
	_passenger.advance(f, ride, calm)
	for i: int in 2:
		var s := 2. * i - 1.
		_arms[i].place(ride)
		var wink := 1. - smoothstep(2., 6., absf(f.tick - 17.))
		_lamps[i].scale.y = 1. - wink * .872 if i == 1 and not calm else 1.
		var flap := -f.bank.y * .372 + f.bank.x * .388 * s
		_flaps[i].rotation.x = flap - ride.brake * .66 + ride.thrust * .138 + ride.recoil * .763 * s
	_paint.set_shader_parameter(&"pulse", hit + spin * .208)
