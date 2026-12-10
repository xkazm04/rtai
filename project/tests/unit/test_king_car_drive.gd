extends GutTest
## n37: the throne-car drives like a car (KingCarDrive, king.json `car`), and its body and tyres
## show it (KingCarSway).

const CFG: Dictionary = {
	"accel_mps2": 12.0, "brake_mps2": 24.0, "grip_mps2": 30.0, "pivot_k": 0.5, "reverse_mps": 4.0
}
const DT: float = SimClock.TICK_DT
const TURN: float = 0.05


func _car() -> KingCarDrive:
	return KingCarDrive.new(CFG, TURN)


func test_without_numbers_it_is_off() -> void:
	assert_false(KingCarDrive.new().on())
	assert_true(_car().on())


func test_it_goes_where_its_nose_points() -> void:
	var d: KingCarDrive = _car()
	var at: Vector2 = d.drive(Vector2.ZERO, Vector2.RIGHT, 7.5, 10.0)
	assert_almost_eq(d.speed, 12.0 * DT, 0.0001, "one tick of push")
	assert_almost_eq(at.x, 12.0 * DT * DT, 0.0001)
	assert_eq(at.y, 0.0)
	for i: int in 60:
		at = d.drive(at, Vector2.RIGHT, 7.5, 10.0)
	assert_almost_eq(d.speed, 7.5, 0.0001, "and no faster than asked")
	assert_almost_eq(d.gain, 0.0, 0.0001)


func test_a_rivet_at_its_side_is_steered_to_not_slid_to() -> void:
	var d: KingCarDrive = _car()
	var at: Vector2 = d.drive(Vector2.ZERO, Vector2.DOWN, 7.5, 10.0)
	assert_almost_eq(d.heading.angle(), TURN * 0.5, 0.0001, "standing: half its turn rate")
	assert_almost_eq(at.length(), 0.0, 0.0001, "side-on to him it does not go at all")
	for i: int in 200:
		at = d.drive(at, Vector2.DOWN, 7.5, 10.0)
	assert_gt(d.heading.dot(Vector2.DOWN), 0.999, "it has come round")
	assert_gt(at.y, 5.0, "and drives at him")


func test_it_backs_off_from_a_rivet_under_its_bumper() -> void:
	var d: KingCarDrive = _car()
	var at: Vector2 = Vector2.ZERO
	for i: int in 30:
		at = d.drive(at, Vector2.RIGHT, 0.0, -2.0)
	assert_almost_eq(d.speed, -4.0, 0.0001, "reverse")
	assert_lt(at.x, 0.0)
	assert_eq(d.heading, Vector2.RIGHT, "nose still on him")
	d = _car()
	at = d.drive(Vector2.ZERO, Vector2.RIGHT, 0.0, -1.0)
	assert_eq(d.speed, 0.0, "just inside its keep distance it stands")


func test_a_hard_turn_at_speed_slides() -> void:
	var d: KingCarDrive = _car()
	d.rammed(Vector2.RIGHT, 18.0)
	d.steer(Vector2.DOWN, 6.0)  # 0.3 rad in one tick
	var at: Vector2 = d.roll(Vector2.ZERO, 18.0, 1.0)
	assert_gt(absf(d.slide()), 3.0, "the tyres hold 0.5 m/s a tick, the turn asks 5")
	assert_gt(at.x, 0.25, "it still goes mostly the old way this tick")
	for i: int in 60:
		at = d.roll(at, 18.0, 1.0)
	assert_almost_eq(d.slide(), 0.0, 0.001, "then they bite")


func test_a_ram_carries_it_and_ends_in_a_skid() -> void:
	var d: KingCarDrive = _car()
	d.rammed(Vector2.UP, 18.0)
	assert_eq(d.heading, Vector2.UP)
	var at: Vector2 = Vector2.ZERO
	var ticks: int = 0
	while absf(d.speed) > 0.0 and ticks < 200:
		at = d.roll(at, 0.0, KingCarDrive.SKID_K)
		ticks += 1
	var want: float = 18.0 * 18.0 / (2.0 * 30.0)  # the tyres' grip (30) is under the brakes' 38
	assert_almost_eq(-at.y, want, 0.4, "v^2 / 2a: 5.4 m of skid")
	d.rammed(Vector2.UP, 18.0)
	d.halt()
	assert_eq(d.vel, Vector2.ZERO, "the boulevard's edge stops it dead")


