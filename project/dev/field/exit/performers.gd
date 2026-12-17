extends Node3D
## Six shared meshes per costume. The advancing driver and the active
## performer use the same metre coordinate, including on the lower road.
const ART := preload("res://dev/field/exit/performer.gd")
const DANCER := preload("res://dev/field/exit/dancer.gd")
const SLOTS := 16
const PARTS := 6
var _path: ExitRoad04
var _batch: Array[MultiMesh] = []
var _count := PackedInt32Array()
var _ink := ShaderMaterial.new()
var _cheer := ShaderMaterial.new()
var _fans: Array[MultiMesh] = []
var _actors: Array[DANCER] = []
var _tone := Color.WHITE
var _calm: bool
var _rails := preload("res://dev/field/exit/bleachers.gd").new()
var _confetti := preload("res://dev/field/exit/confetti.gd").new()


func build(road: ExitRoad04, calm: bool) -> void:
	_path = road
	_rails.build(road)
	_calm = calm
	for j: int in preload("res://dev/field/exit/crowd.gd").ACTIVE:
		_actors.append(DANCER.new())
	_ink.shader = preload("res://dev/field/exit/figure.gdshader")
	_cheer.shader = _ink.shader
	const PATINA := preload("res://dev/field/exit/patina.png")
	_ink.set_shader_parameter(&"patina", PATINA)
	_cheer.set_shader_parameter(&"patina", PATINA)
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
	batch.use_custom_data = mat == _ink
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
	_ink.set_shader_parameter(&"time", 0. if _calm else car.tick * SimClock.TICK_DT)
	_confetti.sync(car)
	_cheer.set_shader_parameter(&"time", car.tick * SimClock.TICK_DT)
	_rails.update(car, _fans)
	var crowd := car.crowd
	for i: int in crowd.count:
		var s: float = crowd.s[i]
		var distance: float = s - car.s
		if distance < -4. or distance > 74.:
			continue
		var place: Transform3D = _path.frame(s, crowd.route[i], crowd.x[i])
		var artist := _actors[i]
		artist.trace(car, i, _calm)
		_tone = Color(
			float(crowd.kind[i]), .5 + .5 * sin(i * 1.942), minf(1., crowd.impact[i] * .063), 1.
		)
		var id: int = crowd.kind[i] * PARTS
		for j: int in artist.parts.size():
			_place(id + (j if j < 6 else j - 4), place * artist.parts[j])
	for i: int in _batch.size():
		_batch[i].visible_instance_count = _count[i]


func _place(index: int, pose: Transform3D) -> void:
	var n: int = _count[index]
	if n < _batch[index].instance_count:
		_batch[index].set_instance_transform(n, pose)
		_batch[index].set_instance_custom_data(n, _tone)
		_count[index] = n + 1
