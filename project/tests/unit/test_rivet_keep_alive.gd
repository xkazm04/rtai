extends GutTest
## wk03 CB-09: --rivet-floor keeps Rivet's hp at the floor in the dev entries, and the result
## names it; without the flag nothing changes (hp_floor 0: take() clamps at 0 as before).


func after_each() -> void:
	LaunchArgs.parse()


func _rivet() -> Fighter:
	return Fighter.make(Fighter.Kind.RIVET, 1, Vector2.ZERO, 100.0)


func test_no_flag_is_the_before() -> void:
	LaunchArgs.parse([])
	var r: Fighter = _rivet()
	RivetKeepAlive.attach(r)
	r.take(250.0, 1, Vector2.RIGHT)
	assert_eq(r.hp, 0.0)
	assert_false(r.alive())
	assert_false(RivetKeepAlive.mark({}, r).has("rivet_floor_hp"))


func test_the_floor_holds_and_the_result_says_so() -> void:
	LaunchArgs.parse(["--rivet-floor=1"])
	var r: Fighter = _rivet()
	RivetKeepAlive.attach(r)
	r.take(250.0, 1, Vector2.RIGHT)
	assert_eq(r.hp, 1.0)
	assert_true(r.alive())
	assert_eq(float(str(RivetKeepAlive.mark({}, r).get("rivet_floor_hp"))), 1.0)


func test_a_floor_above_max_hp_is_clamped() -> void:
	LaunchArgs.parse(["--rivet-floor=500"])
	var r: Fighter = _rivet()
	RivetKeepAlive.attach(r)
	assert_eq(r.hp_floor, r.max_hp)
