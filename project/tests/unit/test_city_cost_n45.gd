extends GutTest
## n45 city-cost: the city's queries answered from lists made once give what the full walks gave.

const AT: Vector2 = Vector2(1003.0, 1021.0)


class FakeWorld:
	extends CityVehicleWorld

	func hand(snap: PackedFloat64Array) -> void:
		_city.sim = FakeSim.new(snap)
		refresh()


class FakeSim:
	extends CitySimNative
	var snap: PackedFloat64Array

	func _init(records: PackedFloat64Array) -> void:
		snap = records

	func snapshot() -> PackedFloat64Array:
		return snap

	func get_variants() -> PackedByteArray:
		var out: PackedByteArray = PackedByteArray()
		for i: int in 400:
			@warning_ignore("return_value_discarded")
			out.append(i % 9)
		return out


func after_each() -> void:
	VehicleParked.clear()
	VehicleTuning.let_go()
	CarsN39.override = ""
	VehicleTuning.override = ""


## 0 .. 1 from a hash of the actor's index and a salt.
func _spread(i: int, salt: int) -> float:
	return float(hash(i * 8 + salt) % 100003) / 100003.0


## 400 actors of every kind round AT, then one projectile record.
func _snapshot() -> PackedFloat64Array:
	var out: PackedFloat64Array = PackedFloat64Array()
	for i: int in 400:
		var rec: PackedFloat64Array = PackedFloat64Array()
		@warning_ignore("return_value_discarded")
		rec.resize(SimConst.SNAP_STRIDE)
		rec[0] = i
		rec[1] = [SimConst.K_PED, SimConst.K_COP, SimConst.K_CAR, SimConst.K_PCAR][i % 4]
		rec[2] = SimConst.M_DEAD if i % 7 == 0 else 0
		rec[4] = AT.x + _spread(i, 1) * 120.0 - 60.0
		rec[5] = AT.y + _spread(i, 2) * 120.0 - 60.0
		rec[6] = 1.0
		rec[8] = _spread(i, 3) * 12.0
		out.append_array(rec)
	out.append_array([float(SimConst.SNAP_PROJ_BASE), AT.x, AT.y])
	return out


func _slots(snap: PackedFloat64Array, kinds: Array[int], radius: float) -> Array[int]:
	var out: Array[int] = []
	for r: int in range(0, 400 * SimConst.SNAP_STRIDE, SimConst.SNAP_STRIDE):
		var near: bool = (
			Vector2(snap[r + 4], snap[r + 5]).distance_squared_to(AT) <= radius * radius
		)
		if near and kinds.has(int(snap[r + 1])):
			out.append(int(snap[r]))
	return out


func test_the_cars_and_people_near_a_point_are_those_of_a_full_walk() -> void:
	var world: FakeWorld = FakeWorld.new(CitySystem.new(true))
	var snap: PackedFloat64Array = _snapshot()
	world.hand(snap)
	for radius: float in [1.2, 4.0, 7.0, 48.0, 1.0e6]:
		var cars: Array[int] = []
		var recs: PackedFloat64Array = world.cars_near(AT, radius)
		for r: int in range(0, recs.size(), VehicleWorld.CAR_STRIDE):
			cars.append(int(recs[r]))
			assert_eq(int(recs[r + 7]), int(recs[r]) % 9, "its own art")
		assert_eq(cars, _slots(snap, [SimConst.K_CAR, SimConst.K_PCAR], radius))
		var people: Array[int] = []
		recs = world.people_near(AT, radius)
		for r: int in range(0, recs.size(), VehicleWorld.PERSON_STRIDE):
			people.append(int(recs[r]))
			assert_eq(recs[r + 3] > 0.5, int(recs[r]) % 7 == 0, "dead or alive")
		assert_eq(people, _slots(snap, [SimConst.K_PED, SimConst.K_COP], radius))


func test_kerb_cars_of_far_chunks_are_skipped_and_near_ones_keep_their_order() -> void:
	var cards: VehicleCards = VehicleCards.new()
	add_child_autofree(cards)
	VehicleParked.park(Vector2i(9, 0), PackedVector4Array([Vector4(1200, 0, 0, 44)]))
	VehicleParked.park(
		Vector2i(0, 0),
		PackedVector4Array([Vector4(60, 0, 0, 48), Vector4(61, 0, 0, 48), Vector4(2, 3, 1.5, 50)])
	)
	cards.begin(null)
	VehicleParked.put_near(cards, Vector2.ZERO, 60.0)
	assert_eq(cards._ys, PackedFloat32Array([0.0, 3.0]), "on the circle counts, past it not")
	var worn: int = VehicleCards.wear(VehicleBody.State.WRECK, int(2 * 7.0 + 3 * 13.0))
	assert_eq(int(cards._cds[1].b), worn, "the wreck is worn as before")


func test_a_held_preset_is_let_go() -> void:
	CarsN39.override = "on"
	VehicleTuning.hold()
	CarsN39.override = "off"
	VehicleTuning.override = "shipped"
	assert_true(CarsN39.on(), "one answer for the whole step")
	assert_eq(VehicleTuning.active().id, "n39")
	VehicleTuning.let_go()
	assert_false(CarsN39.on())
	assert_eq(VehicleTuning.active().id, "shipped")
