extends GutTest
## VehicleCover (w07 VC-02): a sedan's hull box stops a fan of 200 rounds through its drawn hull
## at headings 0/30/45/90 (at least 95 %), and rounds that end 0.3 m short of the hull pass
## (0 % blocked at 0 and 90 degrees, at most 10 % at 45).

const FAN: int = 200
const HALF: Vector2 = Vector2(VehicleContacts.HALF_L, VehicleContacts.HALF_W)


func _car(deg: float) -> VehicleBody:
	var head: Vector2 = Vector2.RIGHT.rotated(deg_to_rad(deg))
	return VehicleBody.new(1, VehicleProfile.load_all()[&"sedan"], Vector2(50, 50), head)


func _walls(b: VehicleBody) -> ArenaWalls:
	var w: ArenaWalls = ArenaWalls.new()
	for c: VehicleBody in VehicleCover.of([b] as Array[VehicleBody]):
		w.moving.add(c.pos, c.head, VehicleCover.HALF, c.id)
	return w


## Share of FAN segments from 12 m away through a point inside the hull (golden-ratio spread).
func _through(deg: float) -> float:
	var b: VehicleBody = _car(deg)
	var w: ArenaWalls = _walls(b)
	var right: Vector2 = b.head.orthogonal()
	var n: int = 0
	for k: int in FAN:
		var f: float = lerpf(-2.0, 2.0, fposmod(k * 0.618034, 1.0))
		var s: float = lerpf(-0.8, 0.8, fposmod(k * 0.381966, 1.0))
		var p: Vector2 = b.pos + b.head * f + right * s
		var dir: Vector2 = Vector2.RIGHT.rotated(TAU * k / FAN)
		n += 1 if w.blocks(p + dir * 12.0, p - dir * 12.0) else 0
	return float(n) / FAN


## Share of FAN segments from 12 m away toward the centre that stop 0.3 m outside the hull.
func _short_of(deg: float) -> float:
	var b: VehicleBody = _car(deg)
	var w: ArenaWalls = _walls(b)
	var right: Vector2 = b.head.orthogonal()
	var n: int = 0
	for k: int in FAN:
		var dir: Vector2 = Vector2.RIGHT.rotated(TAU * (k + 0.5) / FAN)
		var lx: float = absf(dir.dot(b.head))
		var ly: float = absf(dir.dot(right))
		var exit_t: float = minf(HALF.x / maxf(lx, 1e-6), HALF.y / maxf(ly, 1e-6))
		var end: Vector2 = b.pos + dir * (exit_t + 0.3)
		n += 1 if w.blocks(b.pos + dir * 12.0, end) else 0
	return float(n) / FAN


func test_rounds_through_the_hull_are_stopped() -> void:
	for deg: float in [0.0, 30.0, 45.0, 90.0]:
		var share: float = _through(deg)
		gut.p("heading %d: %.3f blocked" % [deg, share])
		assert_gte(share, 0.95, "heading %d" % deg)


func test_rounds_short_of_the_hull_pass() -> void:
	gut.p(
		"short of the hull: 0 %.3f, 45 %.3f, 90 %.3f" % [_short_of(0), _short_of(45), _short_of(90)]
	)
	assert_eq(_short_of(0.0), 0.0)
	assert_eq(_short_of(90.0), 0.0)
	assert_lte(_short_of(45.0), 0.10)


func test_one_box_on_the_drawn_hull() -> void:
	var w: ArenaWalls = _walls(_car(90.0))
	assert_eq(w.moving.size(), 1)
	var r: Rect2 = w.moving.bounds()[0]
	assert_almost_eq(r.size, Vector2(1.9, 4.6), Vector2.ONE * 1e-4, "a north-south car")
	assert_almost_eq(r.get_center(), Vector2(50, 50), Vector2.ONE * 1e-4)


func test_a_seized_car_is_no_cover_until_it_wrecks() -> void:
	var b: VehicleBody = _car(0.0)
	b.soul_hijacked = true
	assert_eq(_walls(b).moving.size(), 0)
	b.state = VehicleBody.State.WRECK
	assert_eq(_walls(b).moving.size(), 1)
