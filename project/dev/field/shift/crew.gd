extends Node3D
## A short breadcrumb trail makes the crew round corners behind their leader.
var actors: Array[ShiftActor01] = []
var _lines := preload("res://dev/field/shift/lines.gd").new()
var _ring: MeshInstance3D
var _gold: MeshInstance3D
var _shackle: MeshInstance3D
var _ink := ShaderMaterial.new()
var _trail: Array[Vector2] = []
var _last := Vector2.ZERO
var _stations: Array[Vector2] = [Vector2(-.526, 0.), Vector2(-2.282, -1.147), Vector2(-2.456, .445)]
var _motion: bool
var _walking: bool = false


func build(material: Material, calm: bool) -> void:
	_motion = not calm
	for kind: int in 3:
		var agent := ShiftActor01.new()
		add_child(agent)
		agent.build(kind, material)
		var footprint := Vector2(2.28, 1.73) if kind == 2 else Vector2(1.823, 1.368)
		preload("res://dev/field/shift/pool.gd").cast(agent, footprint, Vector2(0, .029), .97)
		actors.append(agent)
	const Safe = preload("res://dev/field/shift/counter.gd")
	const Coat = preload("res://dev/field/shift/canteen.gd")
	_gold = ShiftKit01.mount(actors[0].body, Safe.new().briefcase(), material)
	_gold.rotation.x = PI * .5
	_gold.visible = false
	_shackle = ShiftKit01.mount(self, Coat.new().collar(), material)
	_shackle.scale = Vector3(3.21, 1.94, 3.21)
	_shackle.visible = false
	var circle := PlaneMesh.new()
	circle.size = Vector2(2.23, 2.23)
	_ink.shader = preload("res://dev/field/shift/ring.gdshader")
	_ring = ShiftKit01.mount(self, circle, _ink)
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func sync(c: ShiftCase01) -> void:
	var q: ShiftQuay01 = c.quay
	var pos: Vector2 = q.at
	var walk: bool = c.mode == ShiftCase01.Mode.WALK
	if walk and not _walking:
		_start_line(c)
	_walking = walk
	if _trail.is_empty() or pos.distance_to(_last) >= .125:
		_trail.push_front(pos)
		if _trail.size() > 34:
			@warning_ignore("return_value_discarded")
			_trail.pop_back()
		_last = pos
	for i: int in 3:
		var order: int = posmod(i - c.leader, 3)
		if not c.available(i):
			_detain(c, i)
			continue
		if c.debt and order > 0:
			order = 1
		var dest: Vector2 = _mark(q, order, i, walk)
		_follow(c, i, dest, walk)
	_gold.visible = c.carries_gold() and c.paid >= 20
	if _gold.visible:
		var grab := smoothstep(20., 46., c.paid)
		_gold.position = Vector3(0, .979 + (1. - grab) * 1.71, -.387)
		_gold.rotation.z = .056 + .614 * (1. - grab)
	_ring.position = actors[c.leader].position + Vector3.UP * .021
	_ink.set_shader_parameter(&"beat", .5 + .5 * sin(c.tick * .056) if _motion else .5)


func _start_line(c: ShiftCase01) -> void:
	_trail.clear()
	var p: Vector2 = c.quay.at
	_trail.append(p)
	_last = p
	for k: int in [1, 2]:
		var index := (c.leader + k) % 3
		if not c.available(index):
			continue
		var before: Vector3 = actors[index].position
		var place := Vector2(before.x, before.z)
		for j: int in range(1, 13):
			_trail.append(p.lerp(place, j / 12.))
		p = place


func _mark(q: ShiftQuay01, order: int, who: int, walking: bool) -> Vector2:
	if walking:
		if order == 0:
			return q.at
		var lag: int = 12 * order
		if _trail.size() > lag:
			return _lane(q, _trail[lag], order)
		return q.at + Vector2(-1.48 * order, -.46)
	if q.at.distance_to(q.SPOTS[0]) < 2.4:
		return _stations[who] + q.SPOTS[0]
	var x: float = 0. if order == 0 else (-1.42 if order == 1 else 1.34)
	return q.at + Vector2(x, .51 if order else 0.)


