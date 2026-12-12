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


func test_cut_uses_velocity_and_preserves_a_steps_length() -> void:
	var at: Vector2 = Vector2.RIGHT * 10.0
	f.brain.feed(f, at)
	f.brain.seen.vel = Vector2.DOWN * 5.0
	f.body.pos = Vector2.RIGHT * 0.2
	f.track.walk.idle(f, Vector2.ZERO, at)
	assert_almost_eq(f.body.pos.length(), 0.2, 0.0001)
	assert_almost_eq(f.body.pos.angle(), atan2(3.0, 10.0), 0.0001)
	assert_eq(BossTrackWalk.intercept(at, Vector2.LEFT * 100.0, 0.6), Vector2.RIGHT)
	assert_eq(BossTrackWalk.intercept(Vector2.ZERO, Vector2.UP, 0.6), Vector2.ZERO)


func test_keeps_an_authored_slip_and_a_committed_landing() -> void:
	var at: Vector2 = Vector2.RIGHT * 10.0
	f.brain.feed(f, at)
	f.brain.seen.vel = Vector2.UP * 5.0
	f.body.pos = Vector2.DOWN * 0.2
	f.track.walk.idle(f, Vector2.ZERO, at)
	assert_eq(f.body.pos, Vector2.DOWN * 0.2)
	f.body.pos = Vector2.RIGHT * 0.15
	f.brain.mover.hold = true
	f.track.walk.idle(f, Vector2.ZERO, at)
	assert_eq(f.body.pos, Vector2.RIGHT * 0.15)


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
		if lost < BossTrackWalk.ROUTE_AFTER:
			assert_eq(f.body.pos, Vector2.ZERO)
	assert_false(walls.blocks(f.body.pos, at))
	assert_lt(lost, 220)


func test_does_not_detour_after_a_respawn_off_the_floor() -> void:
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes.append(Rect2(3, -2, 3, 4))
	for tick: int in 90:
		_stand(walls, Vector2(45.0, 0.0))
	assert_eq(f.body.pos, Vector2.ZERO)


func test_unreachable_pick_waits_unless_rivet_is_closing() -> void:
	var a: BossAttack = f.spec.attacks[&"royal_charge"]
	f.body.radius_m = 1.0
	assert_true(a.fits(18.0))
	assert_false(BossTrackCheck.fits(f, a, 18.0))
	assert_true(BossTrackCheck.fits(f, a, 15.6))
	f.brain.seen.closing = 15.0
	assert_true(BossTrackCheck.fits(f, a, 18.0))
	f.track = null
	assert_true(BossTrackCheck.fits(f, a, 18.0))


func test_reaction_remains_pending_when_the_blow_cannot_reach() -> void:
	var trigger: BossReactions.Row = BossReactions.Row.new()
	trigger.move = &"royal_charge"
	trigger.seen = 0
	f.brain.reactions.rows = [trigger]
	f.brain.feed(f, Vector2(19.0, 0.0))
	assert_null(f.brain.reactions.take(f, f.brain.seen))
	assert_eq(trigger.seen, 0)
	f.brain.feed(f, Vector2(10.0, 0.0))
	assert_eq(f.brain.reactions.take(f, f.brain.seen), f.spec.attacks[trigger.move])
	assert_eq(trigger.seen, -1)


func _stand(walls: ArenaWalls, at: Vector2) -> void:
	f.brain.feed(f, at)
	f.brain.seen.los_blocked = true
	f.track.walk.observe(f, walls, FLOOR)
	f.track.walk.idle(f, f.body.pos, at)
