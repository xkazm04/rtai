extends GutTest
## VehicleWrecks (w07 VC-05): no ledger = the before (wreck_s); with the car-combat ledger never
## more than cap wrecks are kept, the oldest fades early past cap - room, release drops the car
## (and so its cover box), and the driven car is never removed.

var _rules: VehicleCombatRules = VehicleCombatRules.shipped()


func _cars(n: int) -> Array[VehicleBody]:
	var out: Array[VehicleBody] = []
	for i: int in n:
		var b: VehicleBody = VehicleBody.new(
			i + 1, VehicleProfile.load_all()[&"sedan"], Vector2(i * 6.0, 0), Vector2.RIGHT
		)
		out.append(b)
	return out


func _ledger() -> DecayLedger:
	var w: Dictionary = _rules.wrecks
	return DecayLedger.make(
		_rules.num(w, "linger_s"),
		_rules.num(w, "fade_s"),
		int(_rules.num(w, "cap")),
		int(_rules.num(w, "room"))
	)


func test_no_ledger_keeps_wreck_s() -> void:
	var w: VehicleWrecks = VehicleWrecks.new()
	var cars: Array[VehicleBody] = _cars(1)
	cars[0].state = VehicleBody.State.WRECK
	for t: int in 45 * SimClock.TICK_RATE:
		w.age(cars, null, 45.0)
	assert_eq(cars.size(), 1, "45 s exactly: still there")
	w.age(cars, null, 45.0)
	assert_eq(cars.size(), 0)
	var out: StreamPeerBuffer = StreamPeerBuffer.new()
	w.write_state(out)
	assert_eq(out.get_size(), 0, "nothing hashed without the ledger")


func test_a_wreck_lingers_90_s_then_fades_and_goes() -> void:
	var w: VehicleWrecks = VehicleWrecks.new()
	w.ledger = _ledger()
	var cars: Array[VehicleBody] = _cars(1)
	cars[0].state = VehicleBody.State.WRECK
	for t: int in 60 * SimClock.TICK_RATE:
		w.age(cars, null, 45.0)
	assert_eq(cars.size(), 1, "past wreck_s, still cover")
	assert_eq(w.alpha(1), 1.0)
	for t: int in 31 * SimClock.TICK_RATE:
		w.age(cars, null, 45.0)
	assert_lt(w.alpha(1), 1.0, "fading after 90 s")
	for t: int in 2 * SimClock.TICK_RATE:
		w.age(cars, null, 45.0)
	assert_eq(cars.size(), 0, "released after the 2 s fade")


func test_never_more_than_six_and_the_oldest_fades_early() -> void:
	var w: VehicleWrecks = VehicleWrecks.new()
	w.ledger = _ledger()
	var cars: Array[VehicleBody] = _cars(8)
	var all: Array[VehicleBody] = cars.duplicate()
	var most: int = 0
	for i: int in 8:
		all[i].state = VehicleBody.State.WRECK
		for t: int in 7 * SimClock.TICK_RATE:
			w.age(cars, null, 45.0)
			most = maxi(most, w.ledger.count())
	assert_lte(most, 6, "cap 6")
	assert_gt(w.ledger.early, 0, "past cap - room the oldest starts its fade early")
	assert_false(cars.any(func(b: VehicleBody) -> bool: return b.id == 1), "the oldest went")


func test_the_driven_wreck_stays() -> void:
	var w: VehicleWrecks = VehicleWrecks.new()
	w.ledger = _ledger()
	var cars: Array[VehicleBody] = _cars(1)
	cars[0].state = VehicleBody.State.WRECK
	for t: int in 100 * SimClock.TICK_RATE:
		w.age(cars, cars[0], 45.0)
	assert_eq(cars.size(), 1)
