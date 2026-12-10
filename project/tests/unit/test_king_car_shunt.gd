extends GutTest
## n37: the throne-car answers somebody standing by it (the shunt), stalls when its stance breaks
## and smokes as it is worn down (KingCarDrive, KingBeats).

const CFG: Dictionary = {
	"accel_mps2": 12.0, "brake_mps2": 24.0, "grip_mps2": 30.0, "pivot_k": 0.5, "reverse_mps": 4.0
}


func _car() -> KingCarDrive:
	return KingCarDrive.new(CFG, 0.05)


func test_a_shunt_goes_tail_first_when_the_lane_is_behind_it() -> void:
	var d: KingCarDrive = _car()
	d.heading = Vector2.RIGHT
	d.steer_axis(Vector2(-1.0, 0.2).normalized())
	assert_gt(d.heading.x, 0.9, "it lines its tail up; it does not swap ends")
	d.rammed(Vector2.LEFT, 14.0, true)
	assert_eq(d.heading, Vector2.RIGHT, "nose still forward")
	assert_eq(d.speed, -14.0, "in reverse")
	assert_eq(d.vel, Vector2.LEFT * 14.0)
	d.rammed(Vector2.LEFT, 18.0)
	assert_eq(d.heading, Vector2.LEFT, "a ram always goes nose first")


func test_the_car_shunts_whoever_stands_by_it() -> void:
	var duel: KingDuel = KingDuel.shipped()
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2(10, 4))
	var km: KingMoves = f.moves as KingMoves
	km.arm(f, duel)
	f.start(0)
	assert_eq(duel.shunt, &"bumper_shunt")
	assert_true(f.spec.phases[0].attacks.has(duel.shunt), "a row of the procession")
	var a: BossAttack = f.spec.attacks[duel.shunt]
	assert_eq(a.tier, &"quick")
	assert_true(a.blockable, "a quick blow: the guard takes it")
	km.drive.heading = Vector2.RIGHT
	var rivet: Vector2 = f.body.pos + Vector2(-3.0, 0.0)  # at its tail
	var from: Vector2 = f.body.pos
	f.begin(a, rivet)
	f.locked = true
	var struck: float = 0.0
	for i: int in a.windup + a.active:
		struck += f.step(i + 1, rivet, 0.6)
	assert_eq(struck, a.damage, "the tail reaches him")
	assert_lt(f.body.pos.x, from.x - 1.0, "the car went backwards at him")
	assert_gt(km.drive.heading.x, 0.99, "without turning round")


func test_a_broken_stance_stalls_the_car_and_wear_shows_as_smoke() -> void:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2(10, 4))
	(f.moves as KingMoves).arm(f, KingDuel.shipped())
	f.start(0)
	assert_eq(KingBeats.smoke_amount(f), 0.0, "a whole car does not smoke")
	f.body.hp = f.spec.hp * (f.spec.phases[1].hp_below + 0.01)
	assert_almost_eq(
		KingBeats.smoke_amount(f), KingBeats.WORN_SMOKE, 0.05, "at the end of its health"
	)
	f.body.hp = f.spec.hp
	f.state = BossFight.State.DOWN
	assert_eq(KingBeats.smoke_amount(f), KingBeats.STALL_SMOKE, "the stance broke: it stalls")
	var plain: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2(10, 4))
	plain.start(0)
	plain.body.hp = plain.spec.hp * 0.7
	assert_eq(KingBeats.smoke_amount(plain), 0.0, "the flag-off car is the old car")


func test_the_worn_car_sheds_its_running_board_riders() -> void:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2(10, 4))
	(f.moves as KingMoves).arm(f, KingDuel.shipped())
	f.start(0)
	assert_eq(KingBeats.riders(f), 4, "a whole car carries all four")
	var span: float = 1.0 - f.spec.phases[1].hp_below
	f.body.hp = f.spec.hp * (1.0 - span * 0.5)
	assert_almost_eq(KingBeats.worn(f), 0.5, 0.001)
	assert_eq(KingBeats.riders(f), 3, "half worn: one is shaken off the running board")
	assert_true(KingBeats.rider_on(f, 0) and KingBeats.rider_on(f, 1), "the pushers stay")
	f.body.hp = f.spec.hp * (1.0 - span * 0.8)
	assert_eq(KingBeats.riders(f), 2)
	var plain: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2(10, 4))
	plain.start(0)
	plain.body.hp = plain.spec.hp * 0.7
	assert_eq(KingBeats.riders(plain), 4, "the flag-off car keeps its four")
	plain.phase = 1
	assert_eq(KingBeats.riders(plain), 0, "nobody rides a stalled car")
