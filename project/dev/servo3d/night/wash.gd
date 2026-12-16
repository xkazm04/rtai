class_name DispatchWash
extends Node3D
## The two rotor axes stay on the ground plane rather than rolling with their blades.
var _rotors: Array[Node3D] = []
var _jets: Array[MultiMeshInstance3D] = []
var _wash: ShaderMaterial = ShaderMaterial.new()
var _drones: Array[Node3D] = []
var _boots: Array[MeshInstance3D]
var _sprays: Array[MultiMeshInstance3D] = []
var _raised: Array[bool] = []
var _start: Array[float] = []
var _beams: Array[SpotLight3D] = []


func setup(
	boots: Array[MeshInstance3D], fans: Array[MeshInstance3D], drones: Array[MeshInstance3D]
) -> void:
	_boots = boots
	_wash.shader = preload("res://dev/servo3d/night/wake.gdshader")
	var mesh: MultiMesh = MultiMesh.new()
	mesh.transform_format = MultiMesh.TRANSFORM_3D
	mesh.mesh = QuadMesh.new()
	mesh.custom_aabb = AABB(Vector3(-2, -6, -2), Vector3(4, 8, 4))
	mesh.instance_count = 350
	for i: int in mesh.instance_count:
		mesh.set_instance_transform(i, Transform3D.IDENTITY)
	for rotor: Node3D in fans:
		_rotors.append(rotor)
		_jets.append(_spray(mesh))
	for i: int in _boots.size():
		_sprays.append(_spray(mesh))
		_sprays[i].hide()
		_raised.append(false)
		_start.append(-1.)
	for drone: Node3D in drones:
		var beam: SpotLight3D = SpotLight3D.new()
		add_child(beam)
		beam.light_color = Color("ffac51")
		beam.light_volumetric_fog_energy = 7.3
		beam.light_energy = 3.2
		beam.spot_range = 6.7
		beam.spot_angle = 24.
		beam.spot_angle_attenuation = 1.7
		beam.rotation_degrees.x = -90
		_drones.append(drone)
		_beams.append(beam)


func _spray(mesh: MultiMesh) -> MultiMeshInstance3D:
	var jet := MultiMeshInstance3D.new()
	jet.multimesh = mesh
	jet.material_override = _wash
	jet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(jet)
	return jet


func animate(t: float, active: bool) -> void:
	visible = active
	_wash.set_shader_parameter(&"time_s", t)
	for i: int in _boots.size():
		_foot(i, t)
	for i: int in _rotors.size():
		_jets[i].position = _rotors[i].global_position
	for i: int in _drones.size():
		_beams[i].position = _drones[i].global_position + Vector3.DOWN * .16
		_beams[i].visible = _drones[i].visible


## Aerated droplets stay at the last footprint after the foot has lifted.
func _foot(i: int, time: float) -> void:
	var pos: Vector3 = _boots[i].to_global(Vector3(0, -.435, .05))
	var jet: MultiMeshInstance3D = _sprays[i]
	if pos.y > .067:
		_raised[i] = true
	elif pos.y < .026 and _raised[i]:
		_raised[i] = false
		_start[i] = time
		jet.position = Vector3(pos.x, 0, pos.z)
	var age: float = (time - _start[i]) / .247
	jet.visible = age < 1.
	if jet.visible:
		jet.set_instance_shader_parameter(&"age", age)