func test_the_armed_car_hunts_on_its_wheels() -> void:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2(10, 4))
	var km: KingMoves = f.moves as KingMoves
	assert_false(km.drive.on(), "bosses.json's car is the old car")
	km.arm(f, KingDuel.shipped())
	f.start(0)
	f.brain = BossBrain.new(f, RngRegistry.new(5).stream(&"king_car_test"))
	f.body.facing = Vector2.RIGHT
	km.drive.heading = Vector2.RIGHT
	var rivet: Vector2 = f.body.pos + Vector2(0.0, 12.0)  # off its side
	var from: Vector2 = f.body.pos
	for i: int in 12:
		f.state = BossFight.State.IDLE
		f.brain.idle(f, rivet)
		assert_eq(f.body.facing, km.drive.heading, "the body faces where the car points")
	var went: Vector2 = f.body.pos - from
	assert_lt(went.length(), 0.3, "it does not slide sideways at him")
	assert_eq(KingBeats.car_dir(f), km.drive.heading, "and is drawn on its own heading")
	var armed: StreamPeerBuffer = StreamPeerBuffer.new()
	km.write_state(armed)
	assert_gt(armed.get_size(), 8 + 20, "heading, speed and velocity are sim state")


func test_a_rams_tell_turns_the_nose_onto_the_lane() -> void:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2(10, 4))
	var km: KingMoves = f.moves as KingMoves
	km.arm(f, KingDuel.shipped())
	f.start(0)
	km.drive.heading = Vector2.RIGHT
	var a: BossAttack = f.spec.attacks[&"hunt_ram"]
	var rivet: Vector2 = f.body.pos + Vector2(0.0, 14.0)
	f.begin(a, rivet)
	f.locked = true
	assert_eq(KingBeats.car_dir(f), Vector2.RIGHT, "no snap when the tell starts")
	for i: int in a.windup:
		@warning_ignore("return_value_discarded")
		f.step(i + 1, rivet, 0.6)
	assert_gt(km.drive.heading.dot(f.aim), 0.999, "by the lock the nose is on the lane")


func test_the_body_squats_dives_and_rolls() -> void:
	var d: KingCarDrive = _car()
	d.gain = 12.0
	assert_almost_eq(KingCarSway.want_px(d, 0.0).x, -12.0 * KingCarSway.PITCH_PX, 0.0001, "squat")
	d.gain = -24.0
	assert_almost_eq(KingCarSway.want_px(d, 0.0).x, 24.0 * KingCarSway.PITCH_PX, 0.0001, "dive")
	d.gain = 0.0
	d.speed = 7.5
	var roll: Vector2 = KingCarSway.want_px(d, 2.0)  # turning right (clockwise on screen)
	assert_almost_eq(roll.y, -7.5 * 2.0 * KingCarSway.ROLL_PX, 0.0001, "it rolls out of the turn")
	d.speed = 18.0
	assert_almost_eq(KingCarSway.want_px(d, 3.5).length(), KingCarSway.MAX_PX, 0.0001, "capped")


func test_the_tyres_mark_a_slide_and_dust_a_launch() -> void:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2(10, 4))
	var d: KingCarDrive = _car()
	var sway: KingCarSway = KingCarSway.new()
	d.speed = 3.0
	d.vel = Vector2(3.0, 0.0)
	d.gain = 12.0
	sway.step(f, d, 2, false)
	assert_eq(sway.marks.size(), 2, "a launch: dust off both back wheels")
	var first: StringName = sway.marks[0][0]
	assert_eq(first, &"tyre_dust")
	sway.marks.clear()
	d.gain = 0.0
	d.vel = Vector2(3.0, 4.0)  # sliding 4 m/s to its right
	sway.step(f, d, 2, false)
	var tyres: int = 0
	for m: Array in sway.marks:
		var kind: StringName = m[0]
		tyres += 1 if kind == KingGroundFx.TYRE else 0
	assert_eq(tyres, 4, "a slide: all four tyres mark")
	sway.marks.clear()
	d.vel = Vector2(300.0, 400.0)  # a snap of the numbers must not draw a line across the street
	sway.step(f, d, 2, false)
	for m: Array in sway.marks:
		var reach: Vector2 = m[2]
		assert_lte(reach.length(), KingCarSway.MARK_MAX_M + 0.001)
	assert_eq(KingCarSway.wheel(Vector2.ZERO, Vector2.RIGHT, 3), Vector2(0.3 * 6.6, -1.25))
