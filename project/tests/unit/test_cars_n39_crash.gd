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
