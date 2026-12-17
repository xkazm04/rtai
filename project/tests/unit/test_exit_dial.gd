extends GutTest

const Dial = preload("res://dev/field/exit/dash.gd")


func test_needle_keeps_sub_integer_motion_and_clock_rounds_up() -> void:
	var race := ExitChase04.new()
	var dial := Dial.new()
	add_child(dial)
	race.grip.speed = 20.
	race.tick = ExitChase04.TIME - 601
	dial.sync(race)
	assert_eq(dial._kmh, 72)
	assert_eq(dial._seconds, 11)
	race.grip.speed = 20.05
	race.tick += 1
	dial.sync(race)
	assert_eq(dial._kmh, 72)
	assert_eq(dial._speed, race.speed)
	assert_eq(dial._seconds, 10)
	race.tick = ExitChase04.TIME + 5
	dial.sync(race)
	assert_eq(dial._seconds, 0)
	dial.free()


func test_charge_can_change_colour_without_changing_lit_segment_count() -> void:
	var race := ExitChase04.new()
	var dial := Dial.new()
	add_child(dial)
	race.drifting = true
	race.charge = .27
	dial.sync(race)
	assert_eq(dial._lit, 4)
	assert_eq(dial._accent, Dial.PINK)
	race.charge = ExitChase04.CHARGE_FLOOR
	dial.sync(race)
	assert_eq(dial._lit, 4)
	assert_eq(dial._accent, Dial.LIME)
	race.charge = 0.
	race.drifting = false
	race.dash = 28
	dial.sync(race)
	assert_eq(dial._lit, 4)
	assert_eq(dial._accent, Dial.GOLD)
	dial.free()
