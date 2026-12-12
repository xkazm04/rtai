extends GutTest
## The suit's walk and tells under the brain (KrumpSuit, KrumpStride, KrumpWindup; n38 gap 2):
## weight, the cut-off, the gears, the step-in through a tell and the dropped blow.

var _fight: BossFight
var _moves: KrumpMoves
var _brain: BossBrain
var _stride: KrumpStride
var _table: KrumpTable = KrumpTable.shipped()


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"krump")
	var rng: RngRegistry = RngRegistry.new(3)
	_fight = BossFight.new(spec, rng.stream(spec.rng), Vector2.ZERO)
	_fight.moves.bind(_fight, rng)
	_brain = BossBrain.new(_fight, rng.stream(spec.rng))
	_fight.brain = _brain
	_fight.start(0)
	_moves = _fight.moves as KrumpMoves
	_stride = _moves.suit.stride
	_fight.body.pos = Vector2.ZERO
	_fight.body.facing = Vector2.RIGHT


## `ticks` IDLE walk ticks with Rivet at `at` moving `vel` m/s (his place advances with it).
func _walk(at: Vector2, vel: Vector2, ticks: int) -> Vector2:
	_brain.feed(_fight, at - vel * SimClock.TICK_DT)
	for i: int in ticks:
		_brain.feed(_fight, at)
		_stride.step(_fight, _brain)
		at += vel * SimClock.TICK_DT
	return at


func test_off_without_the_brain() -> void:
	var spec: BossSpec = BossSpec.shipped(&"krump")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(3).stream(&"t"), Vector2.ZERO)
	f.moves.bind(f, RngRegistry.new(3))
	f.start(0)
	assert_false((f.moves as KrumpMoves).suit.stride.on(), "brain off: the base's walk")
	assert_true(_stride.on())


func test_he_eases_into_his_walk() -> void:
	@warning_ignore("return_value_discarded")
	_walk(Vector2(9, 0), Vector2.ZERO, 1)
	var accel: float = BossAttack.opt(_table.stride, "accel_mps2", 0.0)
	assert_almost_eq(_stride.vel.length(), accel / 60.0, 0.0001, "one tick of accel_mps2")
	@warning_ignore("return_value_discarded")
	_walk(Vector2(9, 0), Vector2.ZERO, 10)
	assert_almost_eq(_stride.vel.length(), accel * 11.0 / 60.0, 0.0001, "still easing in")
	var r: BossRead = BossRead.new()
	r.dist = 12.0
	r.rel = Vector2(12, 0)
	var mps: float = BossAttack.opt(_fight.spec.brain, "move_mps", 0.0)
	assert_almost_eq(_stride.wanted(_fight, r, 3.2).length(), mps, 0.0001, "a stride is his walk")


func test_he_cuts_off_a_runner_instead_of_following() -> void:
	@warning_ignore("return_value_discarded")
	_walk(Vector2(8, 0), Vector2(0, 5), 1)  # inside the dash's when_m, past stalk_m
	var lead: float = BossAttack.opt(_table.stride, "lead_s", 0.0)
	var goal: Vector2 = Vector2(8, 0) + Vector2(0, 5) * lead  # 8 m away: lead_s caps the look
	assert_almost_eq(_stride.vel.normalized().angle_to(goal.normalized()), 0.0, 0.01)
	assert_gt(_stride.vel.y, 0.0, "he walks at where Rivet is going")


func test_gears() -> void:
	var r: BossRead = BossRead.new()
	r.dist = 5.0
	assert_eq(_stride.pick_gear(r), KrumpStride.Gear.STALK, "inside stalk_m he stalks")
	r.dist = 12.0
	assert_eq(_stride.pick_gear(r), KrumpStride.Gear.STRIDE)
	r.closing = -3.0
	assert_eq(_stride.pick_gear(r), KrumpStride.Gear.SURGE, "a Rivet getting away: the surge")


func test_a_stalk_slides_to_the_side_he_circles_to() -> void:
	_fight.body.pos = Vector2.ZERO
	var at: Vector2 = Vector2(5, 0)
	_brain.feed(_fight, at)
	_brain.feed(_fight, at + Vector2(0, 0.1))  # 6 m/s round him: counter-clockwise on screen
	var want: Vector2 = _stride.wanted(_fight, _brain.seen, 3.2)
	assert_eq(_stride.gear, KrumpStride.Gear.STALK)
	assert_gt(want.y, 0.0, "the slide goes the way he circles")


func _tell(id: StringName, rivet: Vector2) -> void:
	_brain.feed(_fight, rivet)
	_fight.begin(_fight.spec.attacks[id], rivet)


