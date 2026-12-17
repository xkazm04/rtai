class_name ExitTraffic04
extends Node3D
## Two rivals and a stream of crowns, ramps, boost plates and barricades.
var cyan: MeshInstance3D
var pink: MeshInstance3D
var _hubs: Array[MeshInstance3D] = []
var _items: Array[MeshInstance3D] = []
var _landing: Array[MeshInstance3D] = []
var _road: ExitRoad04
var _begin: int = 0
var _cargo: Mesh
var _pad: Mesh
var _barricade: Mesh
var _lift: Mesh
var _tug: Mesh
var _scrap: Mesh


func build(path: ExitRoad04, sim: ExitChase04, coat: ShaderMaterial) -> void:
	_road = path
	var kit := preload("res://dev/field/exit/cargo_cast.gd").new()
	_cargo = kit.parcel()
	const BODY := preload("res://dev/field/exit/muscle.gd")
	_pad = kit.boost_pad()
	_barricade = kit.barrier()
	_lift = kit.ramp()
	_tug = kit.tug()
	_scrap = kit.tug(false)
	var paint: ShaderMaterial = coat.duplicate() as ShaderMaterial
	paint.next_pass = null
	pink = ExitCast04.mount(self, BODY.new().body(Color("fc0c6d"), BODY.Model.WING), paint)
	cyan = ExitCast04.mount(self, BODY.new().body(Color("0bccf1"), BODY.Model.COMET), paint)
	pink.set_instance_shader_parameter(&"team", 1.)
	cyan.set_instance_shader_parameter(&"team", 2.)
	_wheels(paint)
	_landing_points(sim)
	var powder := ShaderMaterial.new()
	powder.shader = preload("res://dev/field/exit/body.gdshader")
	powder.set_shader_parameter(&"rust", preload("res://dev/field/exit/patina.png"))
	for item: ExitFreight04.Drop in sim.freight.items:
		var mesh: Mesh = _cargo
		if item.kind == ExitFreight04.Kind.BLOCK:
			mesh = _barricade
		elif item.kind == ExitFreight04.Kind.PAD:
			mesh = _pad
		elif item.kind == ExitFreight04.Kind.RAMP:
			mesh = _lift
		elif item.kind == ExitFreight04.Kind.TUG:
			mesh = _tug
		var m: MeshInstance3D = ExitCast04.mount(self, mesh, paint if mesh == _tug else powder)
		m.transform = path.frame(item.s, item.side, item.x)
		m.visible = false
		_items.append(m)


func _wheels(coat: Material) -> void:
	var tire: Mesh = ExitCast04.new().wheel()
	for shell: MeshInstance3D in [pink, cyan]:
		for z: float in [1.71, -1.4]:
			for side: float in [-1., 1.]:
				var hub := ExitCast04.mount(shell, tire, coat)
				hub.position = Vector3(1.387 * side, .626 if z > 0 else .461, z)
				hub.scale = Vector3(.974, 1.16, 1.16) if z > 0 else Vector3.ONE * .86
				_hubs.append(hub)


func sync(sim: ExitChase04) -> void:
	(pink.material_override as ShaderMaterial).set_shader_parameter(&"run", sim.s * .283)
	_rival(sim, pink, 0)
	_rival(sim, cyan, 1)
	for i: int in range(_begin, _items.size()):
		var d: ExitFreight04.Drop = sim.freight.items[i]
		var item: MeshInstance3D = _items[i]
		if d.s - sim.s >= 139.:
			break
		if d.s - sim.s <= -11.:
			item.visible = false
			if _landing[i]:
				_landing[i].visible = false
			_begin = i + 1
			continue
		item.visible = d.kind != ExitFreight04.Kind.PARCEL or i >= sim.freight.next
		if d.kind == ExitFreight04.Kind.TUG and item.visible:
			_roll_in(sim, d, item)
		if i == sim.knocked and item.visible:
			_crumple(item, d, sim)
		if d.kind == ExitFreight04.Kind.PARCEL:
			var pad: MeshInstance3D = _landing[i]
			pad.visible = item.visible and d.s - sim.s < 79.
		if not item.visible or d.kind != ExitFreight04.Kind.PARCEL:
			continue
		_fall(item, d, sim)


