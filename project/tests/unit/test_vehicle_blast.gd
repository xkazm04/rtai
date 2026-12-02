extends GutTest
## VehicleBlast (w07 VC-04): D2 by weapon fire lights a fuse that runs fuse_s, a car wrecked
## outright blows at once, a blown car never blows again, the chain takes the cars near the hull
## in car order, and the falloff is linear.

var _rules: VehicleDamage = VehicleDamage.load_rules()


func _car(id: int, at: Vector2) -> VehicleBody:
	return VehicleBody.new(id, VehicleProfile.load_all()[&"sedan"], at, Vector2.RIGHT)


func _blast() -> VehicleBlast:
	return VehicleBlast.from_rules(VehicleCombatRules.shipped())


func test_d2_lights_a_fuse_of_fuse_s() -> void:
	var f: VehicleBlast = _blast()
	var b: VehicleBody = _car(1, Vector2.ZERO)
	b.state = VehicleBody.State.D2
	assert_false(f.hurt(b, VehicleBody.State.D1))
	assert_eq(f.fuses[1], 4 * SimClock.TICK_RATE, "fuse_s 4")
	for t: int in 4 * SimClock.TICK_RATE - 1:
		assert_eq(f.tick().size(), 0)
	assert_eq(f.tick(), PackedInt32Array([1]), "blows on the last fuse tick")
	assert_false(f.fuses.has(1))


func test_a_second_hit_does_not_restart_the_fuse() -> void:
	var f: VehicleBlast = _blast()
	var b: VehicleBody = _car(1, Vector2.ZERO)
	b.state = VehicleBody.State.D2
	@warning_ignore("return_value_discarded")
	f.hurt(b, VehicleBody.State.D1)
	@warning_ignore("return_value_discarded")
	f.tick()
	@warning_ignore("return_value_discarded")
	f.hurt(b, VehicleBody.State.D2)
	assert_eq(f.fuses[1], 4 * SimClock.TICK_RATE - 1)


func test_wrecked_outright_blows_now_and_only_once() -> void:
	var f: VehicleBlast = _blast()
	var b: VehicleBody = _car(1, Vector2.ZERO)
	b.state = VehicleBody.State.WRECK
	assert_true(f.hurt(b, VehicleBody.State.INTACT))
	f.blow(b, _rules)
	assert_false(f.hurt(b, VehicleBody.State.INTACT), "spent")
	assert_eq(b.hp_lost, _rules.hp)


func test_a_wreck_staying_a_wreck_does_not_blow() -> void:
	var f: VehicleBlast = _blast()
	var b: VehicleBody = _car(1, Vector2.ZERO)
	b.state = VehicleBody.State.WRECK
	assert_false(f.hurt(b, VehicleBody.State.WRECK), "a crash wreck or Dent's: not ours")


func test_chain_order_and_reach() -> void:
	var f: VehicleBlast = _blast()
	var cars: Array[VehicleBody] = [
		_car(3, Vector2(0, 4.0)),
		_car(1, Vector2.ZERO),
		_car(2, Vector2(0, -3.0)),
		_car(4, Vector2(0, 9.0))
	]
	var hit: Array[VehicleBody] = f.chained(cars, Vector2.ZERO, 1)
	assert_eq(hit.size(), 2, "3.5 m from the hull: 4 m and 3 m away, not 9 m")
	assert_eq(hit[0].id, 3, "car order")
	assert_eq(hit[1].id, 2)
	f.spent[2] = true
	assert_eq(f.chained(cars, Vector2.ZERO, 1).size(), 1, "a spent car takes no chain")


func test_falloff_is_linear() -> void:
	assert_eq(VehicleBlast.falloff(0.0, 4.5), 1.0)
	assert_almost_eq(VehicleBlast.falloff(1.5, 4.5), 2.0 / 3.0, 1e-6)
	assert_eq(VehicleBlast.falloff(4.5, 4.5), 0.0)
	assert_eq(VehicleBlast.falloff(9.0, 4.5), 0.0)


func test_state_bytes_follow_the_fuses() -> void:
	var f: VehicleBlast = _blast()
	var a: StreamPeerBuffer = StreamPeerBuffer.new()
	f.write_state(a)
	var b: VehicleBody = _car(1, Vector2.ZERO)
	b.state = VehicleBody.State.D2
	@warning_ignore("return_value_discarded")
	f.hurt(b, VehicleBody.State.D1)
	var c: StreamPeerBuffer = StreamPeerBuffer.new()
	f.write_state(c)
	assert_ne(a.data_array, c.data_array)
