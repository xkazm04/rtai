class_name RelayCore02
extends Node3D
## The blue courier carries seven shield keys. Each tag opens a gap in its rotating
## collar. The relay itself is a three-axis gyroscope drawn out by the final link.

var _keyring := Node3D.new()
var _keys: Array[MeshInstance3D] = []
var _body := Node3D.new()
var _rings: Array[MeshInstance3D] = []


func _ready() -> void:
	add_child(_keyring)
	add_child(_body)
	var mat := RelayPaint02.enamel(true)
	mat.set_shader_parameter(&"emissive", 1.58)
	var key := _make_key()
	for i: int in RelayRoute02.RELAY_LAYERS:
		var obj := RelayPaint02.mount(_keyring, key, mat)
		var rot := Basis(Vector3.BACK, i * TAU / RelayRoute02.RELAY_LAYERS)
		obj.transform = Transform3D(rot, rot.y * 1.173)
		_keys.append(obj)
	var hoop := RelayPaint02.new()
	hoop.hoop(Vector3.ZERO, .338, .028, RelayPaint02.YELLOW)
	hoop.hoop(Vector3.ZERO, .312, .013, RelayPaint02.SHELL)
	for s: float in [-1., 1.]:
		var p := Vector3.RIGHT * .337 * s
		hoop.drum(p, .068, .126, RelayPaint02.RUBBER, RelayPaint02.AXLE)
		hoop.drum(p, .047, .149, RelayPaint02.MINT, RelayPaint02.AXLE)
	var model := hoop.finish()
	for i: int in 3:
		_rings.append(RelayPaint02.mount(_body, model, mat))
	var pod := RelayPaint02.new()
	pod.box(Vector3.ZERO, Vector3.ONE * .224, RelayPaint02.MINT, .056)
	pod.drum(Vector3.ZERO, .153, .106, RelayPaint02.NAVY)
	pod.hoop(Vector3.ZERO, .149, .032, RelayPaint02.MINT)
	RelayPaint02.mount(_body, pod.finish(), mat).rotation = Vector3(.21, .56, .67)


func _make_key() -> ArrayMesh:
	var model := RelayPaint02.new()
	model.box(Vector3.ZERO, Vector3(.774, .232, .126), RelayPaint02.NAVY, .062)
	model.box(Vector3.BACK * .057, Vector3(.661, .178, .113), RelayPaint02.YELLOW, .024)
	model.box(Vector3.BACK * .121, Vector3(.48, .079, .084), RelayPaint02.LAMP, .021)
	return model.finish()


func update(d: RelayRun02, debris: RelayScrap02) -> void:
	var target := d.course.flights[-1]
	var t := d.tick / 60.
	if d.struck == target and RelayCurrent02.in_flight(d):
		_keyring.position = target.position + Vector3.BACK * .527
		_keyring.rotation.z = t * 1.41
		return
	_keyring.visible = target.layers > 0 and target.position.z > -29.
	_body.visible = d.link.live
	if _keyring.visible or target.blink:
		_keyring.position = target.position + Vector3.BACK * .527
		_keyring.rotation.z = t * 1.41
		for i: int in _keys.size():
			var key := _keys[i]
			if key.visible and i >= target.layers:
				key.visible = false
				var spin := key.global_basis.z * 9.2
				debris.toss(key.mesh, key.global_transform, key.global_basis.y * 3.79, spin, .164)
	if _body.visible:
		_body.position = d.link.core
		_body.rotation = Vector3(.32 * t, 1.51 * t, .217 * t)
		_body.scale = Vector3.ONE * clampf(d.eye.distance_to(d.link.core) * .406, .24, 1.54)
		for i: int in _rings.size():
			var ring := _rings[i]
			ring.rotation = Vector3(i * PI * .29 + t * 1.971, i * PI * .31 + t * 3.86, t * 1.122)
			ring.scale = Vector3.ONE * (1. - i * .175)
