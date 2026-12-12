extends GutTest

var f: BossFight
var cue: BossTrackReflex
var read: BossRead


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var rng: RandomNumberGenerator = RngRegistry.new(11).stream(spec.rng)
	f = BossFight.new(spec, rng, Vector2.ZERO)
	f.moves = BossMoves.new()
	f.brain = BossBrain.new(f, rng)
	f.track = BossTrack.new(BossTrackRow.shipped(spec.id))
	f.start()
	f.body.facing = Vector2.RIGHT
	f.state = BossFight.State.RECOVER
	f.attack = f.spec.attacks[&"press_jab"]
	f.attack.recovery = 90
	cue = f.track.reflex
	read = f.brain.seen


func _tick(at: Vector2) -> void:
	f.brain.feed(f, at)
	@warning_ignore("return_value_discarded")
	f.step(f.now() + 1, at, 0.4)


func test_hand_answers_once_per_windup_and_never_escapes_the_punish() -> void:
	var at: Vector2 = Vector2.RIGHT * 2.0
	read.swinging = true
	read.winding = true
	_tick(at)
	assert_eq(cue.cue, BossTrackReflex.Cue.HAND)
	assert_eq(cue.stepped, 1)
	assert_almost_eq(f.body.pos.length(), 4.0 * sin(1.0 / 60.0), 0.0001)
	for i: int in BossTrackReflex.SPAN:
		_tick(at)
		assert_almost_eq(f.body.pos.distance_to(at), 2.0, 0.0001)
	assert_eq(cue.at, 1)
	assert_eq(cue.stepped, BossTrackReflex.SPAN)
	assert_false(cue.live(f))
	read.winding = false
	_tick(at)
	read.winding = true
	_tick(at)
	assert_eq(cue.at, f.now())


func test_roll_cuts_the_exit_instead_of_slipping_sideways() -> void:
	f.brain.feed(f, Vector2(10.0, -0.05))
	read.rolled = true
	_tick(Vector2(10.0, 0.0))
	assert_eq(cue.cue, BossTrackReflex.Cue.ROLL)
	assert_eq(cue.stepped, 1)
	assert_almost_eq(f.body.pos.angle(), atan2(3.0 * 0.6, 10.0), 0.0001)
	assert_almost_eq(f.body.pos.length(), 5.6 / 60.0, 0.0001)


func test_hand_gun_and_stage_shot_are_unioned_once() -> void:
	read.shooting = true
	cue.shots(1)
	_tick(Vector2.RIGHT * 8.0)
	assert_eq(cue.cue, BossTrackReflex.Cue.SHOT)
	assert_eq(cue.stepped, 1)
	assert_almost_eq(f.body.pos.x, 0.6 * 5.6 / 60.0, 0.0001)
	assert_almost_eq(f.body.pos.y, 0.8 * 5.6 / 60.0, 0.0001)
	read.shooting = false
	cue.shots(1)
	_tick(Vector2.RIGHT * 8.0)
	assert_eq(cue.at, 1)
	cue.shots(2)
	_tick(Vector2.RIGHT * 8.0)
	assert_eq(cue.at, 3)
	read.shooting = true
	_tick(Vector2.RIGHT * 8.0)
	assert_eq(cue.at, 4)


func test_guarded_roll_glints_without_steering_a_planted_blow() -> void:
	var at: Vector2 = Vector2.RIGHT * 2.0
	f.begin(f.attack, at)
	while not f.locked and f.state == BossFight.State.WINDUP:
		_tick(at)
	assert_true(f.locked)
	var point: Vector2 = f.origin
	var aim: Vector2 = f.aim
	read.rolled = true
	_tick(Vector2.UP * 5.0)
	assert_true(cue.live(f))
	assert_eq(cue.bearing, Vector2.UP)
	assert_eq(cue.stepped, -1)
	assert_eq(f.origin, point)
	assert_eq(f.aim, aim)
	assert_eq(f.body.pos, Vector2.ZERO)


func test_cover_and_knockdown_silence_the_reaction() -> void:
	read.shooting = true
	read.los_blocked = true
	_tick(Vector2.RIGHT * 6.0)
	assert_false(cue.live(f))
	read.los_blocked = false
	assert_true(f.knock_down(15, 2.0))
	_tick(Vector2.RIGHT * 6.0)
	assert_false(cue.live(f))
	assert_eq(f.body.pos, Vector2.ZERO)
