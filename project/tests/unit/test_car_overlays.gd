extends GutTest
## 07 x 06: car hits as damage numbers (DamageNumbers.add_at merges per car key, anchored at the
## hull's world px) and the range's parked-car kinds from vehicle_combat.json street_cars.


func test_car_numbers_merge_per_car() -> void:
	var numbers: DamageNumbers = autofree(DamageNumbers.new())
	numbers.tick_of = func() -> int: return 100
	numbers.add_at(CombatOverlays.CAR_ID_BASE - 3, 2.0, Vector2(320, 64))
	numbers.add_at(CombatOverlays.CAR_ID_BASE - 3, 1.5, Vector2(999, 999))
	assert_eq(numbers.feed.live.size(), 1, "one number per car")
	assert_almost_eq(numbers.feed.live[0].total, 3.5, 0.001)
	assert_eq(numbers.feed.live[0].anchor, Vector2(320, 64), "anchored at the first hit")


func test_range_car_kinds() -> void:
	var rows: Dictionary = {"b": [{"kind": "van"}], "a": [{"kind": "sedan"}, {"kind": "van"}]}
	assert_eq(RangeCars.kinds_of(rows), [&"sedan", &"van"] as Array[StringName])
	assert_eq(RangeCars.kinds_of({}), [&"sedan"] as Array[StringName])