func test_through_a_jab_tell_he_steps_in_until_the_lock() -> void:
	var rivet: Vector2 = Vector2(4.2, 0)  # past in_k of the jab's reach (0.8 x 4 m)
	_tell(&"fist_jab", rivet)
	var a: BossAttack = _fight.spec.attacks[&"fist_jab"]
	assert_eq(a.lock, 15, "duel_rows: the jab locks 0.25 s before it lands")
	var step: float = BossAttack.opt(
		BossAttack.opt_object(_table.stride, "windup"), "step_mps", 0.0
	)
	var moved: int = 0
	while _fight.state == BossFight.State.WINDUP:
		_brain.feed(_fight, rivet)
		var was: Vector2 = _fight.body.pos
		@warning_ignore("return_value_discarded")
		_fight.step(_fight.now() + 1, rivet, 0.4)
		moved += 1 if _fight.body.pos != was else 0
	assert_eq(moved, a.windup - a.lock, "he shuffles in only until the aim locks")
	var got: float = step * moved / 60.0
	assert_almost_eq(_fight.origin.x, got, 0.001, "the blow comes from where he got to")


func test_he_drops_a_jab_when_rivet_gets_clear() -> void:
	_tell(&"fist_jab", Vector2(3.5, 0))
	@warning_ignore("return_value_discarded")
	_fight.step(1, Vector2(3.5, 0), 0.4)
	_brain.feed(_fight, Vector2(9.0, 0))  # out past max_m + leave_m, going away
	_brain.seen.closing = -6.0
	@warning_ignore("return_value_discarded")
	_fight.step(2, Vector2(9.0, 0), 0.4)
	assert_eq(_fight.state, BossFight.State.IDLE, "no whiff to stand through")
	assert_eq(_moves.suit.windup.cancels, 1)
	assert_eq(_fight.ready_at[&"fist_jab"], 2 + 30, "cancel_cd_s 0.5")


func test_after_the_lock_nothing_moves() -> void:
	var rivet: Vector2 = Vector2(4.2, 0)
	_tell(&"fist_jab", rivet)
	_fight.locked = true
	_brain.feed(_fight, Vector2(20, 0))
	@warning_ignore("return_value_discarded")
	_fight.step(1, Vector2(20, 0), 0.4)
	assert_eq(_fight.state, BossFight.State.WINDUP, "a locked blow is thrown: the d8 rule")
	assert_eq(_fight.body.pos, Vector2.ZERO)


func test_led_and_heavy_blows_are_not_tracked() -> void:
	_tell(&"stomp", Vector2(6, 0))
	assert_false(_moves.suit.windup.tracks(_fight), "the stomp keeps its tell")


func test_cover_close_by_pushes_his_walk_off_it() -> void:
	var wall: Array[Rect2] = [Rect2(Vector2(-10, -3), Vector2(20, 1))]  # its face at y -2
	var room_m: float = BossAttack.opt(_table.stride, "room_m", 0.0)
	var r: float = _fight.body.radius_m
	var push: Vector2 = _stride.room_from(wall, Vector2(0, -2 + r + room_m * 0.5), r)
	assert_almost_eq(push, Vector2(0, 0.5), Vector2(0.001, 0.001), "half way into room_m: half")
	var far: Vector2 = _stride.room_from(wall, Vector2(0, -2 + r + room_m + 0.1), r)
	assert_eq(far, Vector2.ZERO, "beyond room_m nothing")
	_stride.room = Vector2(0, 1)
	var r2: BossRead = BossRead.new()
	r2.dist = 12.0
	r2.rel = Vector2(12, 0)
	var want: Vector2 = _stride.wanted(_fight, r2, 3.2)
	assert_gt(want.y, 0.0, "his walk bends off the wall")


func test_a_led_megaphone_turns_with_rivet_until_its_own_lock() -> void:
	var a: BossAttack = _fight.spec.attacks[&"megaphone"]
	assert_eq(a.lock, 36, "duel_rows: aim_lock_s 0.6")
	_tell(&"megaphone", Vector2(6, 0))
	_fight.locked = true  # the brain locks a led blow at its pick
	var rivet: Vector2 = Vector2(6, 0)
	var ticks: int = 0
	while _fight.state == BossFight.State.WINDUP and ticks < a.windup - a.lock - 1:
		rivet = rivet.rotated(0.02)  # he circles round the suit
		_brain.feed(_fight, rivet)
		@warning_ignore("return_value_discarded")
		_fight.step(_fight.now() + 1, rivet, 0.4)
		ticks += 1
	assert_false(_fight.locked, "still turning before its lock")
	assert_gt(_fight.aim.angle(), 0.05, "the horn followed him round")
	assert_eq(_fight.body.pos, Vector2.ZERO, "a led blow does not step in")
	while _fight.state == BossFight.State.WINDUP:
		_brain.feed(_fight, rivet)
		@warning_ignore("return_value_discarded")
		_fight.step(_fight.now() + 1, rivet, 0.4)
		if _fight.locked:
			break
	var at_lock: Vector2 = _fight.aim
	rivet = rivet.rotated(0.5)
	_brain.feed(_fight, rivet)
	@warning_ignore("return_value_discarded")
	_fight.step(_fight.now() + 1, rivet, 0.4)
	assert_eq(_fight.aim, at_lock, "after the lock it holds (d8)")
