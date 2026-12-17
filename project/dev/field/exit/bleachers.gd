extends RefCounted
## Assemble the stationary crowd once, then update just the visible
## instance buffers. Arm movements and cheering happen in the vertex shader.
const SITES := preload("res://dev/field/exit/procession.gd")
const FIRST := -10
const LAST := 2846
const NEAR := 39
var _path: ExitRoad04
var _poses: Array[Transform3D] = []
var _id := PackedByteArray()
var _second := PackedByteArray()
var _lanes := PackedInt32Array()
var _offsets := PackedInt32Array()
var _counts := PackedInt32Array()
var _ahead: int = -1
var _route: int = 0


func build(path: ExitRoad04) -> void:
	_path = path
	@warning_ignore("return_value_discarded")
	_counts.resize(8)
	for s: int in range(FIRST, LAST + 1):
		@warning_ignore("return_value_discarded")
		_offsets.append(_poses.size())
		if SITES.clear_lane(s):
			continue
		if ExitRoad04.split(s):
			if s >= 1192 and s <= 1468:
				_rail(s, 1)
				_rail(s, -1)
		else:
			_rail(s, 0)


func _rail(step: int, route: int) -> void:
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
			_poses.append(pos)
			@warning_ignore("return_value_discarded")
			_id.append(id)
			@warning_ignore("return_value_discarded")
			_second.append(row)
			@warning_ignore("return_value_discarded")
			_lanes.append(route)


func update(car: ExitChase04, fans: Array[MultiMesh]) -> void:
	if car.s < _ahead and _route == car.route:
		return
	_route = car.route
	var anchor: int = floori(car.s) - FIRST
	_ahead = int(car.s) + 6
	_counts.fill(0)
	var back: int = _offsets[clampi(anchor - 5, 0, LAST - FIRST)]
	var middle: int = _offsets[clampi(anchor + NEAR, 0, LAST - FIRST)]
	var end: int = _offsets[clampi(anchor + 85, 0, LAST - FIRST)]
	for i: int in range(back, end):
		if (i >= middle and _second[i]) or (_lanes[i] and _lanes[i] != car.route):
			continue
		var id: int = _id[i]
		var count: int = _counts[id]
		if count >= fans[id].instance_count:
			continue
		fans[id].set_instance_transform(count, _poses[i])
		_counts[id] = count + 1
	for id: int in 8:
		fans[id].visible_instance_count = _counts[id]
