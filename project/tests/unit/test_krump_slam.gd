extends GutTest
## The held slam (KrumpSlam, n38 c9): a Rivet already rolling in front inside the ring when the
## stomp is about to fall keeps the foot up; one who is not, or who waits, gets the usual clock.

var _fight: BossFight
var _brain: BossBrain
var _slam: KrumpSlam
var _cfg: Dictionary = {
	"at_s": 0.07, "hold_s": 0.3, "ids": ["stomp"], "near_m": 1.0, "quiet_s": 2.0
}


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"krump")
	var rng: RngRegistry = RngRegistry.new(3)
	_fight = BossFight.new(spec, rng.stream(spec.rng), Vector2.ZERO)
	_fight.moves.bind(_fight, rng)
	_brain = BossBrain.new(_fight, rng.stream(spec.rng))
	_fight.brain = _brain
	_fight.start(0)
	_fight.body.pos = Vector2.ZERO
	_slam = KrumpSlam.new()
	_slam.setup(_cfg)


## Ticks of the stomp's tell with Rivet at `at` (rolling or not), counting how long it lasts.
func _tell(at: Vector2, rolling: bool, face: Vector2 = Vector2.ZERO, swung: bool = false) -> int:
	_brain.feed(_fight, at)
	_fight.begin(_fight.spec.attacks[&"stomp"], at)
	if face != Vector2.ZERO:
		_fight.body.facing = face
	var ticks: int = 0
	while _fight.state == BossFight.State.WINDUP and ticks < 200:
		ticks += 1
		_fight.t += 1  # the fight's own clock, as BossFight.step moves it
		_brain.seen.rolling = rolling
		_brain.seen.swinging = swung and ticks == 1
		_slam.step(_fight, _brain.seen)
		if _fight.t >= _fight.attack.windup:
			_fight.state = BossFight.State.ACTIVE
	return ticks


func test_on_the_clock_without_a_roll() -> void:
	assert_eq(_tell(Vector2(3, 0), false), _fight.spec.attacks[&"stomp"].windup)
	assert_eq(_slam.holds, 0)


func test_a_roll_begun_early_in_front_keeps_the_foot_up() -> void:
	var windup: int = _fight.spec.attacks[&"stomp"].windup
	assert_eq(_tell(Vector2(3, 0), true), windup + 18, "hold_s 0.3 = 18 ticks")
	assert_eq(_slam.holds, 1)


func test_not_at_his_back_or_outside_the_ring() -> void:
	var windup: int = _fight.spec.attacks[&"stomp"].windup
	assert_eq(_tell(Vector2(3, 0), true, Vector2.LEFT), windup, "behind him: the backhand's")
	assert_eq(_tell(Vector2(7, 0), true), windup, "rolling outside the ring + near_m")


func test_a_blade_fighter_is_not_held_against() -> void:
	var windup: int = _fight.spec.attacks[&"stomp"].windup
	assert_eq(_tell(Vector2(3, 0), true, Vector2.ZERO, true), windup, "swung within quiet_s")


func test_one_hold_per_tell() -> void:
	var windup: int = _fight.spec.attacks[&"stomp"].windup
	assert_eq(_tell(Vector2(3, 0), true), windup + 18, "held once, not again at the same tick")