func _landing_points(sim: ExitChase04) -> void:
	var decal := PlaneMesh.new()
	decal.size = Vector2(3.43, 4.52)
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://dev/field/exit/drop.gdshader")
	for d: ExitFreight04.Drop in sim.freight.items:
		var marker: MeshInstance3D
		if d.kind == ExitFreight04.Kind.PARCEL:
			marker = ExitCast04.mount(self, decal, paint)
			marker.visible = false
			marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			marker.transform = _road.frame(d.s, d.side, d.x)
			marker.position.y += .085
		_landing.append(marker)


func _rival(sim: ExitChase04, shell: MeshInstance3D, i: int) -> void:
	var rival := sim.rivals
	var s: float = rival.dist(i)
	shell.visible = s - sim.s > -7. and s - sim.s < 114.
	var route: int = rival.route(i)
	var lateral: float = absf(sim.x - rival.lane(i))
	var cut: float = 1. - smoothstep(2.4, 5.2, lateral)
	var hide: float = 1. - smoothstep(-6.9 + cut * 3.8, -4.7 + cut * 4.4, s - sim.s)
	if rival.flipped[i] and rival.roll[i] > 0:
		var cover: float = 1. - smoothstep(.973, 2.227, lateral)
		hide = maxf(hide, cover * (1. - smoothstep(-.78, 1.67, s - sim.s)))
	shell.set_instance_shader_parameter(&"hide", hide)
	if shell.visible:
		for j: int in 4:
			var hub: MeshInstance3D = _hubs[i * 4 + j]
			hub.rotation.x = -fmod(s / (.626 if j < 2 else .461), TAU)
			hub.set_instance_shader_parameter(&"hide", hide)
	shell.transform = _road.frame(s, route, rival.lane(i))
	var k: float = 1. - rival.roll[i] / 85.
	var dir: float = rival.launch[i]
	var yaw: float = -ExitRoad04.bend(s, route) * .18
	yaw += dir * (k * TAU if rival.flipped[i] else -.862 * sin(TAU * k) * (1. - k))
	shell.rotate_object_local(Vector3.UP, yaw)
	if rival.roll[i] > 0 and not rival.flipped[i]:
		shell.rotate_object_local(Vector3.BACK, -dir * .125 * sin(k * TAU))
	elif rival.roll[i] > 0:
		shell.position.y += sin(k * PI) * 2.814
		shell.rotate_object_local(Vector3.BACK, -dir * k * TAU)
	shell.scale *= .94


func _fall(part: MeshInstance3D, d: ExitFreight04.Drop, sim: ExitChase04) -> void:
	var pose: Transform3D = _road.frame(d.s, d.side, d.x)
	var age: float = sim.tick * .046 + d.s
	pose.origin += pose.basis.y * (1.07 + .146 * sin(age))
	pose.basis *= Basis(Vector3.UP, .48 * sin(age))
	pose.basis *= Basis(Vector3.BACK, .104 * sin(age * 1.6))
	part.transform = pose


func _roll_in(sim: ExitChase04, d: ExitFreight04.Drop, part: MeshInstance3D) -> void:
	var approach: float = clampf((d.s - sim.s) / 86., 0., 1.)
	var offset: float = signf(d.x) * 2.12 * smoothstep(.22, .96, approach)
	var z: float = d.s - 23. * approach
	part.transform = _road.frame(z, d.side, d.x + offset)
	part.rotate_object_local(Vector3.UP, .086 * signf(d.x) * sin(approach * PI))


func _crumple(item: MeshInstance3D, d: ExitFreight04.Drop, sim: ExitChase04) -> void:
	if d.kind == ExitFreight04.Kind.TUG and item.mesh == _tug:
		item.mesh = _scrap
	var age: float = 1. - sim.impact / 34.
	var kick: float = 1. - pow(1. - age, 3.)
	var dir: float = sim.knock_side
	item.transform = _road.frame(d.s + kick * 4.06, d.side, d.x + dir * kick * 5.2)
	item.position.y += sin(age * PI) * 1.32
	item.rotate_object_local(Vector3.UP, dir * age * 1.41)
	item.rotate_object_local(Vector3.BACK, -dir * age * 1.862)
