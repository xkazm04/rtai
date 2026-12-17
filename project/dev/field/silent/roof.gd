extends Node3D
## Each roof is assembled once. Switching stops animation of the inactive deck.

const EDGE := preload("res://dev/field/silent/edge.gd")
const LIFT := preload("res://dev/field/silent/lift.gd")
const RECORDS := preload("res://dev/field/silent/records.gd")
const COOLER := preload("res://dev/field/silent/cooler.gd")
const CARGO := preload("res://dev/field/silent/cargo.gd")

var _fans: Array[Node3D] = []
var _parcels: Array[Node3D] = []
var _origin := Vector3.ZERO
var _span: float
var _cab: Node3D
var _door: Node3D
var _paint: ShaderMaterial
var _props: Array[MeshInstance3D] = []


func build(roof: SilentDeck06, mat: ShaderMaterial, level: int) -> void:
	_paint = mat
	var tiles := ShaderMaterial.new()
	tiles.shader = preload("res://dev/field/silent/paving.gdshader")
	tiles.set_shader_parameter(&"layer", level)
	var slab: Mesh = EDGE.new().roof()
	@warning_ignore("return_value_discarded")
	SilentArt06.mount(self, slab, tiles)
	var edge: Mesh = EDGE.new().railings()
	@warning_ignore("return_value_discarded")
	SilentArt06.mount(self, edge, _paint)
	for block: SilentCover06 in roof.cover:
		_add(block)


func _add(part: SilentCover06) -> void:
	var p: Vector3 = SilentArt06.world(part.rect.get_center())
	var size: Vector2 = part.rect.size
	var geo: Mesh
	match part.kind:
		SilentCover06.Kind.CASES:
			geo = CARGO.new().stack(size, part.layers)
		SilentCover06.Kind.COOLER:
			geo = COOLER.new().shell(size)
			_spinners(p, size)
		SilentCover06.Kind.BUILDING:
			var leaf: Mesh = LIFT.new().leaf()
			_door = SilentArt06.mount(self, leaf, _paint, p + Vector3.BACK * size.y * .5)
			geo = LIFT.new().block(size)
		SilentCover06.Kind.DUCT:
			geo = LIFT.new().shaft(size)
		SilentCover06.Kind.DESK:
			geo = RECORDS.new().kiosk(size)
		SilentCover06.Kind.CONVEYOR:
			geo = RECORDS.new().conveyor(size)
			_line(p, size)
		SilentCover06.Kind.MAST:
			geo = RECORDS.new().capsule()
	var node: MeshInstance3D = SilentArt06.mount(self, geo, _paint, p)
	_props.append(node)
	if part.kind == SilentCover06.Kind.MAST:
		_cab = node


func _spinners(p: Vector3, size: Vector2) -> void:
	var fan: Mesh = COOLER.new().blades()
	var area: float = (size.y - .837) * .5
	for i: int in [-1, 1]:
		var place: Vector3 = p + Vector3(.0, 4.013, area * .5 * i)
		var rotor := SilentArt06.mount(self, fan, _paint, place)
		rotor.scale = Vector3.ONE * area * .423
		_fans.append(rotor)


func _line(p: Vector3, size: Vector2) -> void:
	_span = size.x
	_origin = p + Vector3.UP * 1.224
	var box: Mesh = CARGO.new().stack(Vector2(1.803, 1.79), 1)
	for i: int in 3:
		_parcels.append(SilentArt06.mount(self, box, _paint, p))


func sync(beat: float, s: SilentRun06, eye: Vector3) -> void:
	_cutaway(s, eye)
	for i: int in _fans.size():
		_fans[i].rotation.y = beat * (1.576 if i % 2 else -1.867)
	var work: float = .0
	if s.operating >= 0:
		work = s.press / float(s.roof.marks[s.operating].duration)
	if _door:
		var unlocking: bool = (
			s.operating >= 0 and s.roof.marks[s.operating].kind == SilentMark06.Kind.LIFT
		)
		_door.position.y = 2.251 * smoothstep(.15, .83, work) if unlocking else .0
	if _cab:
		_cab.position.y = (
			.177 + .128 * sin(beat * 1.691) + smoothstep(.61, 1., work) * 1.31
			if s.operating == 0
			else .177 + .128 * sin(beat * 1.691)
		)
		_cab.rotation.z = .014 * sin(beat * 1.64)
	for i: int in _parcels.size():
		var phase: float = fposmod(i / 3. + beat * .117, 1.)
		var box: Node3D = _parcels[i]
		box.position = _origin + Vector3.RIGHT * (phase - .5) * _span
		box.scale = Vector3.ONE * .864
		box.position.y -= 1.236 * (1. - smoothstep(.0, .124, minf(phase, 1. - phase)))


# Keep both ends of a shot visible during an attack.
# A faded rack still has the same footprint and blocks a porter's sight.
func _cutaway(s: SilentRun06, eye: Vector3) -> void:
	var at: Vector2 = s.runner.at
	var slope: Vector2 = (Vector2(eye.x, eye.z) - at) / maxf(eye.y - .33, .01)
	var shot: SilentShot06 = s.orders.shot
	var enemy: Vector2 = shot.origin if shot.incoming else shot.dest
	var ray: Vector2 = (Vector2(eye.x, eye.z) - enemy) / maxf(eye.y - .77, .01)
	for i: int in s.roof.cover.size():
		var part: SilentCover06 = s.roof.cover[i]
		var prop: MeshInstance3D = _props[i]
		var top: float = prop.mesh.get_aabb().end.y
		var occluded: bool = _blocks(part.rect, at, slope * (top - .27))
		if shot.active() and top > .77:
			occluded = occluded or _blocks(part.rect, enemy, ray * (top - .77))
		var amount: float = move_toward(prop.transparency, .913 if occluded else 0., .133)
		prop.transparency = amount
		if part.kind == SilentCover06.Kind.COOLER:
			for fan: Node3D in _fans:
				(fan as MeshInstance3D).transparency = amount
		elif part.kind == SilentCover06.Kind.CONVEYOR:
			var high: bool = _blocks(part.rect, at, slope * 2.311)
			high = high or (shot.active() and _blocks(part.rect, enemy, ray * 1.853))
			for item: Node3D in _parcels:
				(item as MeshInstance3D).transparency = .91 if high else .0


func _blocks(rect: Rect2, start: Vector2, ray: Vector2) -> bool:
	var ext: Rect2 = rect.grow(.373)
	if absf(ray.x) < .001:
		ray.x = .001
	if absf(ray.y) < .001:
		ray.y = .001
	var a: Vector2 = (ext.position - start) / ray
	var b: Vector2 = (ext.end - start) / ray
	var near: float = maxf(minf(a.x, b.x), minf(a.y, b.y))
	var far: float = minf(maxf(a.x, b.x), maxf(a.y, b.y))
	return near <= far and far >= 0. and near < 1.
