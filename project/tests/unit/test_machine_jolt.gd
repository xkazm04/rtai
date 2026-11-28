extends GutTest

const PPM: float = 32.0

var _original_view: String


func before_each() -> void:
	_original_view = ViewMode.shared().id
	ViewMode.select("combo")


func after_each() -> void:
	MachineJolt.forced = -1
	ViewMode.select(_original_view)


func _machine(alive: bool = true) -> Fighter:
	var h: Fighter = Fighter.make(Fighter.Kind.GUARD, 7, Vector2(3, 3), 500.0)
	h.machine = true
	h.facing = Vector2.LEFT
	if not alive:
		h.hp = 0.0
	return h


func _pose() -> CastCardPose:
	var pose: CastCardPose = CastCardPose.new()
	pose.sheets = CastCards.current(&"robot_thug")
	pose.hit_hold = 0.2
	pose.opens_on_hit = false
	return pose


func test_jolt_is_on_by_default_and_can_be_disabled() -> void:
	var saved: PackedStringArray = ReplayFlags._cli(true)
	LaunchArgs.parse([])
	assert_true(MachineJolt.on())
	LaunchArgs.parse(["--machine-jolt"])
	assert_true(MachineJolt.on())
	LaunchArgs.parse(["--machine-jolt=off"])
	assert_false(MachineJolt.on())
	LaunchArgs.parse(saved)


func test_peak_is_the_class_tilt_and_push() -> void:
	var peak: int = MachineJolt.RISE_TICKS - 1
	assert_eq(MachineJolt.envelope(peak), 1.0)
	assert_almost_eq(
		absf(MachineJolt.tilt(MachineJolt.HEAVY, Vector2.RIGHT, peak)), deg_to_rad(14.0), 0.0001
	)
	var p: Vector2 = MachineJolt.push(MachineJolt.LIGHT, Vector2.RIGHT, peak, PPM)
	assert_almost_eq(p.x, 0.08 * PPM, 0.0001)


func test_rises_in_two_ticks_and_eases_to_zero() -> void:
	assert_eq(MachineJolt.envelope(-1), 0.0)
	assert_almost_eq(MachineJolt.envelope(0), 0.5, 0.0001)
	var last: float = 1.0
	for age: int in range(MachineJolt.RISE_TICKS, MachineJolt.TICKS):
		var e: float = MachineJolt.envelope(age)
		assert_lt(e, last)
		last = e
	assert_eq(MachineJolt.envelope(MachineJolt.TICKS), 0.0)


func test_leans_and_slides_away_from_the_blow() -> void:
	assert_gt(MachineJolt.tilt(MachineJolt.LIGHT, Vector2.RIGHT, 1), 0.0)
	assert_lt(MachineJolt.tilt(MachineJolt.LIGHT, Vector2.LEFT, 1), 0.0)
	assert_lt(MachineJolt.push(MachineJolt.LIGHT, Vector2.LEFT, 1, PPM).x, 0.0)


func test_class_scales_the_numbers() -> void:
	assert_eq(MachineJolt.class_of(0.5), MachineJolt.LIGHT)
	var a: float = absf(MachineJolt.tilt(MachineJolt.LIGHT, Vector2.RIGHT, 1))
	var b: float = absf(MachineJolt.tilt(MachineJolt.BLAST, Vector2.RIGHT, 1))
	assert_gt(b, a)


func test_weapons_select_the_jolt_even_when_their_hp_overlaps() -> void:
	var classes: Dictionary[StringName, StringName] = {
		&"pistol": &"light",
		&"machine_pistol": &"light",
		&"gatling": &"light",
		&"plasma_rifle": &"light",
		&"gloria": &"light",
		&"homing_shard": &"light",
		&"claw": &"light",
		&"chainsaw": &"heavy",
		&"katana": &"heavy",
		&"plasma_sword": &"heavy",
		&"shotgun": &"heavy",
		&"hand_cannon": &"heavy",
		&"rocket_launcher": &"blast",
		&"mini_nuke": &"blast",
	}
	for weapon: StringName in classes:
		for hp: float in [0.34, 1.5, 3.0, 4.0]:
			assert_eq(MachineJolt.class_of(hp, weapon), classes[weapon], weapon)
	assert_eq(MachineJolt.class_of(2.0, &"unknown"), MachineJolt.HEAVY)


