extends GutTest
## n45 torque-pin: beside a car, a prop or the kerb Torque leaves Rivet a side (TorquePin,
## TorqueWaysOut), and Rivet's feet are not held in a gap narrower than he is.

const FLOOR: Rect2 = Rect2(0.0, 0.0, 30.0, 20.0)
const BASE: PackedStringArray = ["--duel-stack=on", "--boss-brain=on", "--boss-track=on"]
const ON: String = "--torque-pin-n45=on"
const OFF: String = "--torque-pin-n45=off"
const RIVET_R: float = 0.6
const INTRO_TICKS: int = 60
## The kerb wall along the top and the end of a parked car: Rivet stands in the corner of the two.
const KERB: Rect2 = Rect2(0.0, -1.0, 30.0, 1.0)
const CAR: Rect2 = Rect2(5.4, 0.15, 4.6, 1.9)
const CORNER: Vector2 = Vector2(10.6, 0.6)

var _walls: ArenaWalls


func before_each() -> void:
	_walls = ArenaWalls.new()


func after_each() -> void:
	LaunchArgs.parse()


func _fight(flag: String, at: Vector2, rivet: Vector2, boxes: Array[Rect2]) -> BossFight:
	LaunchArgs.parse(BASE + PackedStringArray([flag]))
	_walls.boxes = boxes
	var spec: BossSpec = BossSpec.shipped(&"torque")
	spec.arena.parked.clear()
	var rng: RngRegistry = RngRegistry.new(5)
	var f: BossFight = BossFight.new(spec, rng.stream(spec.rng), at)
	f.moves.bind(f, rng)
	f.brain = BossBrain.enrol(f, rng.stream(spec.rng))
	f.start(0)
	f.track.target_r = RIVET_R
	_see(f, rivet)
	return f


func _see(f: BossFight, rivet: Vector2) -> void:
	f.brain.feed(f, rivet)
	f.track.walk.observe(f, _walls, FLOOR)


func _pin(f: BossFight) -> TorquePin:
	return (f.moves as TorqueMoves).pin


## `ticks` of the fight with Rivet standing still; the longest run of them with every way shut, not
## counting the opening, when Torque squares up and cannot take a step.
func _longest_shut(f: BossFight, rivet: Vector2, ticks: int) -> int:
	var ways: Array[PackedVector2Array] = TorqueWaysOut.of(_walls, FLOOR, rivet, RIVET_R)
	var spell: int = 0
	var longest: int = 0
	for i: int in ticks:
		_see(f, rivet)
		@warning_ignore("return_value_discarded")
		f.step(i + 1, rivet, RIVET_R)
		f.body.pos = _walls.push_out(f.body.pos, f.body.radius_m)
		var shut: bool = not TorqueWaysOut.any_clear(ways, f.body.pos, TorquePin.touch_m())
		spell = spell + 1 if shut and i >= INTRO_TICKS else 0
		longest = maxi(longest, spell)
	return longest


func test_a_corner_has_ways_and_the_open_street_asks_for_none() -> void:
	_walls.boxes = [KERB, CAR]
	var ways: Array[PackedVector2Array] = TorqueWaysOut.of(_walls, FLOOR, CORNER, RIVET_R)
	assert_gt(ways.size(), 0)
	for way: PackedVector2Array in ways:
		assert_gt(way[2].y, way[0].y, "a way leads on to the middle of the street")
	assert_eq(TorqueWaysOut.of(_walls, FLOOR, Vector2(20.0, 12.0), RIVET_R).size(), 0)


func test_pressed_a_little_into_a_wall_he_still_has_ways() -> void:
	_walls.boxes = [KERB, CAR]
	var ways: Array[PackedVector2Array] = TorqueWaysOut.of(
		_walls, FLOOR, CORNER - Vector2(0.12, 0.1), RIVET_R
	)
	assert_gt(ways.size(), 0)


