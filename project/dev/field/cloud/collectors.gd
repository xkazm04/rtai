class_name CloudCollectors03
extends RefCounted
## Each channel lives on a physical collector. Broken photovoltaic blades leave
## an exposed crossbar. The ejected panel inherits the exact release transform.
const HUE: Array[Vector3] = [
	Vector3(.013, .75, 1.), Vector3(.027, 1., .51), Vector3(1., .224, .049)
]
const SPARE: Array[int] = [2, 9, 15]
var nodes: Array[MeshInstance3D] = []
var drops: Array[MeshInstance3D] = []
var sockets: Array[Vector3] = []
var rest: Array[Transform3D] = []
var _flying: Dictionary[int,Transform3D] = {}
var _frame: ArrayMesh
var _spar := CloudMetal03.enamel(false)


func mount(host: Node3D, wing: Array[MeshInstance3D]) -> void:
	_frame = _brace()
	for id: int in CloudSalvage03.VANES:
		var vane: MeshInstance3D = wing[id]
		var tip := Vector3(0, -.16, vane.mesh.get_aabb().end.z)
		var drop := CloudMetal03.attach(host, vane.mesh, _spar)
		drop.visible = false
		nodes.append(vane)
		sockets.append(tip)
		drops.append(drop)
		rest.append(Transform3D.IDENTITY)


func outlet(i: int) -> Vector3:
	if nodes[i].mesh == _frame:
		return nodes[i].to_global(Vector3(0., -.07, .42))
	return nodes[i].to_global(sockets[i])


func pose(d: CloudBattle03) -> void:
	for i: int in 3:
		var vane: MeshInstance3D = nodes[i]
		var at: int = d.salvage.taken[i]
		if at < 0:
			var strength: float = float(d.tuned[i]) / 3. if not d.salvage.ruined() else 0.
			var hue: Vector3 = HUE[i]
			vane.set_instance_shader_parameter(&"relay", Vector4(hue.x, hue.y, hue.z, strength))
			continue
		if vane.mesh != _frame:
			rest[i] = vane.global_transform
			vane.mesh = _frame
			vane.material_override = _spar
		var seconds: float = (CloudStunt03.frame(d) - at) * SimClock.TICK_DT
		var broken: MeshInstance3D = drops[i]
		broken.visible = seconds < 2.34
		if broken.visible:
			broken.global_transform = _fall(i, seconds)


func _fall(i: int, t: float) -> Transform3D:
	var flight: Transform3D = rest[i]
	var velocity := Vector3(4.137 - 1.024 * i, 1.868 + .81 * i, -4.267)
	flight.origin += t * velocity + Vector3.DOWN * 4.905 * t * t
	var axis := Vector3(.697, .463 * i - .57, -.326).normalized()
	flight.basis = Basis(axis, t * (4.117 + .28 * i)) * flight.basis
	return flight


func break_up(wing: Array[MeshInstance3D], age: int) -> void:
	for i: int in wing.size():
		var time: float = (age - roundi(39. - 1.4 * i)) * SimClock.TICK_DT
		if time < 0.:
			continue
		var part: MeshInstance3D = wing[i]
		if not _flying.has(i):
			_flying[i] = part.global_transform
		var pivot: Transform3D = _flying[i]
		var side: float = -1. if i % 2 == 0 else 1.
		var speed := Vector3(
			3.71 + side * 2.67, 1.14 + 2.61 * sin(i * 1.13), -4.01 + 1.123 * cos(i * 2.98)
		)
		pivot.origin += time * (speed + Vector3.DOWN * 4.905 * time)
		pivot.basis = Basis(Vector3.RIGHT, time * (5.2 + 2.6 * cos(i))) * pivot.basis
		part.global_transform = pivot


func _brace() -> ArrayMesh:
	var m := CloudMetal03.new()
	for s: float in [-1., 1.]:
		m.drum(Vector3(0, -.06, .139 * s), .079, .774, m.INK, m.AXLE)
		m.drum(Vector3(.295 * s, -.06, .139 * s), .102, .141, m.BRASS, m.AXLE)
		m.bar(
			Vector3(.267 * s, -.057, -.252),
			Vector3(.271 * s, .003, .525),
			Vector2(.089, .136),
			m.TAR
		)
		m.bar(
			Vector3(.265 * s, .005, .524),
			Vector3(.155 * s, -.079, .682),
			Vector2(.038, .051),
			m.ORANGE
		)
		m.bar(
			Vector3(.155 * s, -.079, .682),
			Vector3(.184 * s, -.29, .715),
			Vector2(.021, .028),
			m.TAR
		)
	m.box(Vector3(.039, -.085, .073), Vector3(.445, .24, .571), m.RUST)
	m.box(Vector3(.029, -.081, .146), Vector3(.343, .298, .641), m.INK)
	m.box_light(Vector3(.029, -.091, .472), Vector3(.186, .054, .041), m.FIRE)
	return m.finish()