func test_card_reads_only_its_own_wound_and_falls_back_on_an_unreported_hit() -> void:
	MachineJolt.forced = 1
	var host: ArenaRobotRigs = add_child_autofree(ArenaRobotRigs.new())
	host.arena = CombatArena.new(
		CombatTuning.shipped(), Events, RngRegistry.new(5).stream(&"combat")
	)
	var card: CastFarCard = CastFarCard.new()
	host.add_child(card)
	var h: Fighter = _machine()
	var pose: CastCardPose = _pose()
	card.draw_pose(pose, h, false, 9)
	host.arena.tick = 10
	host.arena.hit_dir = Vector2.RIGHT
	host.arena.damage(h, 0.34, host.arena.rivet.id, &"chainsaw")
	host.arena.damage(_machine(), 3.0, host.arena.rivet.id, &"rocket_launcher")
	card.draw_pose(pose, h, false, 11)
	card.settle_jolt()
	assert_almost_eq(card.rotation, deg_to_rad(14.0), 0.0001)
	h.take(0.34, 12, Vector2.RIGHT)
	card.draw_pose(pose, h, false, 13)
	card.settle_jolt()
	assert_almost_eq(card.rotation, deg_to_rad(9.0), 0.0001)


func test_class_boundaries_are_inclusive() -> void:
	assert_eq(MachineJolt.class_of(MachineJolt.HEAVY_FROM_HP), MachineJolt.HEAVY)
	assert_eq(MachineJolt.class_of(MachineJolt.HEAVY_FROM_HP - 0.01), MachineJolt.LIGHT)
	assert_eq(MachineJolt.class_of(MachineJolt.BLAST_FROM_HP), MachineJolt.BLAST)
	assert_eq(MachineJolt.class_of(MachineJolt.BLAST_FROM_HP - 0.01), MachineJolt.HEAVY)


func test_ease_is_between_zero_and_peak_and_falls_each_tick() -> void:
	var mid: float = MachineJolt.envelope(7)
	assert_gt(mid, 0.0)
	assert_lt(mid, 1.0)
	for age: int in range(MachineJolt.RISE_TICKS, MachineJolt.TICKS - 1):
		assert_gt(MachineJolt.envelope(age), MachineJolt.envelope(age + 1))


func test_jolted_is_identity_outside_the_window() -> void:
	var t: Transform2D = Transform2D(0.0, Vector2(2, 2), 0.0, Vector2(5, 6))
	var j: Transform2D = MachineJolt.jolted(
		t, Vector2(5, 6), MachineJolt.LIGHT, Vector2.RIGHT, MachineJolt.TICKS, PPM
	)
	assert_true(j.is_equal_approx(t))


func _hit_card(on: bool) -> CastFarCard:
	MachineJolt.forced = 1 if on else 0
	var card: CastFarCard = autofree(CastFarCard.new())
	var h: Fighter = _machine()
	h.take(1.0, 10, Vector2.RIGHT)
	card.draw_pose(_pose(), h, false, 11)
	return card


func test_flag_off_draws_the_hit_sheet() -> void:
	var card: CastFarCard = _hit_card(false)
	assert_eq(card.texture.resource_path, CastCards.current(&"robot_thug").hit)


func test_flag_on_keeps_the_walk_sheet_and_jolts() -> void:
	var card: CastFarCard = _hit_card(true)
	assert_ne(card.texture.resource_path, CastCards.current(&"robot_thug").hit)
	var before: Transform2D = card.transform
	card.settle_jolt()
	assert_false(card.transform.is_equal_approx(before))


func test_humans_are_untouched() -> void:
	MachineJolt.forced = 1
	var card: CastFarCard = autofree(CastFarCard.new())
	var h: Fighter = _machine()
	h.machine = false
	h.take(1.0, 10, Vector2.RIGHT)
	card.draw_pose(_pose(), h, false, 11)
	assert_eq(card.texture.resource_path, CastCards.current(&"robot_thug").hit)
