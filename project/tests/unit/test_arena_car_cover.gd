extends GutTest
## The arena walls' moving boxes (w07 VC-02): with none (car combat off) nothing changes; a car's
## boxes stop rounds, record which car stopped one, count as cover_low for blast sight, push bodies
## out except the car Rivet sits in; ArenaCarCombat rewrites them from the service's cars.


func _svc() -> VehicleService:
	var svc: VehicleService = VehicleService.new()
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	svc.setup(World.build_context(bus, data, 1))
	return svc


func _combat(svc: VehicleService, walls: ArenaWalls) -> ArenaCarCombat:
	var c: ArenaCarCombat = ArenaCarCombat.new()
	c.service = svc
	c.walls = walls
	return c


func test_no_moving_boxes_is_the_before() -> void:
	var w: ArenaWalls = ArenaWalls.new()
	assert_false(w.blocks(Vector2(0, 0), Vector2(10, 0)))
	assert_eq(w.moving.hit(Vector2(0, 0), Vector2(10, 0)), -1)
	assert_eq(w.push_out(Vector2(5, 0), 0.4), Vector2(5, 0))
	assert_eq(w.solids(), w.boxes, "nothing moves: the static boxes only")


func test_a_parked_car_stops_rounds_and_names_itself() -> void:
	var svc: VehicleService = _svc()
	var car: VehicleBody = svc.spawn_parked(&"sedan", Vector2(10, 0), Vector2.RIGHT)
	var w: ArenaWalls = ArenaWalls.new()
	_combat(svc, w).refresh()
	assert_eq(w.moving.size(), 1)
	assert_true(w.blocks(Vector2(10, -6), Vector2(10, 6)), "broadside")
	assert_true(w.blocks(Vector2(10, 6), Vector2(10, -6)), "both ways")
	assert_false(w.blocks(Vector2(0, -3), Vector2(20, -3)), "3 m clear of it")
	var s: Shot = Shot.new()
	w.note_strike(s, Vector2(10, -6), Vector2(10, 6))
	assert_eq(w.struck.size(), 1)
	var rec: Array = w.struck[0]
	var owner: int = rec[0]
	var shot: Shot = rec[1]
	assert_eq(owner, car.id)
	assert_same(shot, s)


func test_a_car_is_low_cover_for_blasts() -> void:
	var svc: VehicleService = _svc()
	@warning_ignore("return_value_discarded")
	svc.spawn_parked(&"sedan", Vector2(10, 0), Vector2.RIGHT)
	var w: ArenaWalls = ArenaWalls.new()
	_combat(svc, w).refresh()
	assert_true(w.blocks_kinds(Vector2(10, -5), Vector2(10, 5), ArenaWalls.SOLID))
	assert_false(w.blocks_kinds(Vector2(10, -5), Vector2(10, 5), RivetBlast.HIGH), "not high")


func test_bodies_are_pushed_out_but_not_from_the_driven_car() -> void:
	var svc: VehicleService = _svc()
	var car: VehicleBody = svc.spawn_parked(&"sedan", Vector2(10, 0), Vector2.RIGHT)
	var w: ArenaWalls = ArenaWalls.new()
	var c: ArenaCarCombat = _combat(svc, w)
	c.refresh()
	assert_gt(w.push_out(Vector2(10, 0.2), 0.4).distance_to(Vector2(10, 0.2)), 0.5)
	svc.seat(car)
	c.refresh()
	assert_eq(w.moving.pass_owner, car.id)
	assert_eq(w.push_out(Vector2(10, 0.2), 0.4), Vector2(10, 0.2), "Rivet sits in it")


func test_the_boxes_follow_the_car_and_struck_clears_each_tick() -> void:
	var svc: VehicleService = _svc()
	var car: VehicleBody = svc.spawn_parked(&"sedan", Vector2(10, 0), Vector2.RIGHT)
	var w: ArenaWalls = ArenaWalls.new()
	var c: ArenaCarCombat = _combat(svc, w)
	w.struck.append([car.id, Shot.new(), Vector2.ZERO])
	car.pos = Vector2(30, 0)
	c.step(1, TickInput.new())
	assert_almost_eq(w.moving.bounds()[0].get_center(), Vector2(30, 0), Vector2.ONE * 1e-5)
	assert_eq(w.struck.size(), 0)
	assert_eq(c.cover_boxes().size(), 1)


func test_a_blast_on_the_car_face_shields_only_the_far_side() -> void:
	var svc: VehicleService = _svc()
	@warning_ignore("return_value_discarded")
	svc.spawn_parked(&"sedan", Vector2(10, 0), Vector2.RIGHT)
	var w: ArenaWalls = ArenaWalls.new()
	_combat(svc, w).refresh()
	var face: Vector2 = Vector2(10, -VehicleContacts.HALF_W)
	assert_true(w.blocks_kinds(face, Vector2(10, 5), ArenaWalls.SOLID), "through the car")
	assert_false(w.blocks_kinds(face, Vector2(10, -5), ArenaWalls.SOLID), "the near side")


func test_off_attaches_nothing() -> void:
	ArenaCarCombat.forced = false
	assert_false(ArenaCarCombat.on())
	assert_null(ArenaCarCombat.attach(null, null, _svc()))
