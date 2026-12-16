extends RefCounted
## Record the moving glove itself. A miss draws only the ribbon. A real hit
## adds a short brass star and sparks, independent of the target's silhouette.
const LENGTH: int = 6
const CORE: Color = Color(1.54, 2.71, 2.24, .93)
const WAKE: Color = Color(.02, 1.68, 1.17, .46)
const BRASS: Color = Color(3.69, 1.08, .04)
var point: Vector3
var hit: float
var _path: Array[Vector3] = []
var _sample: int
var _axis: Vector3


func sample(d: DuelState3D, worker: DuelWorker3D) -> bool:
	if not d.swing or d.ended():
		_path.clear()
		hit = 0.
		return false
	var age: int = d.LENGTH[d.combo] - d.swing
	var contact: int = d.CONTACT[d.combo]
	if _sample != d.tick:
		_sample = d.tick
		if age == 0:
			_path.clear()
		var hand: MeshInstance3D = worker.glove[0 if d.combo == 2 else 1]
		var tip: Vector3 = hand.to_global(Vector3.DOWN * .53)
		_path.push_front(tip)
		if _path.size() > LENGTH:
			_path.pop_back()
		hit = maxf(0., hit - .19)
		if age == contact and &"hit" in d.cues:
			point = tip
			_axis = worker.global_basis.z
			hit = 1.
	return age > 0 and age < contact + 9


func draw(lines: ImmediateMesh, facing: Vector3, heavy: bool) -> void:
	var size: float = .21 if heavy else .15
	for i: int in range(1, _path.size()):
		var a: Vector3 = _path[i - 1]
		var b: Vector3 = _path[i]
		var normal: Vector3 = (a - b).cross(facing).normalized()
		var taper: float = 1. - i / float(LENGTH)
		var w: Vector3 = normal * (size * taper)
		_quad(lines, a, b, w, Color(WAKE, WAKE.a * taper))
		_quad(lines, a, b, w * .26, Color(CORE, CORE.a * taper))
	if hit > .0:
		_flash(lines, facing, 1.29 if heavy else 1.)


func _quad(lines: ImmediateMesh, a: Vector3, b: Vector3, w: Vector3, tint: Color) -> void:
	lines.surface_set_color(tint)
	for p: Vector3 in [a - w, b + w, a + w, a - w, b - w, b + w]:
		lines.surface_add_vertex(p)


func _flash(lines: ImmediateMesh, facing: Vector3, radius: float) -> void:
	var cross: Vector3 = _axis.cross(Vector3.UP)
	for i: int in 10:
		var theta: float = i * .628 + .32
		var ray: Vector3 = Vector3.UP * sin(theta) + cross * cos(theta)
		var w: Vector3 = ray.cross(facing).normalized() * hit * .102
		var tip: Vector3 = point + ray * (.89 if i % 2 else .53) * radius * (1.45 - .48 * hit)
		lines.surface_set_color(Color(CORE, hit))
		lines.surface_add_vertex(point - w)
		lines.surface_add_vertex(point + w)
		lines.surface_set_color(Color(BRASS, hit * .76))
		lines.surface_add_vertex(tip)
