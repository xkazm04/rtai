extends GutTest
## The suit reels from perfect defence (KrumpReel, n38 gap 4): a parried cross, a stomp whose
## window closed on a roll's i-frames. Nothing else knocks it down.

var _fight: BossFight
var _reel: KrumpReel
var _cfg: Dictionary = {
	"after_s": 0.5,
	"calm_s": 0.8,
	"cd_s": 5.0,
	"down_k": 1.5,
	"down_s": 1.0,
	"parried": ["fist_cross"],
	"parry_beat_s": 0.6,
	"rolled": ["stomp"],
}


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"krump")
	var rng: RngRegistry = RngRegistry.new(3)
	_fight = BossFight.new(spec, rng.stream(spec.rng), Vector2.ZERO)
	_fight.moves.bind(_fight, rng)
	_fight.brain = BossBrain.new(_fight, rng.stream(spec.rng))
	_fight.start(1)
	_reel = KrumpReel.new()
	_reel.setup(_cfg)


## `id` just ended its active window (cut short by a parry, or run out) on tick `now`.
func _after(id: StringName, now: int) -> void:
	_fight.brain.feed(_fight, Vector2(3, 0))
	_fight.begin(_fight.spec.attacks[id], Vector2(3, 0))
	_fight.state = BossFight.State.RECOVER
	_fight.t = 0
	@warning_ignore("return_value_discarded")
	_fight.step(now, Vector2(3, 0), 0.4)  # stamps now(); one recovery tick
	_fight.t = 0


func test_a_parried_cross_makes_him_reel() -> void:
	_after(&"fist_cross", 100)
	assert_true(_reel.step(_fight, 100))
	assert_eq(_fight.state, BossFight.State.DOWN)
	assert_eq(_fight.down_ticks, 60, "down_s 1.0")
	assert_eq(_fight.down_k, 1.5)
	assert_eq(_reel.by_parry, 1)


func test_a_parry_seen_once() -> void:
	_after(&"fist_cross", 100)
	assert_true(_reel.step(_fight, 100))
	_after(&"fist_cross", 101)
	assert_false(_reel.step(_fight, 100), "an old parry tick is no new parry")


func test_a_parried_jab_does_not() -> void:
	_after(&"fist_jab", 100)
	assert_false(_reel.step(_fight, 100), "only the committed blows in `parried`")
	assert_eq(_reel.beats, 1, "but any parry buys a beat")
	for id: StringName in _fight.spec.phases[_fight.phase].attacks:
		assert_gte(_fight.ready_at[id], 100 + 36, "parry_beat_s 0.6: no blow of his for 36 ticks")


func test_a_reel_is_followed_by_a_free_beat() -> void:
	_after(&"fist_cross", 100)
	assert_true(_reel.step(_fight, 100))
	for id: StringName in _fight.spec.phases[_fight.phase].attacks:
		assert_gte(_fight.ready_at[id], 100 + 60 + 30, "down_s 1.0 + after_s 0.5")


## Rivet's roll began on tick `at` (the reel reads it from the brain's read).
func _roll(at: int) -> void:
	_fight.brain.seen.rolled = true
	_fight.t = 0
	_fight.state = BossFight.State.IDLE
	_fight.attack = null
	@warning_ignore("return_value_discarded")
	_fight.step(at, Vector2(3, 0), 0.4)
	@warning_ignore("return_value_discarded")
	_reel.step(_fight, -1)
	_fight.brain.seen.rolled = false


func test_a_slipped_stomp_makes_him_reel() -> void:
	_roll(190)
	_after(&"stomp", 200)
	_fight.was_met = true
	_fight.landed = false
	assert_true(_reel.step(_fight, -1))
	assert_eq(_reel.by_roll, 1)


func test_a_roll_at_his_back_does_not_earn_it() -> void:
	_roll(190)
	_after(&"stomp", 200)
	_fight.body.facing = Vector2.LEFT  # Rivet (east) at his back
	_fight.was_met = true
	_fight.landed = false
	assert_false(_reel.step(_fight, -1))


func test_a_roll_spammer_does_not_earn_it() -> void:
	_roll(160)
	_roll(190)  # 0.5 s after the last one: spam, not a read
	_after(&"stomp", 200)
	_fight.was_met = true
	_fight.landed = false
	assert_false(_reel.step(_fight, -1))


func test_a_stomp_that_landed_after_the_roll_does_not() -> void:
	_after(&"stomp", 200)
	_fight.was_met = true
	_fight.landed = true
	assert_false(_reel.step(_fight, -1))


func test_cooldown() -> void:
	_after(&"fist_cross", 100)
	assert_true(_reel.step(_fight, 100))
	_after(&"fist_cross", 200)
	assert_false(_reel.step(_fight, 200), "cd_s 5: not again inside 300 ticks")
	_after(&"fist_cross", 400)
	assert_true(_reel.step(_fight, 400))


func test_off_without_a_row() -> void:
	var r: KrumpReel = KrumpReel.new()
	_after(&"fist_cross", 100)
	assert_false(r.step(_fight, 100))
