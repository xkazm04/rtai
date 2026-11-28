extends GutTest

const PPM: float = 32.0


func before_each() -> void:
	ViewMode.select("combo")


func after_each() -> void:
	MachineJolt.forced = -1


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


## Per-hit hp lost on a robot (table damage / 100; melee rows as listed) and the class it lands in.
func test_each_weapon_lands_in_its_class() -> void:
	var rows: Dictionary[String, Array] = {
		"pistol": [1.0, &"light"],
		"machine_pistol": [0.5, &"light"],
		"gatling": [0.5, &"light"],
		"claw_jab": [1.0, &"light"],
		"claw_finisher": [2.0, &"heavy"],
		"chainsaw_tick": [0.34, &"light"],
		"chainsaw_rip": [2.0, &"heavy"],
		"katana_cut": [1.5, &"heavy"],
		"katana_finisher": [3.0, &"blast"],
		"plasma_rifle": [1.5, &"heavy"],
		"shotgun_group": [2.4, &"heavy"],
		"hand_cannon": [4.0, &"blast"],
		"plasma_sword": [3.0, &"blast"],
		"rocket": [3.0, &"blast"],
		"mini_nuke": [20.0, &"blast"],
	}
	for id: String in rows:
		var row: Array = rows[id]
		var hp: float = row[0]
		var want: StringName = row[1]
		assert_eq(MachineJolt.class_of(hp), want, id)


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
