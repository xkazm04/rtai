extends GutTest

const FLOOR: Rect2 = Rect2(-20, -20, 40, 40)

var f: BossFight


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var rng: RandomNumberGenerator = RngRegistry.new(11).stream(spec.rng)
	f = BossFight.new(spec, rng, Vector2.ZERO)
	f.moves = BossMoves.new()
	f.brain = BossBrain.new(f, rng)
	f.track = BossTrack.new(BossTrackRow.shipped(spec.id))
	f.track.target_r = 0.4
	f.start()


func test_reacquires_a_stationary_rivet_behind_a_wreck() -> void:
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes.append(Rect2(3, -2, 3, 4))
	var at: Vector2 = Vector2(8.0, 0.0)
	var lost: int = 0
	for tick: int in 220:
		if not walls.blocks(f.body.pos, at):
			break
		_stand(walls, at)
		f.body.pos = walls.push_out(f.body.pos, f.body.radius_m)
		lost += 1
		if lost < BossTrackRoute.ROUTE_AFTER:
			assert_eq(f.body.pos, Vector2.ZERO)
	assert_false(walls.blocks(f.body.pos, at))
	assert_lt(lost, 220)


func test_does_not_detour_after_a_respawn_off_the_floor() -> void:
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes.append(Rect2(3, -2, 3, 4))
	for tick: int in 90:
		_stand(walls, Vector2(45.0, 0.0))
	assert_eq(f.body.pos, Vector2.ZERO)


func _stand(walls: ArenaWalls, at: Vector2) -> void:
	f.brain.feed(f, at)
	f.brain.seen.los_blocked = true
	f.track.walk.observe(f, walls, FLOOR)
	f.track.walk.idle(f, f.body.pos, at)


func test_blind_recovery_heads_round_cover_at_recovery_speed() -> void:
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes.append(Rect2(3, -2, 3, 4))
	f.state = BossFight.State.RECOVER
	var target: Vector2 = Vector2.RIGHT * 8.0
	_blind_step(walls, target)
	assert_gt(f.body.pos.x, 0.0)
	assert_gt(absf(f.body.pos.y), 0.0)
	assert_almost_eq(f.body.pos.length(), 2.8 / 60.0, 0.0001)
	for i: int in 200:
		if not walls.blocks(f.body.pos, target):
			break
		_blind_step(walls, target)
		assert_true(walls.push_out(f.body.pos, f.body.radius_m).is_equal_approx(f.body.pos))
	assert_false(walls.blocks(f.body.pos, target))


func test_blind_recovery_gives_a_respawning_rivet_the_entrance() -> void:
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes.append(Rect2(12, -2, 3, 4))
	f.state = BossFight.State.RECOVER
	f.body.pos = Vector2(8.0, 0.0)
	_blind_step(walls, Vector2.RIGHT * 25.0)
	assert_almost_eq(f.body.pos.x, 8.0 - 2.8 / 60.0, 0.0001)
	assert_eq(f.body.pos.y, 0.0)


func test_landing_in_a_box_never_ejects_the_body_more_than_a_step() -> void:
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes.append(Rect2(-1, -2, 3, 4))
	f.state = BossFight.State.RECOVER
	_blind_step(walls, Vector2.RIGHT * 9.0)
	assert_almost_eq(f.body.pos.length(), 2.8 / 60.0, 0.0001)


func _blind_step(walls: ArenaWalls, target: Vector2) -> void:
	f.brain.feed(f, target)
	f.brain.seen.los_blocked = true
	f.track.walk.observe(f, walls, FLOOR)
	f.track.walk.recover(f, f.body.pos, target)
