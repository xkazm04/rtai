extends Node3D
## Six shared meshes per costume. The advancing driver and the active
## performer use the same metre coordinate, including on the lower road.
const ART := preload("res://dev/field/exit/performer.gd")
const SLOTS := 16
const PARTS := 6
var _path: ExitRoad04
var _batch: Array[MultiMesh] = []
var _count := PackedInt32Array()
var _ink := ShaderMaterial.new()
var _cheer := ShaderMaterial.new()
var _fans: Array[MultiMesh] = []
var _ahead: int = -1
var _confetti := preload("res://dev/field/exit/confetti.gd").new()


func build(road: ExitRoad04, calm: bool) -> void:
	_path = road
	_ink.shader = preload("res://dev/field/exit/figure.gdshader")
	_cheer.shader = _ink.shader
	_cheer.set_shader_parameter(&"stands", true)
	_cheer.set_shader_parameter(&"cheering", not calm)
	add_child(_confetti)
	_confetti.build(road, calm)
	for i: int in 3:
		for part: Mesh in [
			ART.new().body(i),
			preload("res://dev/field/exit/mask.gd").new().head(i),
			ART.new().thigh(i),
			ART.new().shin(i),
			ART.new().arm(i),
			ART.new().hand(i)
		]:
			_batch.append(_pool(part, SLOTS * 2, _ink))
			@warning_ignore("return_value_discarded")
			_count.append(0)
	for i: int in 8:
		var fan := preload("res://dev/field/exit/audience.gd").new().spectator(i)
		_fans.append(_pool(fan, 76, _cheer))


func _pool(mesh: Mesh, cap: int, mat: Material) -> MultiMesh:
	var draw := MultiMeshInstance3D.new()
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = cap
	batch.visible_instance_count = 0
	draw.multimesh = batch
	draw.material_override = mat
	if mat == _cheer:
		draw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(draw)
	return batch


func sync(car: ExitChase04) -> void:
	_count.fill(0)
	_confetti.sync(car)
	_cheer.set_shader_parameter(&"time", car.tick * SimClock.TICK_DT)
	if car.s >= _ahead:
		_ahead = int(car.s) + 6
		_mob(car)
	var crowd := car.crowd
	for i: int in crowd.count:
		var s: float = crowd.s[i]
		var distance: float = s - car.s
		if distance < -4. or distance > 74.:
			continue
		var place: Transform3D = _path.frame(s, crowd.route[i], crowd.x[i])
		var stride: float = car.tick * .282 + i * 1.94
		var t: float = crowd.impact[i] * SimClock.TICK_DT
		var dir: float = signf(crowd.flee[i])
		var running: bool = dir != 0. and absf(crowd.x[i]) < 7.4
		var hip: float = .947 + .032 * cos(stride * 2.) + crowd.height[i]
		if running:
			hip -= .053 + .173 * absf(sin(stride))
		if crowd.kind[i] == 1:
			hip += .084
		place.origin += place.basis.y * hip
		var posture: Vector3 = Vector3(.071, .23 * sin(stride * .54), .081 * cos(stride * .47))
		if running:
			posture = Vector3(.27, dir * 1.24, .117 * sin(stride))
		if crowd.impact[i] > 0:
			posture = Vector3(-t * 8.15, dir * (.941 + t * 4.22), -dir * t * 5.7)
		if crowd.runs[i]:
			posture = Vector3(.0, dir * .87, dir * minf(PI * .5, t * 19.))
		place.basis *= Basis.from_euler(posture)
		_figure(crowd.kind[i] * PARTS, place, stride, running, t)
	for i: int in _batch.size():
		_batch[i].visible_instance_count = _count[i]


func _figure(id: int, hips: Transform3D, angle: float, running: bool, t: float) -> void:
	var turn: float = sin(angle)
	var core := hips.rotated_local(Vector3.UP, turn * .273)
	_place(id, core)
	var face: Transform3D = core.translated_local(Vector3.UP * .51)
	face = face.rotated_local(Vector3.RIGHT, -.21 - .1 * cos(angle) - .4 * minf(1., t * 5.))
	_place(id + 1, face.rotated_local(Vector3.UP, -turn * .316).scaled_local(Vector3.ONE * 1.193))
	for side: int in [-1, 1]:
		var swing: float = side * turn
		var kick: float = -.126 - swing * (.84 if running else .129)
		var knee: float = .23 + maxf(.0, swing) * (.96 if running else .146)
		var shoulder: float = swing * .73 if running else .426 * cos(angle * .5)
		var raised: float = .25 if running else 1.75 + side * .68 * cos(angle * .416)
		if t > .0:
			kick = side * cos(t * 12.) * 1.319 - .46
			knee = .77 + swing * .53
			raised = 1.71 + .71 * sin(t * 16. + side)
			shoulder = side * .577
		var leg := hips.translated_local(Vector3(.114 * side, 0, 0))
		leg = leg.rotated_local(Vector3.RIGHT, kick)
		leg = leg.rotated_local(Vector3.BACK, side * (.139 + minf(.714, t)))
		_place(id + 2, leg)
		var calf := leg.translated_local(Vector3.DOWN * .43)
		_place(id + 3, calf.rotated_local(Vector3.RIGHT, knee))
		var arm := core.translated_local(Vector3(.248 * side, .396, 0))
		arm = arm.rotated_local(Vector3.BACK, side * raised)
		arm = arm.rotated_local(Vector3.RIGHT, shoulder)
		_place(id + 4, arm)
		var wrist := arm.translated_local(Vector3.DOWN * .323)
		_place(id + 5, wrist.rotated_local(Vector3.RIGHT, -1.23 if running else -.844))


func _place(index: int, pose: Transform3D) -> void:
	var n: int = _count[index]
	if n < _batch[index].instance_count:
		_batch[index].set_instance_transform(n, pose)
		_count[index] = n + 1


func _mob(car: ExitChase04) -> void:
	var next: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0]
	var anchor: int = floori(car.s)
	for step: int in range(anchor - 9, anchor + 86):
		if preload("res://dev/field/exit/procession.gd").clear_lane(step):
			continue
		var route: int = car.route if ExitRoad04.split(step) else 0
		if ExitRoad04.split(step) and (not route or step < 1192 or step > 1468):
			continue
		for side: int in [-1, 1]:
			var r: float = sin(step * 18.731 + side * 7.349)
			if sin(step * .17 + side) + r * .5 < -.858:
				continue
			if route and cos(step * .23 + side) < .35:
				continue
			for row: int in 2:
				var lane: float = sin(step * 3.721 + side * 8.947 + row)
				var x: float = side * (8.647 + .271 * r + row * .839)
				var pos := _path.frame(step + lane * .211 + row * .55, route, x)
				var id: int = posmod(step * 7 + side + row * 3 + roundi(lane * 13.4), 8)
				var k: float = .983 + lane * .097 + row * .128
				pos.basis *= Basis(Vector3.UP, -1.149 * side + lane * .47)
				pos.basis = pos.basis.scaled(Vector3.ONE * k)
				if next[id] < _fans[id].instance_count:
					_fans[id].set_instance_transform(next[id], pos)
					next[id] += 1
	for id: int in 8:
		_fans[id].visible_instance_count = next[id]
