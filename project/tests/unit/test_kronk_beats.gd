extends GutTest
## The moments of Kronk's fight a player feels (KronkBeats): a mark, a kick and a cue on the
## tick the magnet or his feet land, the lurch comes down, Rivet strikes the stuck magnet, it jams.

var _fight: BossFight
var _moves: KronkMoves
var _beats: KronkBeats
var _tick: int = 0


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"kronk")
	var reg: RngRegistry = RngRegistry.new(4)
	_fight = BossFight.new(spec, reg.stream(spec.rng), Vector2.ZERO)
	_fight.moves.bind(_fight, reg)
	_fight.start()
	_fight.brain = BossBrain.new(_fight, reg.stream(&"beats_test"))
	_moves = _fight.moves as KronkMoves
	@warning_ignore("return_value_discarded")
	_fight.step(0, Vector2(8.0, 0.0), 0.6)  # the first tick under the brain arms the duel rows
	_beats = KronkBeats.new()
	_beats.steps = KronkSteps.new()
	_beats.sound = autofree(KronkSound.new())  # no service: it only counts what was asked
	_tick = 0


func _play(id: StringName, target: Vector2) -> void:
	_fight.begin(_fight.spec.attacks[id], target)
	for i: int in _fight.attack.windup + 2:
		_tick += 1
		@warning_ignore("return_value_discarded")
		_fight.step(_tick, target, 0.6)
		_beats.watch(_fight, _moves)


func test_the_magnet_hitting_the_ground_is_one_heavy_mark_and_a_crash() -> void:
	_play(&"magnet_slam", Vector2(8.0, 0.0))
	assert_eq(_beats.impacts, 1)
	assert_eq(_beats.steps.count(), 1)
	assert_almost_eq(_beats.steps.last().y, KronkBeats.SLAM, 0.001)
	var heard: Dictionary[StringName, int] = {KronkSound.SLAM: 1, KronkSound.HITCH: 1}
	assert_eq(_beats.sound.asked, heard, "n38: the cable clanks at the lock, the magnet crashes")


func test_the_stomp_lands_under_his_own_feet() -> void:
	_play(&"stomp", Vector2(2.0, 0.0))
	assert_eq(_beats.steps.last().y, KronkBeats.STOMP)
	assert_eq(_beats.sound.asked, {KronkSound.LAND: 1} as Dictionary[StringName, int])


func test_a_fan_or_a_lane_leaves_no_ground_mark() -> void:
	_play(&"claw_jab", Vector2(4.0, 0.0))
	assert_eq(_beats.impacts, 0)
	assert_eq(_beats.steps.count(), 0)


func test_a_strike_on_the_magnet_clangs_and_a_jam_crackles() -> void:
	var t: KronkTuning = _moves.tuning
	@warning_ignore("return_value_discarded")
	_moves.magnet.take(4.0, 10)
	@warning_ignore("return_value_discarded")
	_fight.step(10, Vector2(8.0, 0.0), 0.6)
	_beats.watch(_fight, _moves)
	assert_eq(_beats.clangs, 1)
	_beats.watch(_fight, _moves)
	assert_eq(_beats.clangs, 1, "once per hit")
	@warning_ignore("return_value_discarded")
	_moves.magnet.take(t.magnet_jam_hp, 12)
	_beats.watch(_fight, _moves)
	var asked: Dictionary[StringName, int] = _beats.sound.asked
	assert_eq(asked, {KronkSound.CLANG: 2, KronkSound.JAM: 1} as Dictionary[StringName, int])


func test_a_footfall_is_a_light_mark_and_a_thud() -> void:
	_beats.footfall(_fight, Vector2(1.0, 0.0))
	assert_eq(_beats.steps.last().y, 1.0)
	assert_eq(_beats.sound.asked, {KronkSound.STEP: 1} as Dictionary[StringName, int])