func test_across_the_corner_he_shuts_it_and_beside_it_he_does_not() -> void:
	_walls.boxes = [KERB, CAR]
	var ways: Array[PackedVector2Array] = TorqueWaysOut.of(_walls, FLOOR, CORNER, RIVET_R)
	var room: float = TorquePin.touch_m()
	assert_false(TorqueWaysOut.any_clear(ways, CORNER + Vector2(0.9, 1.35), room))
	assert_true(TorqueWaysOut.any_clear(ways, CORNER + Vector2(3.5, 0.2), room))


func test_he_holds_the_corner_shut_without_the_switch_and_opens_it_with_it() -> void:
	var at: Vector2 = CORNER + Vector2(1.2, 1.3)
	var off: int = _longest_shut(_fight(OFF, at, CORNER, [KERB, CAR]), CORNER, 600)
	assert_gt(off, 60, "the fault is there with the switch off")
	var f: BossFight = _fight(ON, at, CORNER, [KERB, CAR])
	assert_lt(_longest_shut(f, CORNER, 600), 45)
	assert_gt(_pin(f).given, 0)


func test_he_stays_in_reach_while_he_gives_way() -> void:
	var f: BossFight = _fight(ON, CORNER + Vector2(1.2, 1.3), CORNER, [KERB, CAR])
	var far: float = 0.0
	for i: int in 50:
		_see(f, CORNER)
		_pin(f).step(f, CORNER, RIVET_R)
		_pin(f).hold(f, f.body.pos)
		far = maxf(far, f.body.pos.distance_to(CORNER))
	assert_true(_pin(f).leaves_way(f.body.pos))
	assert_lt(far, 3.0)


func test_in_a_tell_and_doubled_over_he_stands_and_upright_he_steps() -> void:
	var at: Vector2 = CORNER + Vector2(1.2, 1.3)
	var f: BossFight = _fight(ON, at, CORNER, [KERB, CAR])
	f.attack = f.spec.attacks[&"jab"]
	f.state = BossFight.State.WINDUP
	f.t = 1
	_pin(f).step(f, CORNER, RIVET_R)
	assert_ne(_pin(f).goal, Vector2.INF, "he knows where he ought to stand")
	assert_eq(f.body.pos, at, "in a tell he does not slide there")
	f.state = BossFight.State.RECOVER
	_pin(f).step(f, CORNER, RIVET_R)
	assert_eq(f.body.pos, at, "nor doubled over")
	f.t = f.attack.recovery
	_pin(f).step(f, CORNER, RIVET_R)
	assert_ne(f.body.pos, at)


func test_off_it_neither_moves_nor_writes() -> void:
	var at: Vector2 = CORNER + Vector2(1.2, 1.3)
	var f: BossFight = _fight(OFF, at, CORNER, [KERB, CAR])
	_pin(f).step(f, CORNER, RIVET_R)
	_pin(f).hold(f, Vector2.ZERO)
	assert_eq(f.body.pos, at)
	var out: StreamPeerBuffer = StreamPeerBuffer.new()
	_pin(f).write_state(out)
	assert_eq(out.get_size(), 0)


func test_the_gap_behind_a_prop_lets_his_feet_go() -> void:
	var probe: VaultProbe = PlayerMotion.shipped().vault.probe
	probe.boxes = {Rect2(4.0, 1.0, 4.0, 2.0): "cover_high", KERB: "wall_high"}
	var me: Fighter = Fighter.make(Fighter.Kind.RIVET, 0, Vector2(6.0, 0.5), 100.0)
	me.radius_m = RIVET_R
	LaunchArgs.parse(PackedStringArray([OFF]))
	assert_false(PlayerGap.wedged(probe, me))
	LaunchArgs.parse(PackedStringArray([ON]))
	assert_true(PlayerGap.wedged(probe, me))
	me.pos = Vector2(12.0, 5.0)
	assert_false(PlayerGap.wedged(probe, me), "on free floor the guard stays")
