extends GutTest
## Night n39 crash fuse (sim, under CarsN39.on()): a crash that would wreck a car lights it
## instead, it still drives, it blows fuse_s later with a blast that chains, and without the flag
## the service has no fuse and wrecks at once.

const DT: float = SimClock.TICK_DT


## Solid for x >= 30, with one bystander and one sim car the tests place.
class BlastWorld:
	extends VehicleWorld
	var person: Vector2 = Vector2.INF
	var struck: Array[int] = []

	func open_city() -> bool:
		return true

	func solid(x: float, _y: float) -> bool:
		return x >= 30.0

	func people_near(_at: Vector2, _radius: float) -> PackedFloat64Array:
		if person == Vector2.INF:
			return PackedFloat64Array()
		return PackedFloat64Array([7.0, person.x, person.y, 0.0])

	func strike_person(slot: int, _vel: Vector2, kill: bool) -> bool:
		struck.append(slot)
		return kill


func after_each() -> void:
	CarsN39.override = ""


func _service(night: bool, world: VehicleWorld) -> VehicleService:
	CarsN39.override = "on" if night else "off"
	var svc: VehicleService = VehicleService.new()
	svc.setup(World.build_context(EventBus.new(), DataStore.new(), 1))
	svc.world = world
	return svc


## Drives car 1 flat out into the wall at x 30 for `ticks`.
func _ram_the_wall(svc: VehicleService, ticks: int) -> VehicleBody:
	var car: VehicleBody = svc.cars[0]
	if svc.driving == null:
		@warning_ignore("return_value_discarded")
		svc.try_enter(car.pos)
		car.vel = Vector2.RIGHT * 28.0
		car.hp_lost = 40.0
	for t: int in ticks:
		svc.step(
			t, TickInput.new(0, 0, -TickInput.AXIS_MAX) if svc.driving != null else TickInput.new()
		)
	return car


func test_without_the_flag_the_wall_wrecks_at_once() -> void:
	var svc: VehicleService = _service(false, BlastWorld.new())
	@warning_ignore("return_value_discarded")
	svc.spawn_parked(&"sedan", Vector2(20, 0), Vector2.RIGHT)
	assert_null(svc.night)
	var car: VehicleBody = _ram_the_wall(svc, 30)
	assert_eq(car.state, VehicleBody.State.WRECK)
	assert_null(svc.driving, "thrown out of the wreck")


func test_a_wrecking_crash_lights_the_fuse_and_the_car_still_drives() -> void:
	var svc: VehicleService = _service(true, BlastWorld.new())
	@warning_ignore("return_value_discarded")
	svc.spawn_parked(&"sedan", Vector2(20, 0), Vector2.RIGHT)
	var car: VehicleBody = _ram_the_wall(svc, 30)
	assert_eq(car.state, VehicleBody.State.D2, "burning, not wrecked")
	assert_true(svc.night.fuse.blast.fuses.has(car.id))
	assert_between(car.fire_t, 0.0, 0.5, "the fire the view draws")
	assert_eq(svc.driving, car, "Rivet is still in it")
	assert_eq(svc.night.fuse.blown, 0)


func test_the_fuse_blows_and_the_blast_chains_and_kills() -> void:
	var world: BlastWorld = BlastWorld.new()
	var svc: VehicleService = _service(true, world)
	@warning_ignore("return_value_discarded")
	svc.spawn_parked(&"sedan", Vector2(20, 0), Vector2.RIGHT)
	var near: VehicleBody = svc.spawn_parked(&"sedan", Vector2(28.5, 3.2), Vector2.RIGHT)
	var far: VehicleBody = svc.spawn_parked(&"sedan", Vector2(26, 30), Vector2.RIGHT)
	near.hp_lost = 50.0
	var car: VehicleBody = _ram_the_wall(svc, 30)
	world.person = car.pos + Vector2(0, -3)
	var fuse_ticks: int = svc.night.fuse.blast.fuse_ticks
	@warning_ignore("return_value_discarded")
	_ram_the_wall(svc, fuse_ticks + 5)
	assert_eq(car.state, VehicleBody.State.WRECK, "blown after the fuse")
	assert_eq(svc.night.fuse.blown, 1)
	assert_null(svc.driving)
	assert_eq(world.struck, [7], "the bystander inside blast_m")
	assert_true(
		svc.night.fuse.blast.fuses.has(near.id), "the hurt neighbour is pushed over and lit"
	)
	assert_eq(near.state, VehicleBody.State.D2)
	assert_gt(near.pos.distance_to(Vector2(28.5, 3.2)), 0.3, "and shoved off its spot")
	assert_eq(far.hp_lost, 0.0, "out of reach: untouched")
	for t: int in fuse_ticks + 5:
		svc.step(1000 + t, TickInput.new())
	assert_eq(near.state, VehicleBody.State.WRECK, "the ripple: one fuse later")
	assert_eq(svc.night.fuse.blown, 2)


func test_the_fuse_is_hashed_only_with_the_flag() -> void:
	var sizes: Array[int] = []
	for night: bool in [false, true]:
		var svc: VehicleService = _service(night, BlastWorld.new())
		@warning_ignore("return_value_discarded")
		svc.spawn_parked(&"sedan", Vector2(20, 0), Vector2.RIGHT)
		var out: StreamPeerBuffer = StreamPeerBuffer.new()
		svc.write_state(out)
		sizes.append(out.get_size())
	assert_gt(sizes[1], sizes[0], "off writes exactly what it wrote before")


func test_outside_the_city_a_crash_wrecks_at_once_even_at_night() -> void:
	var svc: VehicleService = _service(true, VehicleWorld.new())
	var car: VehicleBody = svc.spawn_parked(&"sedan", Vector2(20, 0), Vector2.RIGHT)
	@warning_ignore("return_value_discarded")
	svc.try_enter(car.pos)
	svc.step(0, TickInput.new())
	car.hp_lost = svc.rules.hp
	car.state = VehicleBody.State.WRECK
	svc.step(1, TickInput.new())
	assert_eq(car.state, VehicleBody.State.WRECK, "a stage or an arena keeps its own wrecks")
	assert_false(svc.night.fuse.blast.fuses.has(car.id))
