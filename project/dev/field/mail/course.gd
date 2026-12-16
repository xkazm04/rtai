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
var _racks: Dictionary[int,MeshInstance3D] = {}
var _icons: Dictionary[int,MeshInstance3D] = {}
var _beam := MailHanger.new().build()
var _label := MailHanger.new().emblem()


func _ready() -> void:
	var normal := MailLoop.new().build(false)
	var express := MailLoop.new().build(true)
	var hanger := MailLoop.new().build(false, true)
	_mat.set_shader_parameter(&"grit", 2.4)
	_mat.set_shader_parameter(&"light_power", 1.94)
	_face.size = Vector2(34., 34.)
	for i: int in MailChart.STOPS.size():
		_install(normal, i, false)
		if MailChart.FORKS.has(i):
			_install(express, i, true)
		if i in MailChart.VIOLET:
			_install(hanger, i, false, true)


func _install(model: Mesh, i: int, gold: bool, hatch: bool = false) -> void:
	var p := MailChart.under(i) if hatch else MailChart.target(i, gold)
	var obj := MailMetal.mount(self, model, _mat, p)
	obj.scale = Vector3.ONE * MailChart.radius(i, gold) * .1
	obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tint := Vector3(1., .633, .04) if gold else Vector3(.093, 1., .798)
	if hatch:
		tint = Vector3(1., .31, .913)
		obj.scale = Vector3.ONE * MailChart.HATCH * .1
		var rack := MailMetal.mount(self, _beam, _mat, p)
		rack.visibility_range_end = 387.
		_racks[_rings.size()] = rack
		_icons[_rings.size()] = MailMetal.mount(self, _label, _mat, p)
	var effect := ShaderMaterial.new()
	effect.shader = preload("signal.gdshader")
	effect.set_shader_parameter(&"tint", tint)
	var hint := MailChart.xy(MailChart.target(i + 1) - p)
	effect.set_shader_parameter(&"heading", hint.angle())
	if i == MailChart.STOPS.size() - 1 or hatch:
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
		if _icons.has(slot):
			_icon(slot, depth, t)
			_racks[slot].visible = obj.visible
		if not obj.visible:
			continue
		var i := _orders[slot]
		var s := 1. - smoothstep(425., 625., depth)
		var radius := MailChart.HATCH if _icons.has(slot) else MailChart.radius(i, _amber[slot])
		var pulse: float = 0.
		var dist := MailChart.xy(f.p - obj.position).length()
		var ease := aperture(dist, depth, radius)
		if i < f.index:
			if dist < radius + 1.:
				pulse = 1. - smoothstep(0., 7., -depth)
				ease = maxf(ease, clampf(-depth * .05, 0., .36))
		obj.scale = Vector3.ONE * maxf(.001, s + ease) * radius * .1
		if _racks.has(slot):
			_racks[slot].scale = Vector3.ONE * (1. + ease)
		_glow[slot].set_shader_parameter(&"near_gate", 1. if i == f.index else 0.)
		_glow[slot].set_shader_parameter(&"clearing", pulse)
		_glow[slot].set_shader_parameter(&"clock", t)


func _icon(slot: int, depth: float, t: float) -> void:
	var icon := _icons[slot]
	icon.visible = depth > 13. and depth < 264.
	if not icon.visible:
		return
	var grow := smoothstep(13., 31., depth) * (1. - smoothstep(158., 264., depth))
	icon.scale = Vector3.ONE * maxf(.001, grow)
	icon.position = _rings[slot].position + Vector3.UP * sin(t * 4.4) * .22
	icon.rotation = Vector3(.15, sin(t * 3.) * .28, cos(t * 3.47) * .073)


## The optical gate judges the center. Ease the hardware outward at the last
## moment so an off-center pass leaves room for the wingtips. Keep the
## mount open while the camera crosses the same plane behind the rider.
static func aperture(offset: float, depth: float, radius: float) -> float:
	if depth > 8. or offset > radius + 8.:
		return 0.
	var tail := smoothstep(-.8, 5., -depth)
	var clearance := 3.76 + tail * 3.43
	var widening := maxf(0., offset + clearance - radius)
	var on_axis := 1. - smoothstep(radius + 4., radius + 8., offset)
	return widening * on_axis * (1. - smoothstep(2.4, 8., depth)) / radius
