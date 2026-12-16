class_name DispatchWash
extends Node3D
## The two rotor axes stay on the ground plane rather than rolling with their blades.
var _rotors: Array[Node3D] = []
var _jets: Array[MultiMeshInstance3D] = []
var _wash: ShaderMaterial = ShaderMaterial.new()
var _drones: Array[Node3D] = []
var _beams: Array[SpotLight3D] = []


func setup() -> void:
	_wash.shader = preload("res://dev/servo3d/night/wake.gdshader")
	var mesh: MultiMesh = MultiMesh.new()
	mesh.transform_format = MultiMesh.TRANSFORM_3D
	mesh.mesh = QuadMesh.new()
	mesh.custom_aabb = AABB(Vector3(-2, -6, -2), Vector3(4, 8, 4))
	mesh.instance_count = 350
	for i: int in mesh.instance_count:
		mesh.set_instance_transform(i, Transform3D.IDENTITY)
	for rotor: Node3D in get_tree().get_nodes_in_group(&"Rotor"):
		var jet: MultiMeshInstance3D = MultiMeshInstance3D.new()
		jet.multimesh = mesh
		jet.material_override = _wash
		jet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(jet)
		_rotors.append(rotor)
		_jets.append(jet)
	for drone: Node3D in get_tree().get_nodes_in_group(&"Drone"):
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


func animate(t: float, active: bool) -> void:
	visible = active
	_wash.set_shader_parameter(&"time_s", t)
	for i: int in _rotors.size():
		_jets[i].position = _rotors[i].global_position
	for i: int in _drones.size():
		_beams[i].position = _drones[i].global_position + Vector3.DOWN * .16
		_beams[i].visible = _drones[i].visible
