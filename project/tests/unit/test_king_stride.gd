extends GutTest
## n37: the King on foot has mass (KingStride, king.json `stride`).

const CFG: Dictionary = {"accel_mps2": 60.0, "brake_mps2": 30.0, "arrive_floor_mps": 4.0}
const DT: float = SimClock.TICK_DT


func test_without_numbers_it_changes_nothing() -> void:
	var s: KingStride = KingStride.new()
	assert_false(s.on())
	assert_eq(s.carry(Vector2.ZERO, Vector2(1.0, 0.0), 0.0), Vector2(1.0, 0.0))
	assert_eq(s.coast(true), Vector2.ZERO)


func test_he_gets_up_to_speed_at_his_rate() -> void:
	var s: KingStride = KingStride.new(CFG)
	var at: Vector2 = s.carry(Vector2.ZERO, Vector2(16.0 * DT, 0.0), 100.0)
	assert_almost_eq(s.vel.x, 60.0 * DT, 0.0001, "one tick of acceleration: 1 m/s")
	assert_almost_eq(at.x, 60.0 * DT * DT, 0.0001)
	for i: int in 20:
		at = s.carry(at, at + Vector2(16.0 * DT, 0.0), 100.0)
	assert_almost_eq(s.vel.x, 16.0, 0.0001, "16 m/s after 16 ticks, and no faster than asked")


func test_he_brakes_at_his_rate_and_not_at_once() -> void:
	var s: KingStride = KingStride.new(CFG)
	s.vel = Vector2(16.0, 0.0)
	var at: Vector2 = s.carry(Vector2.ZERO, Vector2.ZERO, 100.0)
	assert_almost_eq(s.vel.x, 16.0 - 30.0 * DT, 0.0001)
	assert_almost_eq(at.x, (16.0 - 30.0 * DT) * DT, 0.0001, "he is carried on")


func test_he_slows_as_he_arrives() -> void:
	var s: KingStride = KingStride.new(CFG)
	assert_almost_eq(s.arrive_mps(2.4), 12.0, 0.0001, "v^2 = 2 x 30 x 2.4")
	s.vel = Vector2(12.0, 0.0)
	var at: Vector2 = s.carry(Vector2.ZERO, Vector2(16.0 * DT, 0.0), 0.6)  # he may do 6 m/s here
	assert_almost_eq(s.vel.x, 12.0 - 30.0 * DT, 0.0001, "he brakes toward 6 m/s")
	assert_gt(at.x, 0.0)
	s.vel = Vector2.ZERO
	at = s.carry(Vector2.ZERO, Vector2(0.0, 3.0 * DT), 0.0)
	assert_almost_eq(s.vel.y, 60.0 * DT, 0.0001, "at his keep distance he may still strafe")


func test_a_tell_plants_him_only_while_it_tracks() -> void:
	var s: KingStride = KingStride.new(CFG)
	s.vel = Vector2(10.0, 0.0)
	var step: Vector2 = s.coast(true)
	assert_almost_eq(
		s.vel.x, KingStride.PLANT_MPS - 30.0 * DT, 0.0001, "a planting step, from 4 m/s"
	)
	assert_almost_eq(step.x, s.vel.x * DT, 0.0001)
	assert_eq(s.coast(false), Vector2.ZERO, "a locked tell is not carried along")
	assert_eq(s.vel, Vector2.ZERO)


func test_the_armed_king_carries_speed_and_the_flag_off_king_does_not() -> void:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2(10, 4))
	var km: KingMoves = f.moves as KingMoves
	assert_false(km.stride.on(), "bosses.json's King has no mass block")
	var plain: StreamPeerBuffer = StreamPeerBuffer.new()
	km.write_state(plain)
	assert_eq(plain.get_size(), 8, "the flag-off fight hashes the bytes it always did")
	km.arm(f, KingDuel.shipped())
	assert_true(km.stride.on(), "king.json stride")
	var armed: StreamPeerBuffer = StreamPeerBuffer.new()
	km.write_state(armed)
	assert_gt(armed.get_size(), 8, "his velocity (and the rest of the duel) is sim state")


func test_his_dash_no_longer_starts_at_full_speed() -> void:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2(10, 4))
	(f.moves as KingMoves).arm(f, KingDuel.shipped())
	f.start(1)
	f.brain = BossBrain.new(f, RngRegistry.new(5).stream(&"king_stride_test"))
	f.body.facing = Vector2.RIGHT
	var rivet: Vector2 = f.body.pos + Vector2(30.0, 0.0)
	f.brain.idle(f, rivet)  # the dash is called: he gathers, no step yet
	var from: Vector2 = f.body.pos
	f.state = BossFight.State.IDLE
	f.brain.idle(f, rivet)
	var first: float = f.body.pos.distance_to(from)
	var accel: float = BossAttack.opt(KingDuel.shipped().stride, "accel_mps2", 0.0)
	assert_almost_eq(first, accel * DT * DT, 0.0001, "its first tick is one tick of push-off")
	var last: Vector2 = f.body.pos
	var top: float = 0.0
	for i: int in 40:
		f.state = BossFight.State.IDLE
		f.brain.idle(f, rivet)
		top = maxf(top, f.body.pos.distance_to(last) / DT)
		last = f.body.pos
	assert_almost_eq(top, 16.0, 0.01, "he still reaches the dash's 16 m/s")


func test_a_heavy_body_takes_a_share_of_a_blades_shove() -> void:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2(10, 4))
	assert_eq(f.body.shove_k, 1.0, "every body takes the whole shove unless it says otherwise")
	var d: KingDuel = KingDuel.shipped()
	(f.moves as KingMoves).arm(f, d)
	f.start(0)
	assert_eq(f.body.shove_k, 0.0, "a blade does not move the throne-car")
	f.moves.phase_entered(f, 1)
	assert_eq(f.body.shove_k, d.shove_foot, "on foot he gives a third of a step")
	assert_almost_eq(d.shove_foot, 0.35, 0.0001)
	var plain: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2(10, 4))
	plain.start(2)
	assert_eq(plain.body.shove_k, 1.0, "the flag-off King is shoved as he always was")
