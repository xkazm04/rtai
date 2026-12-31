extends GutTest
## n45 rounds-seen: a foe's round has an ink edge, Rivet's own are long and pale, and with the
## switch off nothing of it is drawn.


func after_each() -> void:
	LaunchArgs.parse()


func _turn(on: bool) -> void:
	LaunchArgs.parse(PackedStringArray(["--rounds-seen-n45=" + ("on" if on else "off")]))


func _shot(weapon: StringName) -> Shot:
	var s: Shot = Shot.new()
	s.spec = WeaponSpec.new()
	s.spec.id = weapon
	s.vel = Vector2.RIGHT * 30.0
	s.pos = Vector2(4.0, 0.0)
	return s


func test_off_unless_asked_for() -> void:
	LaunchArgs.parse(PackedStringArray())
	assert_false(RoundsSeen.on())
	_turn(true)
	assert_true(RoundsSeen.on())
	LaunchArgs.parse(PackedStringArray(["--n45=on"]))
	assert_true(RoundsSeen.on(), "the umbrella turns it on")


func test_the_inks_and_the_measure_are_the_page_s() -> void:
	assert_eq(RoundsSeen.INK, Ink.INK)
	assert_eq(RoundsSeen.CREAM, Ink.CREAM)
	assert_eq(RoundsSeen.AMBER, Ink.AMBER)
	assert_eq(RoundsSeen.PX, Ink.PX_PER_M)


func test_only_the_plasma_bolt_takes_the_place_of_its_cell() -> void:
	var host: Node2D = autofree(Node2D.new())
	add_child(host)
	var took: Dictionary[StringName, bool] = {}
	@warning_ignore("return_value_discarded")
	host.draw.connect(
		func() -> void:
			for id: StringName in [&"plasma_rifle", &"gloria", &"pistol"]:
				var s: Shot = _shot(id)
				took[id] = RoundsSeen.bullet(host, s, s.pos, Vector2.RIGHT, 0.0)
				took[id] = RoundsSeen.bullet(host, s, s.pos, Vector2.RIGHT, 3.0)
	)
	_turn(true)
	host.queue_redraw()
	await wait_process_frames(2)
	assert_eq(took, {&"plasma_rifle": true, &"gloria": false, &"pistol": false})
	_turn(false)
	var plain: Shot = _shot(&"plasma_rifle")
	assert_false(RoundsSeen.bullet(host, plain, plain.pos, Vector2.RIGHT, 3.0), "off: the cell")


func test_the_plasma_wake_is_longer_than_any_foe_s_round() -> void:
	for id: StringName in [&"pistol", &"rifle", &"cannon"]:
		assert_gt(RoundsSeen.WAKE_M, EnemyRoundLook.for_weapon(id).length_m * 1.5, String(id))


func test_a_drop_is_a_shape_that_can_be_filled() -> void:
	for tip: Vector2 in [Vector2(-90.0, 0.0), Vector2(-14.0, 5.0), Vector2(-3.0, 9.0)]:
		var pts: PackedVector2Array = RoundsSeen.drop(Vector2.ZERO, tip, 11.0)
		assert_false(Geometry2D.triangulate_polygon(pts).is_empty(), str(tip))
		assert_eq(pts[-1], tip)
