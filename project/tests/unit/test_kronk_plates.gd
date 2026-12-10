extends GutTest
## Rivet's hits show on the giant (KronkPlates): a plate comes off for every twelfth of his
## health, flies away from Rivet in an arc and lies on the yard.


func test_a_plate_comes_off_for_every_twelfth_of_his_health() -> void:
	var p: KronkPlates = KronkPlates.new()
	assert_eq(p.watch(1.0, Vector2.ZERO, Vector2.RIGHT, 0), 0)
	assert_eq(p.watch(0.93, Vector2.ZERO, Vector2.RIGHT, 5), 0, "7 % is under a twelfth")
	assert_eq(p.watch(0.91, Vector2.ZERO, Vector2.RIGHT, 9), 1)
	assert_eq(p.watch(0.91, Vector2.ZERO, Vector2.RIGHT, 10), 0, "once per line")
	assert_eq(
		p.watch(0.5, Vector2.ZERO, Vector2.RIGHT, 20), 5, "a big hit sheds every line it crossed"
	)
	assert_eq(p.shed, 6)
	assert_eq(p.watch(0.0, Vector2.ZERO, Vector2.RIGHT, 30), 6)
	assert_eq(p.shed, KronkPlates.LINES)
	assert_eq(p.count(), KronkPlates.LINES)


func test_it_flies_away_from_rivet_in_an_arc_and_lands() -> void:
	var p: KronkPlates = KronkPlates.new()
	@warning_ignore("return_value_discarded")
	p.watch(0.9, Vector2(3.0, 0.0), Vector2.RIGHT, 100)
	var start: Vector3 = p.where(0, 100)
	assert_almost_eq(start, Vector3(3.0, 0.0, KronkPlates.FROM_H_M), Vector3(0.001, 0.001, 0.001))
	var mid: Vector3 = p.where(0, 100 + KronkPlates.FLIGHT_TICKS / 2)
	assert_gt(mid.z, KronkPlates.FROM_H_M * 0.5, "it rises over a straight fall")
	assert_gt(mid.x, 3.0, "away from Rivet")
	var down: Vector3 = p.where(0, 100 + KronkPlates.FLIGHT_TICKS)
	assert_almost_eq(down.z, 0.0, 0.001)
	assert_gt(Vector2(down.x, down.y).distance_to(Vector2(3.0, 0.0)), KronkPlates.FAR_M * 0.69)
	assert_eq(p.where(0, 5000), down, "and it lies where it fell")


func test_only_the_latest_plates_are_kept() -> void:
	var p: KronkPlates = KronkPlates.new()
	p.shed = 0
	for i: int in 3:
		p.shed = 0
		@warning_ignore("return_value_discarded")
		p.watch(0.0, Vector2.ZERO, Vector2.RIGHT, i)
	assert_eq(p.count(), KronkPlates.KEEP)
