extends Node3D
## The blue courier carries seven shield keys. Each tag opens a gap in its rotating
## collar. The relay itself is a three-axis gyroscope drawn out by the final link.

const Paint := preload("paint.gd")
const Route := preload("route.gd")
const Run := preload("run.gd")

var _keyring := Node3D.new()
var _keys: Array[MeshInstance3D] = []
var _body := Node3D.new()
var _rings: Array[MeshInstance3D] = []


func _ready() -> void:
	add_child(_keyring)
	add_child(_body)
	var mat := Paint.enamel(true)
	mat.set_shader_parameter(&"emissive", 1.58)
	var key := _make_key()
	for i: int in Route.RELAY_LAYERS:
		var obj := Paint.mount(_keyring, key, mat)
		var rot := Basis(Vector3.BACK, i * TAU / Route.RELAY_LAYERS)
		obj.transform = Transform3D(rot, rot.y * 1.173)
		_keys.append(obj)
	var hoop := Paint.new()
	hoop.hoop(Vector3.ZERO, .338, .028, Paint.YELLOW)
	hoop.hoop(Vector3.ZERO, .312, .013, Paint.SHELL)
	for s: float in [-1., 1.]:
		var p := Vector3.RIGHT * .337 * s
		hoop.drum(p, .068, .126, Paint.RUBBER, Paint.AXLE)
		hoop.drum(p, .047, .149, Paint.MINT, Paint.AXLE)
	var model := hoop.finish()
	for i: int in 3:
		_rings.append(Paint.mount(_body, model, mat))
	var pod := Paint.new()
	pod.box(Vector3.ZERO, Vector3.ONE * .224, Paint.MINT, .056)
	pod.drum(Vector3.ZERO, .153, .106, Paint.NAVY)
	pod.hoop(Vector3.ZERO, .149, .032, Paint.MINT)
	Paint.mount(_body, pod.finish(), mat).rotation = Vector3(.21, .56, .67)


func _make_key() -> ArrayMesh:
	var model := Paint.new()
	model.box(Vector3.ZERO, Vector3(.774, .232, .126), Paint.NAVY, .062)
	model.box(Vector3.BACK * .057, Vector3(.661, .178, .113), Paint.YELLOW, .024)
	model.box(Vector3.BACK * .121, Vector3(.48, .079, .084), Paint.LAMP, .021)
	return model.finish()


func update(d: Run) -> void:
	var target := d.course.flights[-1]
	var t := d.tick / 60.
	_keyring.visible = target.layers > 0 and target.position.z > -29.
	_body.visible = d.link.live
	if _keyring.visible:
		_keyring.position = target.position + Vector3.BACK * .527
		_keyring.rotation.z = t * 1.41
		for i: int in _keys.size():
			_keys[i].visible = i < target.layers
	if _body.visible:
		_body.position = d.link.core
		_body.rotation = Vector3(.32 * t, 1.51 * t, .217 * t)
		_body.scale = Vector3.ONE * clampf(d.eye.distance_to(d.link.core) * .406, .24, 1.54)
		for i: int in _rings.size():
			var ring := _rings[i]
			ring.rotation = Vector3(i * PI * .29 + t * 1.971, i * PI * .31 + t * 3.86, t * 1.122)
			ring.scale = Vector3.ONE * (1. - i * .175)
