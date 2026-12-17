extends RefCounted
## Each contact sample emits a single instanced, depth-tested fan of hot metal.
## Replay seeks and different view rates use identical launch times and arcs.
var _fans: Array[MultiMeshInstance3D] = []


func build(car: Node3D) -> void:
	var steel := ShaderMaterial.new()
	steel.shader = preload("res://dev/field/exit/sparks.gdshader")
	var mesh := MultiMesh.new()
	mesh.transform_format = MultiMesh.TRANSFORM_3D
	mesh.mesh = QuadMesh.new()
	mesh.instance_count = 76
	mesh.custom_aabb = AABB(Vector3(-7., -1., -28.), Vector3(14., 7., 32.))
	for i: int in mesh.instance_count:
		mesh.set_instance_transform(i, Transform3D.IDENTITY)
	for i: int in 3:
		var fan := MultiMeshInstance3D.new()
		fan.multimesh = mesh
		fan.material_override = steel
		fan.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fan.visible = false
		fan.top_level = true
		car.add_child(fan)
		_fans.append(fan)


func sync(race: ExitChase04) -> void:
	for i: int in _fans.size():
		var fan := _fans[i]
		var strike := race.rivals.pack.marks[i]
		var age: int = race.tick - strike.tick
		fan.visible = age >= 0 and age < 27
		if not fan.visible:
			continue
		fan.global_transform = strike.pose
		fan.set_instance_shader_parameter(&"age", (age + .5) * SimClock.TICK_DT)
		fan.set_instance_shader_parameter(&"launch", strike.motion)
