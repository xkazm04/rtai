class_name ExitTraffic04
extends Node3D
## Shared parcel mesh mounted both inside the truck and on the moving carriageway.
var lorry: MeshInstance3D
var _items: Array[MeshInstance3D] = []
var _landing: Array[MeshInstance3D] = []
var _road: ExitRoad04
var _cargo: Mesh
var _van: Mesh
var _pad: Mesh
var _barricade: Mesh
var _lift: Mesh
var _tug: Mesh
var _scrap: Mesh
var _van_load: Array[MeshInstance3D] = []


func build(path: ExitRoad04, sim: ExitChase04, coat: ShaderMaterial) -> void:
	_road = path
	var kit := preload("res://dev/field/exit/cargo_cast.gd").new()
	_cargo = kit.parcel()
	_van = kit.lorry()
	_pad = kit.boost_pad()
	_barricade = kit.barrier()
	_lift = kit.ramp()
	_tug = kit.tug()
	_scrap = kit.tug(false)
	lorry = ExitCast04.mount(self, _van, coat)
	for i: int in 3:
		var loaded: MeshInstance3D = ExitCast04.mount(lorry, _cargo, coat)
		loaded.position = Vector3(.43 if i == 0 else -.38, 2.3 if i == 2 else 1.53, 1.96)
		_van_load.append(loaded)
		loaded.scale *= .78
		loaded.rotation.z = .24 - i * .14
	_landing_points(sim)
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
		var m: MeshInstance3D = ExitCast04.mount(self, mesh, coat)
		m.transform = path.frame(item.s, item.side, item.x)
		_items.append(m)


func sync(sim: ExitChase04) -> void:
	var route: int = -1 if ExitRoad04.split(sim.truck) else 0
	lorry.transform = _road.frame(sim.truck, route, sim.truck_x())
	var facing: float = (
		(sim.drivers.truck_lane(sim.truck - 1.) - sim.drivers.truck_lane(sim.truck + 1.)) * .5
	)
	lorry.rotate_object_local(Vector3.UP, facing - ExitRoad04.bend(sim.truck, route) * .132)
	lorry.rotate_object_local(Vector3.BACK, ExitRoad04.bend(sim.truck, route) * .084)
	lorry.scale *= 1.087
	for i: int in _van_load.size():
		var loose := _van_load[i]
		var mass: float = 1. if i == 2 else .427
		var sway: float = sin(sim.truck * .29 + i * 2.7) * .09
		loose.rotation.z = .24 - i * .14 + sway * mass
		loose.position.y = (2.31 if i == 2 else 1.524) + absf(sway) * mass
		loose.position.z = 2.123 + sin(sim.truck * .158 + i) * mass * .192
	for i: int in _items.size():
		var d: ExitFreight04.Drop = sim.freight.items[i]
		var item: MeshInstance3D = _items[i]
		item.visible = d.s - sim.s > -11. and d.s - sim.s < 139.
		if d.kind == ExitFreight04.Kind.TUG and item.visible:
			_roll_in(sim, d, item)
		if i == sim.knocked and item.visible:
			_crumple(item, d, sim)
		if d.kind == ExitFreight04.Kind.PARCEL:
			var pad: MeshInstance3D = _landing[i]
			pad.visible = item.visible and d.s - sim.s < 79. and i >= sim.freight.next
			item.visible = item.visible and i >= sim.freight.next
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
			marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			marker.transform = _road.frame(d.s, d.side, d.x)
			marker.position.y += .085
		_landing.append(marker)


func _fall(part: MeshInstance3D, d: ExitFreight04.Drop, sim: ExitChase04) -> void:
	# Leave the hatch with the truck's velocity and skid to the painted landing point.
	var u: float = clampf((sim.truck - d.s + 12.) / 27., 0., 1.)
	if d.side == 1:
		u = 1.
	if u <= 0.:
		part.visible = false
		return
	var z: float = d.s - 14.68 * (1. - u) * (1. - u)
	var from_x: float = sim.drivers.truck_lane(d.s - 12.) + .43
	var x: float = lerpf(from_x, d.x, smoothstep(0., .913, u))
	var pos: Transform3D = _road.frame(z, d.side, x)
	var age: float = sim.tick * .034 + d.s
	var bounce: float = absf(sin(u * PI * 1.6)) * (1. - u)
	var h: float = .693 + 1.116 * (1. - u) + .96 * bounce + .092 * absf(sin(age * 2.7))
	pos.origin += pos.basis.y * h
	pos.basis *= Basis(Vector3.UP, .59 * sin(age))
	pos.basis *= Basis(Vector3.BACK, .24 * sin(age * 1.6) + u * PI)
	pos.basis *= Basis(Vector3.RIGHT, .21 * cos(age * 1.3) + u * TAU)
	part.transform = pos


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
