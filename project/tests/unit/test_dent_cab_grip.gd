extends GutTest
## Measure the real palm vertices on the deformed card in projected pixels.

var _previous: ViewMode
var _pilot: DentCabPilot
var _car: VehicleBody


func before_each() -> void:
	_previous = ViewMode.shared()
	_car = VehicleBody.new(1, VehicleProfile.new(), Vector2.ZERO, Vector2.RIGHT)
	_pilot = DentCabPilot.new()
	add_child_autofree(_pilot)


func after_each() -> void:
	ViewMode._shared = _previous


func test_both_steering_palms_touch_the_rim_in_each_upright_card() -> void:
	for camera: String in ["tilt", "combo"]:
		ViewMode.select(camera)
		for heading: int in 8:
			if heading == 6:
				continue  # Rear view uses the overhead arms.
			var gap: float = 0.0
			for skew: float in [-20.0, 0.0, 20.0]:
				_car.head = Vector2.from_angle(heading * PI / 4.0 + deg_to_rad(skew))
				for turn: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
					_pilot.drive(_car, 1.0, turn)
					gap = maxf(gap, _palm_gap())
			assert_lt(gap, 2.0, "%s heading %d" % [camera, heading])


func _palm_gap() -> float:
	var vm: ViewMode = ViewMode.shared()
	var sprite: Sprite2D = _pilot._body
	var row: int = sprite.frame_coords.y
	var is_low: bool = vm.art == "p55"
	var left: Vector2 = (DentStringSteer.LEFT_55 if is_low else DentStringSteer.LEFT_70)[row]
	var right: Vector2 = (DentStringSteer.RIGHT_55 if is_low else DentStringSteer.RIGHT_70)[row]
	var radius: Vector2 = (left - right) * 0.5
	if sprite.flip_h:
		radius.y = -radius.y
	var farthest: float = 0.0
	for palm: Vector2 in [radius, -radius]:
		var vertex: int = _pilot._bend._rest.find(palm)
		if vertex < 0:
			return INF
		var point: Vector2 = sprite.transform * _pilot._bend.polygon[vertex]
		farthest = maxf(farthest, _rim_distance(vm.ground_of(point.rotated(_car.head.angle()))))
	return farthest


func _rim_distance(point: Vector2) -> float:
	var best: float = INF
	var a: Vector2 = Vector2.ZERO
	for i: int in 25:
		var b: Vector2 = Vector2.from_angle(i * TAU / 24.0) * _pilot._rim
		b = ViewMode.shared().ground_of(b.rotated(_car.head.angle()))
		if i > 0:
			var nearest: Vector2 = Geometry2D.get_closest_point_to_segment(point, a, b)
			best = minf(best, nearest.distance_to(point))
		a = b
	return best


func test_no_folded_triangles_at_full_lock_or_while_sitting_down() -> void:
	for camera: String in ["tilt", "combo"]:
		ViewMode.select(camera)
		for heading: int in 8:
			if heading == 6:
				continue
			_car.head = Vector2.from_angle(heading * PI / 4.0)
			var least: float = INF
			for turn: float in [-1.0, 1.0]:
				for seat: float in [0.0, 1.0]:
					_pilot.drive(_car, seat, turn)
					least = minf(least, _least_area())
			assert_gt(least, 0.0, "%s heading %d" % [camera, heading])


func _least_area() -> float:
	var least: float = INF
	var vertices: PackedVector2Array = _pilot._bend.polygon
	for triangle: PackedInt32Array in _pilot._bend.polygons:
		var a: Vector2 = vertices[triangle[0]]
		var b: Vector2 = vertices[triangle[1]]
		var c: Vector2 = vertices[triangle[2]]
		least = minf(least, (b - a).cross(c - a))
	return least


func test_rear_and_overhead_grips_share_the_wheel_during_pickup() -> void:
	for camera: String in ["top", "tilt", "combo"]:
		ViewMode.select(camera)
		for heading: int in 8:
			if camera != "top" and heading != 6:
				continue
			_car.head = Vector2.from_angle(heading * PI / 4.0)
			_pilot.rotation = _car.head.angle()
			var miss: float = 0.0
			for turn: float in [-1.0, 0.0, 1.0]:
				for seat: float in [0.0, 0.5, 1.0]:
					_pilot.drive(_car, seat, turn)
					for i: int in 2:
						var angle: float = PI * (i - 0.5) + _pilot._twist
						var rim: Vector2 = Vector2.from_angle(angle) * _pilot._rim
						var hand: Vector2 = _pilot._top.grip_world(i)
						miss = maxf(miss, _pilot.to_global(rim).distance_to(hand))
			assert_lt(miss, 0.01, "%s heading %d" % [camera, heading])


func test_a_still_pose_follows_cab_swaps_and_live_view_changes() -> void:
	ViewMode.select("combo")
	var vm: ViewMode = ViewMode.shared()
	var revision: int = ViewMode.revision
	_pilot.drive(_car, 1.0, 0.0)
	var first: Transform2D = _pilot._body.transform
	var mount: Vector2 = _pilot.position
	var strip: Texture2D = _pilot._body.texture
	_car.art = 6
	_pilot.drive(_car, 1.0, 0.0)
	assert_gt(_pilot.position.x, mount.x)
	assert_eq(_pilot._body.transform, first)
	vm.set_pitch(60.0)
	_pilot.drive(_car, 1.0, 0.0)
	assert_ne(_pilot._body.transform, first)
	assert_eq(_pilot._body.texture, strip)
	vm.art = "p55"
	_pilot.drive(_car, 1.0, 0.0)
	assert_ne(_pilot._body.texture, strip)
	vm.set_pitch(90.0)
	_pilot.drive(_car, 1.0, 0.0)
	assert_true(_pilot._top.visible)
	assert_false(_pilot._body.visible)
	ViewMode.revision = revision
