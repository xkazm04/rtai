extends Node3D
## The cranes cast into the playable space. Ships, winches and water use the
## same tick as the porters, including pause and reduced-motion play.

const WHARF := preload("res://dev/field/silent/wharf.gd")
const GANTRY := preload("res://dev/field/silent/gantry.gd")
const LOWER := preload("res://dev/field/silent/lower.gd")

var _water := ShaderMaterial.new()
var _hoist: Node3D
var _liners: Array[Node3D] = []
var _shadows: Node3D
var _motion: bool
var _carrier: Node3D


func build(mat: ShaderMaterial, motion: bool) -> void:
	_motion = motion
	var farcoat := mat.duplicate() as ShaderMaterial
	farcoat.next_pass = null
	_lower(mat, farcoat)
	_water.shader = preload("res://dev/field/silent/bay.gdshader")
	var tide := PlaneMesh.new()
	tide.size = Vector2(268., 238.)
	var sea: MeshInstance3D = SilentArt06.mount(self, tide, _water, Vector3(0., -24.65, -5.24))
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pier: Mesh = WHARF.new().wharf()
	var shore: Node3D = SilentArt06.mount(self, pier, farcoat, Vector3(-81., -24.65, -94.))
	shore.rotation.y = .18
	shore.scale.y = .771
	var skyline: Node3D = SilentArt06.mount(self, pier, farcoat, Vector3(-6., -24.65, -100.))
	skyline.rotation.y = -.17
	skyline.scale = Vector3(1.14, .87, 1.14)
	var ships: Mesh = WHARF.new().ship()
	for i: int in 4:
		_liners.append(SilentArt06.mount(self, ships, farcoat))
	_liners[0].position = Vector3(-65., -24.46, -52.)
	_liners[1].position = Vector3(-78., -24.46, -77.)
	_liners[2].position = Vector3(-32., -24.46, -65.)
	_liners[3].position = Vector3(24., -24.46, -41.)
	var frame: Mesh = GANTRY.new().frame()
	@warning_ignore("return_value_discarded")
	SilentArt06.mount(self, frame, mat)
	var trolley: Mesh = GANTRY.new().hoist()
	_hoist = SilentArt06.mount(self, trolley, mat)
	var steel: Mesh = GANTRY.new().crossbeam()
	var beam: MeshInstance3D = SilentArt06.mount(self, steel, mat, Vector3(.0, 11.31, -.461))
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	_shadows = beam


func sync(tick: int) -> void:
	var t: float = tick / 60. if _motion else .0
	_water.set_shader_parameter(&"beat", t)
	_hoist.position = Vector3(-13.187, 2.733 + .38 * sin(.734 * t), -6.64 + 4.18 * sin(.221 * t))
	_carrier.position.z = -52.15 + 6.254 * sin(.128 * t)
	_shadows.position.x = 3.65
	_shadows.position.z = -1.52 + 1.487 * sin(.191 * t)
	for i: int in _liners.size():
		var ship: Node3D = _liners[i]
		var side: int = 1 if i % 2 else -1
		ship.rotation.y = .54 + side * .182
		ship.scale = Vector3.ONE * (.53 if i == 0 else .646)
		ship.position.y = -24.59 + .097 * sin(t * 1.35 + i)
		ship.position.x = (
			(-65. if i == 0 else (-78. if i == 1 else (-32. if i == 2 else 24.))) + side * t * .368
		)


func _lower(coat: ShaderMaterial, far: ShaderMaterial) -> void:
	var shell: Mesh = preload("res://dev/field/silent/tower.gd").new().support()
	@warning_ignore("return_value_discarded")
	SilentArt06.mount(self, shell, coat)
	var yard: Mesh = LOWER.new().blocks()
	var quay: Node3D = SilentArt06.mount(self, yard, far, Vector3(26.63, -23.9, -51.8))
	quay.rotation.y = .236
	var crane: Mesh = LOWER.new().swivel()
	_carrier = SilentArt06.mount(self, crane, far, Vector3(19.177, -23.9, -52.15))
	_carrier.rotation.y = .236
	var north: Node3D = SilentArt06.mount(self, crane, far, Vector3(24.31, -23.9, -64.265))
	north.rotation.y = .236
	var west: Node3D = SilentArt06.mount(self, yard, far, Vector3(-63., -24.46, -30.71))
	west.rotation.y = 1.317
	var wharf: Node3D = SilentArt06.mount(self, crane, far, Vector3(-43.81, -24.46, -35.22))
	wharf.rotation.y = 1.317
	wharf.scale = Vector3(.796, .878, .836)
