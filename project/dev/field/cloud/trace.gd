class_name CloudTrace03
extends Node3D
## Hold two precise poses from Rivet's dash. No re-simulation or separate clock.

const TICKS: Array[int] = [-19, -13]
var _source: Array[MeshInstance3D] = []
var _prints: Array[Array] = []
var _coats: Array[ShaderMaterial] = []


func bind(rivet: CloudFighter03) -> void:
	_source.append_array([rivet.head, rivet.chest])
	_source.append_array(rivet.feet)
	_source.append_array(rivet.legs)
	_source.append_array(rivet.shins)
	_source.append_array(rivet.arms)
	_source.append_array(rivet.hands)
	for j: int in TICKS.size():
		var echo: Array[MeshInstance3D] = []
		var coat := ShaderMaterial.new()
		coat.shader = preload("trace.gdshader")
		for source: MeshInstance3D in _source:
			var p := CloudMetal03.attach(self, source.mesh, coat)
			p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			p.visible = false
			echo.append(p)
		_prints.append(echo)
		_coats.append(coat)


func update(d: CloudBattle03) -> void:
	visible = d.stage == d.Stage.CAST and d.kind == d.Action.LINK and d.actor == 0
	if not visible:
		return
	for i: int in TICKS.size():
		var age: int = d.age - d.contact - TICKS[i]
		var live: bool = age >= 0 and age < 18
		if live:
			_coats[i].set_shader_parameter(&"opacity", .612 * (1. - smoothstep(1, 18, age)))
		var echo: Array = _prints[i]
		for j: int in echo.size():
			var part: MeshInstance3D = echo[j]
			part.visible = live
			if age == 0:
				part.global_transform = _source[j].global_transform
