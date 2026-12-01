extends GutTest
## n35 deaths D1: a robot's death is keyed on the killing blow's damage type (DamageTypes), not on
## the weapon id; NONE and electric keep the power-down; DeathPipe.kill_robot names the death.

var _rig: CutRig


func before_each() -> void:
	_rig = CutRig.new()
	_rig.actor_id = 3


func after_each() -> void:
	_rig.free()


func test_the_type_comes_from_the_weapon() -> void:
	assert_eq(RobotDeathType.of_kill(&"pistol", &"shot"), DamageTypes.PIERCE)
	assert_eq(RobotDeathType.of_kill(&"katana", &"shot"), DamageTypes.SLASH)
	assert_eq(RobotDeathType.of_kill(&"chainsaw", &"shot"), DamageTypes.REND)
	assert_eq(RobotDeathType.of_kill(&"plasma_rifle", &"shot"), DamageTypes.PLASMA)
	assert_eq(RobotDeathType.of_kill(&"flamethrower", &"shot"), DamageTypes.FIRE)
	assert_eq(RobotDeathType.of_kill(&"rocket_launcher", &"blown"), DamageTypes.BLAST)
	assert_eq(RobotDeathType.of_kill(&"electro_baton", &"shot"), DamageTypes.ELECTRIC)


func test_a_burn_is_fire_and_an_unnamed_blast_is_blast() -> void:
	assert_eq(RobotDeathType.of_kill(&"pistol", &"burned"), DamageTypes.FIRE, "a burning body")
	assert_eq(RobotDeathType.of_kill(&"", &"burned"), DamageTypes.FIRE)
	assert_eq(RobotDeathType.of_kill(&"deploy_dent", &"blown"), DamageTypes.BLAST)
	assert_eq(RobotDeathType.of_kill(&"deploy_dent", &"shot"), DamageTypes.NONE, "unknown = NONE")
	assert_eq(RobotDeathType.of_kill(&"pistol", &"blown"), DamageTypes.PIERCE, "the weapon first")


func test_the_dev_force_wins_only_with_a_known_type() -> void:
	assert_eq(RobotDeathType.of_kill(&"pistol", &"shot", "blunt"), DamageTypes.BLUNT)
	assert_eq(RobotDeathType.of_kill(&"pistol", &"shot", "nope"), DamageTypes.PIERCE)
	assert_eq(RobotDeathType.of_kill(&"pistol", &"shot", ""), DamageTypes.PIERCE)


func test_each_type_has_its_own_death_and_electric_keeps_the_power_down() -> void:
	var seen: Dictionary[StringName, bool] = {}
	for t: StringName in [
		DamageTypes.PIERCE,
		DamageTypes.SLASH,
		DamageTypes.REND,
		DamageTypes.PLASMA,
		DamageTypes.FIRE,
		DamageTypes.BLAST,
		DamageTypes.BLUNT
	]:
		var kind: StringName = RobotDeathType.kind_of(t, true)
		assert_ne(kind, RobotDeathType.STANDARD, String(t))
		assert_false(seen.has(kind), "distinct: %s" % kind)
		seen[kind] = true
	assert_eq(seen.size(), 7)
	assert_eq(RobotDeathType.kind_of(DamageTypes.ELECTRIC, true), RobotDeathType.STANDARD)
	assert_eq(RobotDeathType.kind_of(DamageTypes.NONE, true), RobotDeathType.STANDARD)
	assert_eq(RobotDeathType.kind_of(&"acid", true), RobotDeathType.STANDARD)


func test_the_flag_off_keeps_every_robot_on_the_power_down() -> void:
	for t: StringName in DamageTypes.ALL:
		assert_eq(RobotDeathType.kind_of(t, false), RobotDeathType.STANDARD, String(t))


func test_kill_robot_names_the_type_death_and_powers_the_rig_down() -> void:
	var pipe: DeathPipe = DeathPipe.make(ReactTable.shipped())
	var want: StringName = &"robot_melted" if RobotDeathType.on() else &"death_robot"
	assert_eq(pipe.kill_robot(_rig, Vector2.LEFT, DamageTypes.PLASMA), want)
	assert_eq(_rig.react.kind, &"death_robot", "the rig under the card still powers down")
	assert_eq(pipe.kill_robot(_rig, Vector2.LEFT), &"death_robot", "NONE = today's death")


func test_only_an_explicit_robot_variant_is_a_blade_fatality() -> void:
	var table: SignatureKillTable = SignatureKillTable.load_table()
	assert_null(RobotDeathType.blade_row(table, &"pistol", &"robot_thug"), "not a blade")
	assert_null(RobotDeathType.blade_row(table, &"katana", &""), "no archetype")
	assert_null(RobotDeathType.blade_row(table, &"katana", &"war_machine"), "no war machine row")
	assert_null(RobotDeathType.blade_row(null, &"katana", &"robot_thug"))


func test_the_flag_reads_on_and_off_and_falls_back_to_the_default() -> void:
	assert_true(RobotDeathType.enabled("on"))
	assert_false(RobotDeathType.enabled("off"))
	assert_eq(RobotDeathType.enabled(""), RobotDeathType.DEFAULT_ON)
	assert_eq(RobotDeathType.enabled("maybe"), RobotDeathType.DEFAULT_ON)
