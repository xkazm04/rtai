extends GutTest
## n39 bossart round 4 (--boss-poses): the throne's swat slews the car broadside on Rivet and
## the gang's leap sinks it on its springs (KingCarLean), so neither shares its outline with the
## idle car or a single shot.


func after_each() -> void:
	BossPoseFlag.forced = -1


func _fight() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(9).stream(spec.rng), Vector2(10, 4))
	(f.moves as KingMoves).arm(f, KingDuel.shipped())
	f.start(1)
	f.phase = 0  # the procession: he rides the car
	f.aim = Vector2.DOWN
	return f


func _lean(f: BossFight, id: StringName, state: BossFight.State, t: int) -> Vector2:
	f.attack = f.spec.attacks[id]
	f.state = state
	f.t = t
	return KingCarLean.of(f)


## Round 4: through the swat the car slews toward broadside on Rivet (the boards' side faces
## him), never past it, and comes home square; no other blow turns it.
func test_the_swat_slews_the_car_broadside_and_only_the_swat() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight()
	f.state = BossFight.State.IDLE
	var square: Vector2 = KingBeats.car_dir(f)
	@warning_ignore("return_value_discarded")
	_lean(f, &"board_swat", BossFight.State.WINDUP, 12)
	var slewed: Vector2 = KingBeats.car_dir(f)
	var before: float = absf(square.dot(f.aim))
	assert_lt(absf(slewed.dot(f.aim)), before + 0.001, "turned toward broadside, never past")
	assert_almost_eq(
		absf(square.angle_to(slewed)),
		minf(KingCarLean.SWAT_YAW, absf(PI * 0.5 - absf(square.angle_to(f.aim)))),
		0.01,
		"by SWAT_YAW or what is left to broadside"
	)
	@warning_ignore("return_value_discarded")
	_lean(f, &"car_spin", BossFight.State.WINDUP, 12)
	assert_almost_eq(KingBeats.car_dir(f).angle_to(square), 0.0, 0.001, "the spin's own lean")
	var sink: float = _lean(f, KingCarLean.LEAP, BossFight.State.WINDUP, 12).y  # aim is DOWN
	var heel: float = KingCarLean.GANG_PX
	assert_gt(sink, heel + KingCarLean.LEAP_SINK_PX * 0.9, "the leap sinks under the gang")
	assert_lt(_lean(f, KingCarLean.LEAP, BossFight.State.ACTIVE, 1).y, heel, "and springs up")
	BossPoseFlag.forced = 0
	@warning_ignore("return_value_discarded")
	_lean(f, &"board_swat", BossFight.State.WINDUP, 12)
	assert_eq(KingBeats.car_dir(f), square, "off: square as before")