func _lane(q: ShiftQuay01, here: Vector2, order: int) -> Vector2:
	var weight := smoothstep(.54, 1.44, absf(here.y - q.at.y))
	if weight < .005:
		return here
	var x := here.x - q.at.x
	var side := 1. if x > .441 else -1.
	if here.y < 5.464 and here.y > -3.621 and q.at.x < -3.15:
		side = 1.
	if order == 2:
		side *= -1.
	for hand: float in [side, -side]:
		var aim := q.at.x + hand * (.974 if order == 1 else .641)
		var total := clampf(aim - here.x, -1.074, 1.074)
		var candidate := Vector2(here.x + weight * total, here.y)
		var probe := Vector2(signf(total) * .121, 0.)
		if q.accessible(candidate) and q.accessible(candidate + probe):
			return candidate
	return here


func _follow(c: ShiftCase01, i: int, to: Vector2, walking: bool) -> void:
	var node: ShiftActor01 = actors[i]
	var p := Vector3(to.x, 0., to.y)
	var d: Vector3 = p - node.position
	var yaw: float = atan2(d.x, d.z) if d.length_squared() > .001 else node.rotation.y
	var talking: bool = not walking
	if talking:
		var point := Vector3(c.quay.at.x, .0, c.quay.at.y - 1.623)
		if c.site == 0:
			point = Vector3(3., 0., 6.224)
		yaw = atan2(point.x - p.x, point.z - p.z)
		if c.site != 0:
			yaw = atan2(point.x - p.x, 1.43) if absf(point.x - p.x) > .05 else .087
		elif i == 2:
			yaw = .714
		elif i == 1:
			yaw = .805
		elif i == 0:
			yaw = 1.059
	var shift: float = minf(.136, d.length())
	var pace: float = .127 if talking else .145
	node.position = node.position.move_toward(p, pace)
	node.rotation.y = lerp_angle(node.rotation.y, yaw, .187)
	if c.tick == 0:
		node.position = p
		node.rotation.y = yaw
		shift = 0.
	_pose(c, i, shift, talking)


func _detain(c: ShiftCase01, i: int) -> void:
	var node := actors[i]
	node.animate(c.tick, 0., false, false)
	var bow := smoothstep(0., 29., c.paid)
	node.head.rotation.x += bow * .538
	node.body.rotation.z += .074 * bow
	_shackle.visible = true
	_shackle.position = (
		node.position + Vector3.UP * ((1.914 if i == 1 else .741) + 1.3 * (1. - bow))
	)


func _pose(c: ShiftCase01, i: int, shift: float, talking: bool) -> void:
	var node := actors[i]
	var voice: int = c.leader
	if c.mode == ShiftCase01.Mode.TALK:
		voice = _lines.speaker(c)
	var speaker: bool = talking and i == voice
	node.animate(c.tick, shift, speaker, c.mode == ShiftCase01.Mode.WORK and speaker)
	if talking and c.mode == ShiftCase01.Mode.WORK:
		node.operate(c.trades, speaker)
	elif talking and c.page == ShiftCase01.Page.FINDING and speaker:
		node.salute(c.age)
	if c.site == 0 and talking and i == 0:
		node.head.rotation.y -= .183
	if _motion and c.aired >= 18 and c.aired < 54:
		_recoil(node, c.aired - 18)


func _recoil(node: ShiftActor01, age: int) -> void:
	var shock: float = sin(minf(1., age / 36.) * PI) * (1. - age / 36.)
	node.head.rotation.x += .699 * shock
	node.head.rotation.z -= .34 * shock
	node.body.rotation.z = .18 * shock
