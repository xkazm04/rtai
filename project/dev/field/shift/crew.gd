extends Node3D
## A short breadcrumb trail makes the crew round corners behind their leader.
var actors: Array[ShiftActor01] = []
var _lines := preload("res://dev/field/shift/lines.gd").new()
var _ring: MeshInstance3D
var _ink := ShaderMaterial.new()
var _trail: Array[Vector2] = []
var _last := Vector2.ZERO
var _stations: Array[Vector2] = [Vector2.ZERO, Vector2(-1.164, -1.335), Vector2(-2.266, -.485)]
var _motion: bool
var _walking: bool = false


func build(material: Material, calm: bool) -> void:
	_motion = not calm
	for kind: int in 3:
		var agent := ShiftActor01.new()
		add_child(agent)
		agent.build(kind, material)
		actors.append(agent)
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
		var dest: Vector2 = _mark(q, order, i, walk)
		_follow(c, i, dest, walk)
	_ring.position = actors[c.leader].position + Vector3.UP * .021
	_ink.set_shader_parameter(&"beat", .5 + .5 * sin(c.tick * .056) if _motion else .5)


func _start_line(c: ShiftCase01) -> void:
	_trail.clear()
	var p: Vector2 = c.quay.at
	_trail.append(p)
	_last = p
	for k: int in [1, 2]:
		var before: Vector3 = actors[(c.leader + k) % 3].position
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
			return _trail[lag]
		return q.at + Vector2(-1.48 * order, -.46)
	if q.at.length() < 2.4:
		return _stations[who]
	var x: float = 0. if order == 0 else (-1.42 if order == 1 else 1.34)
	return q.at + Vector2(x, .51 if order else 0.)


func _follow(c: ShiftCase01, i: int, to: Vector2, walking: bool) -> void:
	var node: ShiftActor01 = actors[i]
	var p := Vector3(to.x, 0., to.y)
	var d: Vector3 = p - node.position
	var yaw: float = atan2(d.x, d.z) if d.length_squared() > .001 else node.rotation.y
	var talking: bool = not walking
	if talking:
		var point := Vector3(c.quay.at.x, .0, c.quay.at.y - 1.623)
		if c.site == 0:
			point = Vector3(3., 0., -1.776)
		yaw = atan2(point.x - p.x, point.z - p.z)
		if c.site != 0:
			yaw = atan2(point.x - p.x, 1.43) if absf(point.x - p.x) > .05 else .087
		elif i == 2:
			yaw = .714
		elif i == 1:
			yaw = .805
		elif i == 0:
			yaw = 2.891
	var shift: float = minf(.136, d.length())
	var pace: float = .127 if talking else .145
	node.position = node.position.move_toward(p, pace)
	node.rotation.y = lerp_angle(node.rotation.y, yaw, .187)
	if c.tick == 0:
		node.position = p
		node.rotation.y = yaw
		shift = 0.
	var voice: int = c.leader
	if c.mode == ShiftCase01.Mode.TALK:
		voice = _lines.speaker(c)
	var speaker: bool = talking and i == voice
	node.animate(c.tick, shift, speaker, c.mode == ShiftCase01.Mode.WORK and speaker)
	if c.site == 0 and talking and i == 0:
		node.head.rotation.y -= .35
	if _motion and c.aired >= 18 and c.aired < 54:
		_recoil(node, c.aired - 18)


func _recoil(node: ShiftActor01, age: int) -> void:
	var shock: float = sin(minf(1., age / 36.) * PI) * (1. - age / 36.)
	node.head.rotation.x += .699 * shock
	node.head.rotation.z -= .34 * shock
	node.body.rotation.z = .18 * shock
