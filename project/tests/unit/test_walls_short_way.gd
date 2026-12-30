extends GutTest
## n45: a box clear of the question to one side is passed over without a call. The answers are those
## of asking every box, to the last bit: 12,000 random cases, many of them exactly on an edge.

const CASES: int = 12000

var _rng: RandomNumberGenerator


func before_each() -> void:
	_rng = RngRegistry.new(45).stream(&"walls")


## Random boxes on a coarse lattice, so points and radii often meet an edge exactly.
func _walls(count: int = 14) -> ArenaWalls:
	var w: ArenaWalls = ArenaWalls.new()
	for i: int in count:
		var at: Vector2 = Vector2(_on_grid(24), _on_grid(12))
		w.boxes.append(Rect2(at, Vector2(0.5 + _on_grid(6), 0.5 + _on_grid(4))))
	return w


func _on_grid(cells: int) -> float:
	return _rng.randi_range(0, cells * 2) * 0.5


func _point() -> Vector2:
	if _rng.randf() < 0.4:
		return Vector2(_on_grid(28), _on_grid(16))
	return Vector2(_rng.randf_range(-1.0, 31.0), _rng.randf_range(-1.0, 17.0))


func _radius() -> float:
	return [0.35, 0.5, 1.0, _rng.randf_range(0.1, 1.4)][_rng.randi_range(0, 3)]


func test_a_body_is_pushed_out_to_the_same_spot() -> void:
	var other: int = 0
	var moved: int = 0
	for n: int in CASES / 40:
		var w: ArenaWalls = _walls()
		for i: int in 40:
			var p: Vector2 = _point()
			var r: float = _radius()
			var want: Vector2 = p
			for b: Rect2 in w.boxes:
				want = ArenaWalls.eject_circle(want, b, r)
			other += int(w.push_out(p, r) != want)
			moved += int(want != p)
	assert_eq(other, 0)
	assert_between(moved, CASES / 10, CASES * 9 / 10, "both kinds of answer were asked for")


func test_a_segment_is_blocked_by_the_same_walls() -> void:
	var other: int = 0
	var hits: int = 0
	for n: int in CASES / 40:
		var w: ArenaWalls = _walls()
		for i: int in 40:
			var a: Vector2 = _point()
			var b: Vector2 = a + (_point() - a) * _rng.randf()
			var want: bool = false
			for box: Rect2 in w.boxes:
				want = want or ArenaWalls._crosses(box, a, b)
			other += int(w.blocks(a, b) != want)
			hits += int(want)
	assert_eq(other, 0)
	assert_between(hits, CASES / 10, CASES * 9 / 10, "both kinds of answer were asked for")


func test_a_spot_on_the_street_is_open_or_not_as_before() -> void:
	var other: int = 0
	var open: int = 0
	for n: int in CASES / 40:
		var w: ArenaWalls = _walls(5)
		var rest: GauntletRest = GauntletRest.new(Rect2(0.0, 0.0, 30.0, 16.0), w.boxes)
		for i: int in 40:
			var p: Vector2 = _point()
			var r: float = _radius()
			var want: bool = true
			for b: Rect2 in w.boxes:
				var out: Vector2 = ArenaWalls.eject_circle(p, b, r)
				want = want and out.distance_to(p) <= GauntletRest.SLACK_M
			other += int(rest.open_at(p, r) != want)
			open += int(want)
	assert_eq(other, 0)
	assert_between(open, CASES / 10, CASES * 9 / 10, "both kinds of answer were asked for")
