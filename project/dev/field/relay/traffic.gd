extends Node3D
## Pools are indexed by the route's finite manifest. A picked-up parcel retracts into
## its carrier before the next flight comes into range.

const Paint := preload("paint.gd")
const Freight := preload("freight.gd")
const Block := preload("block.gd")
const Route := preload("route.gd")

var _mail: Array[MeshInstance3D] = []
var _skins: Array[ShaderMaterial] = []
var _gates: Array[MeshInstance3D] = []
var _rotors: Array[MeshInstance3D] = []


func setup(route: Route) -> void:
	var models: Dictionary[StringName,ArrayMesh] = {
		&"post": Freight.new().carrier(Paint.ORANGE, false),
		&"shield": Freight.new().carrier(Paint.CRIMSON, false),
		&"boost": Freight.new().carrier(Paint.TEAL, false),
		&"relay": Freight.new().carrier(Paint.BLUE, true)
	}
	var disc := PlaneMesh.new()
	disc.size = Vector2(.98, .98)
	var streak := ShaderMaterial.new()
	streak.shader = preload("res://dev/servo3d/express/rotor.gdshader")
	for drone: Route.Flight in route.flights:
		var mat := Paint.enamel(true)
		_skins.append(mat)
		var obj := Paint.mount(self, models[drone.kind], mat)
		obj.visible = false
		_mail.append(obj)
		for s: float in [-1., 1.]:
			var part := Paint.mount(obj, disc, streak, Vector3(.787 * s, .71, 0))
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_rotors.append(part)
	var low := Block.new().timing_bar()
	var left := Block.new().stacked(-1.)
	var right := Block.new().stacked(1.)
	var surface := Paint.enamel(true)
	for gate: Route.Gate in route.gates:
		var model := low if gate.side == 0. else (left if gate.side < 0. else right)
		var obj := Paint.mount(self, model, surface)
		obj.visible = false
		_gates.append(obj)
	arrange(route)


func arrange(route: Route) -> void:
	for drone: Route.Flight in route.flights:
		var obj := _mail[drone.serial]
		obj.visible = not drone.passed and drone.position.z > -34.
		if obj.visible:
			_fly(drone, obj)
			var angle := route.distance * 8.27
			_rotors[drone.serial * 2].rotation.y = angle
			_rotors[drone.serial * 2 + 1].rotation.y = -angle
	for i: int in route.gates.size():
		var gate := route.gates[i]
		var obj := _gates[i]
		var z := route.distance - gate.marker
		obj.visible = z > -33. and z < .04 and (not gate.passed or gate.retract > 0)
		if obj.visible:
			var lift := smoothstep(-33., -24., z)
			if gate.retract > 0:
				lift = smoothstep(0., 20., gate.retract)
			obj.scale.y = maxf(.001, lift)
			obj.position = Vector3(gate.side * .93, 0, z - (.64 if gate.side else .43))


func _fly(drone: Route.Flight, obj: MeshInstance3D) -> void:
	var size := smoothstep(-34., -27., drone.position.z)
	var rise := 0.
	if drone.kind == &"relay":
		size *= 1.41
	if drone.layers == 0:
		rise = 1. - drone.blink / 11.
		size *= 1. - rise * rise
	obj.position = drone.position + Vector3.UP * (rise * rise * 2.7)
	obj.rotation = Vector3(-.126, drone.facing, drone.facing * .109 + rise * .7)
	obj.scale = Vector3.ONE * maxf(.001, size)
	var mat := _skins[drone.serial]
	mat.set_shader_parameter(&"flash", pow(drone.blink / 11., 2.8) * .22)
