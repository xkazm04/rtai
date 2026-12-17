extends RefCounted
## Each tread follows a pair of straight runs and two semicircles. The two
## tracks advance independently, including while Tow turns in place.
const Kit = preload("res://dev/field/shift/tow.gd")
const LINKS: int = 24
const RADIUS: float = .204
const RUN: float = .736
const AXLE: float = .456
const ARC: float = PI * RADIUS
const LOOP: float = 2. * (RUN + ARC)

var _belt := MultiMesh.new()
var _rollers: Array[MeshInstance3D] = []
var _distance: Array[float] = [0., 0.]
var _previous := Transform3D.IDENTITY
var _ready := false


func fit(tug: Node3D, material: Material) -> void:
	var base := Kit.new().track()
	var hub := Kit.new().roller()
	for s: float in [-1., 1.]:
		var p := Vector3(s * AXLE, .224, 0)
		@warning_ignore("return_value_discarded")
		ShiftKit01.mount(tug, base, material, p)
		for j: int in 3:
			_rollers.append(
				ShiftKit01.mount(tug, hub, material, p + Vector3.BACK * (j - 1.) * .368)
			)
	var tread := MultiMeshInstance3D.new()
	_belt.transform_format = MultiMesh.TRANSFORM_3D
	_belt.mesh = Kit.new().link()
	_belt.instance_count = 2 * LINKS
	tread.multimesh = _belt
	tread.material_override = material
	tug.add_child(tread)


func roll(frame: Transform3D) -> void:
	if _ready and frame.is_equal_approx(_previous):
		return
	var angle := wrapf(frame.basis.get_euler().y - _previous.basis.get_euler().y, -PI, PI)
	var distance := (frame.origin - _previous.origin).dot(frame.basis.z)
	_previous = frame
	for i: int in 2:
		var offset := AXLE * (2. * i - 1.)
		var travel := distance - offset * angle if _ready else 0.
		_distance[i] += travel
		for j: int in 3:
			_rollers[i * 3 + j].rotation.x = _distance[i] / RADIUS
		for k: int in LINKS:
			var u := fposmod(_distance[i] + k * LOOP / LINKS, LOOP)
			_belt.set_instance_transform(i * LINKS + k, link_at(u, offset))
	_ready = true


func link_at(u: float, offset: float) -> Transform3D:
	var front := u < RUN + ARC
	var t := u if front else u - RUN - ARC
	var angle := maxf(.0, t - RUN) / RADIUS
	var z := minf(t, RUN) - RUN * .5
	var rot := Basis(Vector3.RIGHT, angle + (0. if front else PI))
	var pivot := Vector3(offset, .224, z if front else -z)
	return Transform3D(rot, pivot + rot.y * RADIUS)
