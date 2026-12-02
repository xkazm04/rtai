extends GutTest
## Car weapon damage (w07 VC-03): the car armour row of vehicle_combat.json through DamageResist's
## switches, the fighter-hp to car-hp conversion, the state moves, and the time-to-wreck table a
## sedan gives the shipped weapons (the envelope area 03 confirms).

var _rules: VehicleCombatRules = null


func before_each() -> void:
	DamageResist.mode = &""
	DamageResist.floor_mode = &""
	_rules = VehicleCombatRules.load_table(VehicleCombatRules.TABLE)


func after_each() -> void:
	DamageResist.mode = &""
	DamageResist.floor_mode = &""


func _sedan() -> VehicleBody:
	return VehicleBody.new(1, VehicleProfile.load_all()[&"sedan"], Vector2.ZERO, Vector2.RIGHT)


## Hits of `weapon` (table damage x pellets, in fighter hp) that wreck a sedan.
func _to_wreck(weapon: StringName) -> int:
	var w: WeaponSpec = WeaponTable.shipped().weapons[weapon]
	var per_hit: float = _rules.car_hp(&"sedan", w.damage * 0.01 * w.pellets, weapon)
	return ceili(100.0 / per_hit - 1e-9)


func test_every_type_takes_its_resist() -> void:
	var want: Dictionary[StringName, float] = {
		&"pistol": 0.5,
		&"plasma_rifle": 1.5,
		&"rocket_launcher": 2.0,
		&"hand_cannon": 0.6,
		&"electro_gun": 0.5,
		&"flamethrower": 1.2,
		&"burn": 1.2,
	}
	for weapon: StringName in want:
		assert_almost_eq(_rules.factor(weapon), want[weapon], 1e-6, String(weapon))


func test_untyped_hits_are_whole() -> void:
	assert_eq(_rules.factor(&"dent_blast"), 1.0, "ghost moves stay untyped")
	assert_eq(_rules.factor(&"no_such_weapon"), 1.0)


func test_damage_types_off_is_the_before() -> void:
	DamageResist.mode = &"off"
	assert_eq(_rules.factor(&"rocket_launcher"), 1.0)
	assert_eq(_rules.factor(&"pistol"), 1.0)


func test_the_light_floor_follows_its_switch() -> void:
	_rules.armour.light_floor = 0.8
	DamageResist.floor_mode = &"on"
	assert_almost_eq(_rules.factor(&"pistol"), 0.8, 1e-6, "a light round never under the floor")
	assert_almost_eq(_rules.factor(&"gatling"), 0.4, 1e-6, "medium: no floor")
	DamageResist.floor_mode = &"off"
	assert_almost_eq(_rules.factor(&"pistol"), 0.4, 1e-6, "pierce 0.4 under the floor (03, w07 s4)")


func test_resists_are_clamped() -> void:
	_rules.armour.resist[DamageTypes.BLAST] = 9.0
	_rules.armour.resist[DamageTypes.SLASH] = 0.0
	assert_eq(_rules.factor(&"rocket_launcher"), DamageResist.MAX_K)
	var slash: StringName = &""
	for w: WeaponSpec in WeaponTable.shipped().weapons.values():
		if DamageTypes.resisted_type(w.id) == DamageTypes.SLASH:
			slash = w.id
	if slash != &"":
		assert_eq(_rules.factor(slash), DamageResist.MIN_K)


func test_the_conversion_and_the_state_moves() -> void:
	assert_almost_eq(_rules.car_hp(&"sedan", 1.0, &"pistol"), 6.25, 1e-6, "1 x 0.5 / 8 x 100")
	assert_almost_eq(_rules.car_hp(&"van", 1.0, &"pistol"), 50.0 / 11.0, 1e-6)
	var b: VehicleBody = _sedan()
	var rules: VehicleDamage = VehicleDamage.load_rules()
	for i: int in 5:
		assert_false(rules.hurt_by(b, 1.0, &"pistol"))
	assert_eq(b.state, VehicleBody.State.D1, "31.25 hp lost")
	for i: int in 10:
		@warning_ignore("return_value_discarded")
		rules.hurt_by(b, 1.0, &"pistol")
	assert_eq(b.state, VehicleBody.State.D2)
	assert_true(rules.hurt_by(b, 1.0, &"pistol"), "the 16th round wrecks it")


func test_time_to_wreck_table() -> void:
	var rows: Dictionary[StringName, int] = {}
	for weapon: StringName in [
		&"pistol", &"machine_pistol", &"gatling", &"shotgun", &"plasma_rifle", &"hand_cannon"
	]:
		rows[weapon] = _to_wreck(weapon)
	gut.p("hits to wreck a sedan: %s" % rows)
	assert_between(rows[&"pistol"], 12, 20)
	assert_between(rows[&"shotgun"], 5, 9)
	assert_between(rows[&"plasma_rifle"], 3, 6)
	assert_eq(rows[&"gatling"], 40, "pierce 0.4: 40 gatling rounds (03's call, 2-4 s envelope)")
	var mp_s: float = rows[&"machine_pistol"] / 10.0
	assert_between(mp_s, 2.0, 4.0, "machine pistol seconds at 10 Hz")
	var rocket: float = _rules.car_hp(&"sedan", 3.0, &"rocket_launcher")
	rocket += _rules.car_hp(&"sedan", 2.2, &"rocket_launcher")
	assert_almost_eq(rocket, 130.0, 1e-6, "one direct rocket: 75 + 55 splash")
