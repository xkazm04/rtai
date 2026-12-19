extends GutTest
## d40: a hunting cruiser keeps a headway behind another hunting cruiser on its line
## (VehiclePursuitGap): closing inside the headway it lifts, inside half of it it brakes; one that
## is not closing, one in the other lane, or one past Rivet changes nothing; off, nothing changes.


func after_each() -> void:
	CarsN40.override = ""
	CarsN39.override = ""


## [service, pursuit, the cruiser behind] with Rivet's car at `him`, the cruiser behind at x 0
## doing 20 m/s east and another `ahead` m in front doing `lead_mps`, `across` m to its right.
func _pack(him: float, ahead: float, lead_mps: float, across: float = 0.0) -> Array:
	CarsN39.override = "on"
	var svc: VehicleService = VehicleService.new()
	svc.setup(World.build_context(EventBus.new(), DataStore.new(), 1))
	var p: VehicleBody = svc.spawn_parked(&"sedan", Vector2(him, 0.0), Vector2.RIGHT)
	@warning_ignore("return_value_discarded")
	svc.try_enter(p.pos)
	var pu: VehiclePursuit = svc.night.pursuit
	var b: VehicleBody = svc.spawn_parked(VehiclePursuit.KIND, Vector2.ZERO, Vector2.RIGHT)
	b.vel = Vector2.RIGHT * 20.0
	var o: VehicleBody = svc.spawn_parked(
		VehiclePursuit.KIND, Vector2(ahead, across), Vector2.RIGHT
	)
	o.vel = Vector2.RIGHT * lead_mps
	pu.cars.append(o.id)
	pu.cars.append(b.id)
	return [svc, pu, b]


func _ease(made: Array) -> float:
	var svc: VehicleService = made[0]
	var pu: VehiclePursuit = made[1]
	var b: VehicleBody = made[2]
	return VehiclePursuitGap.ease(b, pu, svc, 1.0)


func test_closing_inside_half_the_headway_it_brakes() -> void:
	CarsN40.override = "on"
	assert_eq(_ease(_pack(80.0, 8.0, 10.0)), -1.0)


func test_closing_inside_the_headway_it_lifts() -> void:
	CarsN40.override = "on"
	assert_eq(_ease(_pack(80.0, 18.0, 10.0)), 0.0)


func test_one_not_closing_or_in_the_other_lane_or_past_him_changes_nothing() -> void:
	CarsN40.override = "on"
	assert_eq(_ease(_pack(80.0, 8.0, 25.0)), 1.0)
	assert_eq(_ease(_pack(80.0, 8.0, 10.0, 4.0)), 1.0)
	assert_eq(_ease(_pack(5.0, 8.0, 10.0)), 1.0)


func test_off_nothing_changes() -> void:
	CarsN40.override = "off"
	assert_eq(_ease(_pack(80.0, 8.0, 10.0)), 1.0)
