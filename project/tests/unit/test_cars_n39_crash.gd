extends GutTest
## Night n39 crashes (sim, under CarsN39.on()): a corner that clips a wall is turned off it, a
## head-on hit is not turned, the hard-crash cue fires only with the flag, and the hull marks a
## scrape for the view on both arms.


## Solid for x >= 10: a wall across the car's way east.
class WallWorld:
	extends VehicleWorld

	func solid(x: float, _y: float) -> bool:
		return x >= 10.0


func after_each() -> void:
	CarsN39.override = ""


func _hit(head: Vector2, night: bool) -> VehicleBody:
	CarsN39.override = "on" if night else "off"
	var profiles: Dictionary[StringName, VehicleProfile] = VehicleProfile.load_all()
	var contacts: VehicleContacts = VehicleContacts.new(VehicleDamage.load_rules(), profiles)
	var b: VehicleBody = VehicleBody.new(1, profiles[&"sedan"], Vector2(7.6, 0.0), head)
	b.vel = b.head * 12.0
	contacts.begin()
	contacts.hull(b, WallWorld.new())
	return b


func test_a_clipped_corner_spins_off_the_wall_only_at_night() -> void:
	var slant: Vector2 = Vector2(1.0, 0.5)
	var off: VehicleBody = _hit(slant, false)
	assert_eq(off.spin, 0.0, "the shipped wall only bounces")
	assert_gt(off.scrape, 0.0, "the scrape mark is set on both arms (view only)")
	var on: VehicleBody = _hit(slant, true)
	assert_gt(on.spin, 0.5, "nose down-right into an east wall: turned clockwise, along it")
	assert_eq(on.vel, off.vel, "the bounce itself is unchanged")
	assert_eq(on.hp_lost, off.hp_lost, "and so is the damage")


func test_a_head_on_hit_does_not_spin() -> void:
	assert_almost_eq(_hit(Vector2.RIGHT, true).spin, 0.0, 1e-6)


func test_the_hard_crash_cue_fires_only_with_the_flag() -> void:
	for arm: String in ["off", "on"]:
		CarsN39.override = arm
		var cues: VehicleCues = VehicleCues.new()
		var b: VehicleBody = VehicleBody.new(
			1, VehicleProfile.load_all()[&"sedan"], Vector2.ZERO, Vector2.RIGHT
		)
		var cars: Array[VehicleBody] = [b]
		cues.observe(cars, b, 0, 1)
		b.hp_lost += 30.0
		cues.observe(cars, b, 0, 2)
		var crashes: int = cues.fired.get(&"crash", 0)
		var hard: int = cues.fired.get(&"crash_hard", 0)
		assert_eq(crashes, 1, "the crash cue on both arms")
		assert_eq(hard, 1 if arm == "on" else 0)


func test_a_spin_that_cost_no_hp_still_sounds_as_a_crash_only_with_the_flag() -> void:
	for arm: String in ["off", "on"]:
		CarsN39.override = arm
		var cues: VehicleCues = VehicleCues.new()
		var b: VehicleBody = VehicleBody.new(
			1, VehicleProfile.load_all()[&"sedan"], Vector2.ZERO, Vector2.RIGHT
		)
		var cars: Array[VehicleBody] = [b]
		cues.observe(cars, b, 0, 1)
		b.spin = 2.5  # a PIT: a shove from the side, under the damage floor
		cues.observe(cars, b, 0, 2)
		b.spin = 2.4
		cues.observe(cars, b, 0, 3)
		var crashes: int = cues.fired.get(&"crash", 0)
		assert_eq(crashes, 1 if arm == "on" else 0, "one cue for the spin, none as it dies away")


func test_a_police_cruisers_slide_screeches_at_night() -> void:
	for arm: String in ["off", "on"]:
		CarsN39.override = arm
		var cues: VehicleCues = VehicleCues.new()
		var profiles: Dictionary[StringName, VehicleProfile] = VehicleProfile.load_all()
		var rivet: VehicleBody = VehicleBody.new(1, profiles[&"sedan"], Vector2.ZERO, Vector2.RIGHT)
		var cop: VehicleBody = VehicleBody.new(
			2, profiles[&"police_cruiser"], Vector2(20, 0), Vector2.RIGHT
		)
		cop.art = VehicleCards.POLICE_ART
		cop.vel = Vector2.RIGHT * 14.0
		var cars: Array[VehicleBody] = [rivet, cop]
		cues.observe(cars, rivet, 0, 1)
		cop.sliding = true
		cues.observe(cars, rivet, 0, 2)
		var screech: int = cues.fired.get(&"tyre_screech", 0)
		assert_eq(screech, 1 if arm == "on" else 0)


func test_the_siren_bed_swells_and_bends_with_the_nearest_hunting_cruiser() -> void:
	CarsN39.override = "on"
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = VehicleService.new()
	svc.setup(World.build_context(bus, DataStore.new(), 1))
	var cop: VehicleBody = svc.spawn_parked(VehiclePursuit.KIND, Vector2(200, 0), Vector2.RIGHT, 8)
	assert_eq(VehicleSirenBed.nearest_m(svc, Vector2.ZERO), -1.0, "a parked cruiser: no siren")
	svc.night.pursuit.cursor[cop.id] = 0
	assert_almost_eq(VehicleSirenBed.nearest_m(svc, Vector2.ZERO), 200.0, 0.01, "it hunts")
	assert_eq(VehicleSirenBed.trim_db(-1.0), VehicleSirenBed.FAR_DB, "none hunting: far off")
	assert_eq(VehicleSirenBed.trim_db(200.0), VehicleSirenBed.FAR_DB)
	assert_eq(VehicleSirenBed.trim_db(10.0), 0.0, "on his bumper: full")
	assert_gt(VehicleSirenBed.trim_db(60.0), VehicleSirenBed.trim_db(100.0), "louder as it closes")
	assert_gt(VehicleSirenBed.pitch_for(15.0), 1.0, "closing: higher")
	assert_lt(VehicleSirenBed.pitch_for(-15.0), 1.0, "falling behind: lower")
	assert_almost_eq(VehicleSirenBed.pitch_for(500.0), 1.0 + VehicleSirenBed.PITCH_CAP, 0.001)


func test_no_siren_bed_without_the_flag() -> void:
	CarsN39.override = "off"
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = VehicleService.new()
	svc.setup(World.build_context(bus, DataStore.new(), 1))
	var audio: AudioService = autofree(AudioService.new(AudioTables.shipped(), 1))
	var before: int = audio.get_child_count()
	VehicleSirenBed.mount(audio, svc, bus)
	assert_eq(audio.get_child_count(), before, "flag off: the base's bed, untouched")
	CarsN39.override = "on"
	VehicleSirenBed.mount(audio, svc, bus)
	assert_true(audio.get_child(before) is VehicleSirenBed)
