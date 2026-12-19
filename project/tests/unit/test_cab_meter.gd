extends GutTest

var trip: CabMeter
var car: VehicleBody


func before_each() -> void:
	trip = CabMeter.new()
	car = VehicleBody.new(1, VehicleProfile.load_all()[&"taxi"], trip.origin, Vector2.LEFT)
	trip.cab = car


func test_both_stops_are_actual_payphones() -> void:
	var gen: CityGen = CityGen.from_tables(CitySystem.DISTRICT, CitySystem.TEXTURES)
	for at: Vector2 in [trip.first, trip.second]:
		var chunk: CityChunk = gen.gen_chunk(
			floori(at.x / SimConst.CHUNK_M), floori(at.y / SimConst.CHUNK_M)
		)
		var found: bool = false
		for i: int in chunk.tex.size():
			var off: int = i * CityChunk.XF_STRIDE
			if chunk.tex[i] != 30 or chunk.xf[off + 3] != 0:
				continue
			var pos: Vector2 = Vector2(chunk.xf[off], chunk.xf[off + 1])
			found = found or pos.distance_to(at) < 0.01
		assert_true(found, "phone at %s" % at)


func test_bank_once_and_restart_blank() -> void:
	_reach(trip.first)
	_foot(trip.first)
	assert_eq(trip.result, CabMeter.Result.BANKED)
	assert_eq(trip.score, trip.first_points)
	var hash_before: PackedByteArray = _state()
	_reach(trip.second)
	_foot(trip.second)
	assert_eq(_state(), hash_before)
	var fresh: CabMeter = CabMeter.new()
	assert_eq(fresh.score, 0)
	assert_eq(fresh.fare, 0)
	assert_eq(fresh.result, CabMeter.Result.LIVE)
	assert_false(fresh.doubled)
	assert_false(fresh.loose)


func test_distance_cannot_be_farmed_or_paid_from_seat() -> void:
	_reach(trip.origin.lerp(trip.first, 0.5))
	var partial: int = trip.fare
	assert_gt(partial, 0)
	assert_lt(partial, trip.first_points)
	_reach(trip.origin)
	_reach(trip.origin.lerp(trip.first, 0.5))
	assert_eq(trip.fare, partial)
	_foot(trip.first)
	assert_eq(trip.score, 0)
	for i: int in trip.bank_ticks:
		_reach(trip.first)
	assert_eq(trip.score, 0)


func test_continue_locks_out_first_phone_and_pays_at_second() -> void:
	_reach(trip.first)
	_reach(trip.first + Vector2.LEFT * (trip.gate_m + 1))
	assert_true(trip.doubled)
	_foot(trip.first)
	assert_eq(trip.score, 0)
	_reach(trip.second)
	_foot(trip.second)
	assert_eq(trip.score, trip.second_points)


func test_wreck_salvage_banks_only_distance_earned() -> void:
	_reach(trip.origin.lerp(trip.first, 0.65))
	car.state = VehicleBody.State.WRECK
	_foot(trip.first)
	assert_eq(trip.result, CabMeter.Result.SALVAGED)
	assert_eq(trip.score, trip.fare)
	assert_gt(trip.score, 0)
	assert_lt(trip.score, trip.first_points)


func test_wreck_clock_never_extends_or_restarts() -> void:
	_reach(trip.first)
	car.state = VehicleBody.State.WRECK
	for i: int in trip.salvage_ticks:
		trip.advance(null, trip.origin, true)
	assert_eq(trip.result, CabMeter.Result.EXPIRED)
	_foot(trip.first)
	assert_eq(trip.score, 0)


func test_wreck_in_last_second_cannot_extend_the_deadline() -> void:
	_reach(trip.first)
	trip.left = trip.bank_ticks - 1
	car.state = VehicleBody.State.WRECK
	_foot(trip.first)
	assert_eq(trip.result, CabMeter.Result.EXPIRED)
	assert_eq(trip.score, 0)


func test_fare_and_drop_progress_change_the_replay_hash_input() -> void:
	_reach(trip.first)
	var before: PackedByteArray = _state()
	trip.fare -= 1
	assert_ne(_state(), before)
	trip.fare += 1
	trip.depositing = 1
	assert_ne(_state(), before)


func test_leaving_phone_interrupts_bank_and_death_loses_it() -> void:
	_reach(trip.first)
	for i: int in trip.bank_ticks - 1:
		trip.advance(null, trip.first, true)
	trip.advance(null, trip.origin, true)
	assert_eq(trip.depositing, 0)
	trip.advance(null, trip.first, false)
	_foot(trip.first)
	assert_eq(trip.result, CabMeter.Result.DOWN)
	assert_eq(trip.score, 0)


func test_replacement_car_abandons_attempt() -> void:
	_reach(trip.first)
	var other: VehicleBody = VehicleBody.new(2, car.profile, car.pos, car.head)
	trip.advance(other, other.pos, true)
	assert_eq(trip.result, CabMeter.Result.ABANDONED)
	assert_eq(trip.score, 0)


func test_phone_needs_the_driver_in_the_taxi_even_if_it_keeps_rolling() -> void:
	_reach(trip.first + Vector2.UP * (trip.gate_m + 0.1))
	car.pos = trip.first
	_foot(trip.first)
	assert_false(trip.reached)
	assert_eq(trip.depositing, 0)
	assert_eq(trip.score, 0)
	_reach(trip.first + Vector2.UP * trip.gate_m)
	assert_true(trip.reached)
	_foot(trip.first + Vector2.UP * trip.drop_m)
	assert_eq(trip.score, trip.first_points)


func test_commit_only_past_the_stripe_and_never_switches_back() -> void:
	_reach(trip.first)
	var stripe: Vector2 = trip.first + Vector2.LEFT * trip.gate_m
	_reach(stripe)
	assert_false(trip.doubled)
	_reach(stripe + Vector2.LEFT * 0.05)
	assert_true(trip.doubled)
	_reach(trip.first)
	_foot(trip.first)
	assert_eq(trip.stop(), trip.second)
	assert_eq(trip.score, 0)


func test_crashing_an_empty_taxi_does_not_buy_a_payout() -> void:
	car.state = VehicleBody.State.WRECK
	_reach(trip.first)
	_foot(trip.first)
	assert_true(trip.loose)
	assert_false(trip.reached)
	assert_eq(trip.fare, 0)
	assert_eq(trip.score, 0)


func test_death_on_the_last_deposit_tick_wins_over_the_fare() -> void:
	_reach(trip.first)
	for i: int in trip.bank_ticks - 1:
		trip.advance(null, trip.first, true)
	assert_eq(trip.depositing, trip.bank_ticks - 1)
	trip.advance(null, trip.first, false)
	assert_eq(trip.result, CabMeter.Result.DOWN)
	assert_eq(trip.score, 0)


func test_full_deposit_on_the_final_salvage_tick_still_counts() -> void:
	_reach(trip.first)
	trip.left = trip.bank_ticks
	car.state = VehicleBody.State.WRECK
	_foot(trip.first)
	assert_eq(trip.result, CabMeter.Result.SALVAGED)
	assert_eq(trip.score, trip.first_points)


func _reach(pos: Vector2) -> void:
	car.pos = pos
	trip.advance(car, pos, true)


func _foot(at: Vector2) -> void:
	for i: int in trip.bank_ticks:
		trip.advance(null, at, true)


func _state() -> PackedByteArray:
	var out: StreamPeerBuffer = StreamPeerBuffer.new()
	trip.write_state(out)
	return out.data_array
