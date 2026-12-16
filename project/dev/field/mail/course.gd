class_name MailCourse
extends Node3D
## Ring props and their projected turn arrows. Gold routes share their
## checkpoint plane and always point back toward the main lane.

var _rings: Array[MeshInstance3D] = []
var _glow: Array[ShaderMaterial] = []
var _orders: Array[int] = []
var _amber: Array[bool] = []
var _mat := MailMetal.enamel()
var _face := QuadMesh.new()


func _ready() -> void:
	var normal := MailLoop.new().build(false)
	var express := MailLoop.new().build(true)
	_mat.set_shader_parameter(&"grit", 2.4)
	_mat.set_shader_parameter(&"light_power", 1.94)
	_face.size = Vector2(34., 34.)
	for i: int in MailChart.STOPS.size():
		_install(normal, i, false)
		if MailChart.FORKS.has(i):
			_install(express, i, true)


func _install(model: Mesh, i: int, gold: bool) -> void:
	var p := MailChart.target(i, gold)
	var obj := MailMetal.mount(self, model, _mat, p)
	obj.scale = Vector3.ONE * MailChart.radius(i, gold) * .1
	obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tint := Vector3(1., .633, .04) if gold else Vector3(.093, 1., .798)
	var effect := ShaderMaterial.new()
	effect.shader = preload("signal.gdshader")
	effect.set_shader_parameter(&"tint", tint)
	var hint := MailChart.xy(MailChart.target(i + 1) - p)
	effect.set_shader_parameter(&"heading", hint.angle())
	if i == MailChart.STOPS.size() - 1:
		effect.set_shader_parameter(&"final_gate", 1.)
	var lamp := MailMetal.mount(obj, _face, effect, Vector3.BACK * .788)
	lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_orders.append(i)
	_rings.append(obj)
	_glow.append(effect)
	_amber.append(gold)


func update(f: MailFlight, t: float) -> void:
	for slot: int in _rings.size():
		var obj := _rings[slot]
		var depth := f.p.z - obj.position.z
		obj.visible = depth > -7. and depth < 625.
		if not obj.visible:
			continue
		var i := _orders[slot]
		var s := 1. - smoothstep(425., 625., depth)
		var radius := MailChart.radius(i, _amber[slot])
		var pulse: float = 0.
		var dist := MailChart.xy(f.p - obj.position).length()
		var ease := aperture(dist, depth, radius)
		if i < f.index:
			if dist < radius + 1.:
				pulse = 1. - smoothstep(0., 7., -depth)
				ease = maxf(ease, clampf(-depth * .05, 0., .36))
		obj.scale = Vector3.ONE * maxf(.001, s + ease) * radius * .1
		_glow[slot].set_shader_parameter(&"near_gate", 1. if i == f.index else 0.)
		_glow[slot].set_shader_parameter(&"clearing", pulse)
		_glow[slot].set_shader_parameter(&"clock", t)


## The optical gate judges the center. Ease the hardware outward at the last
## moment so a legal off-center pass still leaves room for the wingtips.
static func aperture(offset: float, depth: float, radius: float) -> float:
	if absf(depth) > 7. or offset > radius + 1.:
		return 0.
	var widening := maxf(0., offset + 3.44 - radius)
	return widening * (1. - smoothstep(2.4, 7., absf(depth))) / radius
