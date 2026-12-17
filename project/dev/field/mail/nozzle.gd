class_name MailNozzle
extends RefCounted
## Nested irises, separate liner segments and a recessed turbine. The
## exhaust starts on the inner ring so the hardware stays readable at speed.

const SHELL := Color("555264")
const BRASS := Color("c09563")
const OXIDE := Color("912f40")
const RED := Color("fc3338")
const BLOOM := Color("ffd8ff")
const TEETH := 20
var _m: MailMetal


func build(m: MailMetal, p: Vector3) -> void:
	_m = m
	m.drum(p, .553, .151, m.TIRES, m.FACE)
	m.drum(p + Vector3.BACK * .114, .537, .071, BRASS, m.FACE)
	m.drum(p + Vector3.BACK * .181, .479, .084, m.CARBON, m.FACE)
	m.drum(p + Vector3.BACK * .23, .354, .067, RED, m.FACE)
	m.drum(p + Vector3.BACK * .281, .279, .043, BLOOM, m.FACE)
	m.drum(p + Vector3.BACK * .317, .173, .077, OXIDE, m.FACE)
	m.drum(p + Vector3.BACK * .354, .109, .054, BRASS, m.FACE)
	for i: int in TEETH:
		_leaf(p, i)
		_fin(p, i)


func _leaf(p: Vector3, index: int) -> void:
	var a := index * TAU / TEETH
	var b := a + TAU / TEETH * .953
	var left := Vector3(sin(a), cos(a), 0.)
	var right := Vector3(sin(b), cos(b), 0.)
	var base := p + Vector3.BACK * .158
	var rim := p + Vector3.BACK * (.678 if index % 2 else .699)
	var tone := _m.TIN if index % 2 else SHELL
	var l0 := base + left * .534
	var r0 := base + right * .534
	var l1 := rim + left * .427
	var r1 := rim + right * .427
	var l2 := rim + left * .369
	var r2 := rim + right * .369
	_m.quad(l0, r0, r1, l1, tone)
	_m.quad(l1, r1, r2, l2, BRASS if index % 4 == 2 else SHELL)
	_m.quad(l2, r2, r0 - right * .111, l0 - left * .111, OXIDE)
	_m.quad(l1, l2, l0 - left * .111, l0, _m.CARBON)
	var lip := (left + right) * .003
	_m.quad(l0 + lip, l0.lerp(r0, .117) + lip, l1.lerp(r1, .111) + lip, l1 + lip, _m.CARBON)
	lip *= 2.
	_m.quad(
		l0 + lip,
		r0 + lip,
		r0.lerp(r1, .139) + lip,
		l0.lerp(l1, .139) + lip,
		BRASS if index % 2 else _m.IRON
	)


func _fin(p: Vector3, index: int) -> void:
	var a := index * TAU / TEETH
	var d := Vector3(sin(a), cos(a), 0.)
	var v := Vector3(cos(a), -sin(a), 0.)
	var root := p + Vector3.BACK * .296 + d * .238
	var tip := p + Vector3.BACK * .639 + d * .361
	var tone := RED if index % 2 else BLOOM
	_m.quad(root, root + v * .032, tip + v * .053, tip, tone)
	_m.quad(root, root + v * .028, root - d * .119 + v * .092, root - d * .119, _m.CARBON)


static func gas(hostile: bool = false) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("plasma.gdshader")
	mat.set_shader_parameter(&"grain", MailMetal.GRAIN)
	mat.set_shader_parameter(&"hostile", 1. if hostile else .0)
	return mat


static func volume(n: int) -> ArrayMesh:
	var m := MailMetal.new()
	for i: int in n:
		var a := TAU * i / n
		var b := TAU * (i + 1) / n
		var u := Vector3(sin(a), cos(a), 0.)
		var v := Vector3(sin(b), cos(b), 0.)
		for j: int in 16:
			var start := Vector3.BACK * j / 16.
			var end := Vector3.BACK * (j + 1) / 16.
			# White outer sheath, dark inner shock train.
			m.quad(u + start, v + start, v + end, u + end, Color.WHITE)
			m.quad(u + start, v + start, v + end, u + end, Color.BLACK)
	return m.finish()


static func plasma(host: Node3D) -> ShaderMaterial:
	var mat := gas()
	var model := volume(24)
	for side: float in [-1., 1.]:
		var origin := MailAirframe.POD * Vector3(side, 1., 1.)
		var jet := MailMetal.mount(host, model, mat, origin)
		jet.extra_cull_margin = 6.
	return mat
