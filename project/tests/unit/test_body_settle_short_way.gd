extends GutTest
## The quick answers of ArenaWalls and BodySettle.walk give what the test of every box gives.

const RADIUS: float = 0.35
const LINES: Array[float] = [0.1, 1.0, 12.0]
const STEPS: Array[float] = [0.05, 0.3, 3.0]

var _rng: RandomNumberGenerator


func before_each() -> void:
	_rng = RngRegistry.new(43).stream(&"walls")


func _point(span: float) -> Vector2:
	return Vector2(_rng.randf_range(-span, span), _rng.randf_range(-span, span))


func _walls(count: int) -> ArenaWalls:
	var walls: ArenaWalls = ArenaWalls.new()
	for i: int in count:
		walls.boxes.append(
			Rect2(_point(6.0), Vector2(_rng.randf_range(0.1, 3.0), _rng.randf_range(0.1, 3.0)))
		)
	return walls


## ArenaWalls.blocks before the shortcut.
func _blocks(walls: ArenaWalls, a: Vector2, b: Vector2) -> bool:
	for box: Rect2 in walls.boxes:
		if box.has_point(a) or box.has_point(b):
			return true
		var c: PackedVector2Array = [
			box.position,
			Vector2(box.end.x, box.position.y),
			box.end,
			Vector2(box.position.x, box.end.y),
		]
		for i: int in 4:
			if Geometry2D.segment_intersects_segment(a, b, c[i], c[(i + 1) % 4]) != null:
				return true
	return false


## BodySettle.walk before the shortcut.
func _walk(from: Vector2, to: Vector2, walls: ArenaWalls) -> Vector2:
	var steps: int = maxi(1, ceili(from.distance_to(to) / BodySettle.STEP_M))
	var at: Vector2 = from
	for i: int in steps:
		var next: Vector2 = walls.push_out(at + (to - from) / steps, RADIUS)
		if _blocks(walls, at, next) and not _blocks(walls, at, at):
			return at
		at = next
	return at


func test_a_segment_is_blocked_by_the_same_boxes() -> void:
	var differ: int = 0
	var blocked: int = 0
	for round_no: int in 60:
		var walls: ArenaWalls = _walls(8)
		for i: int in 100:
			var a: Vector2 = _point(8.0)
			var b: Vector2 = a + _point(LINES[i % 3])
			var want: bool = _blocks(walls, a, b)
			blocked += int(want)
			differ += int(walls.blocks(a, b) != want)
	assert_eq(differ, 0)
	assert_between(blocked, 600, 5400, "both answers come up")


func test_a_body_ends_its_way_on_the_same_spot() -> void:
	var differ: int = 0
	var stopped: int = 0
	for round_no: int in 60:
		var walls: ArenaWalls = _walls(8)
		for i: int in 100:
			var from: Vector2 = _point(8.0)
			if i % 4 != 0:
				from = walls.push_out(from, RADIUS)
			var to: Vector2 = from + _point(STEPS[i % 3])
			var want: Vector2 = _walk(from, to, walls)
			stopped += int(not want.is_equal_approx(to))
			differ += int(BodySettle.walk(from, to, RADIUS, walls) != want)
	assert_eq(differ, 0)
	assert_between(stopped, 600, 5400, "both free ways and stopped ones come up")
