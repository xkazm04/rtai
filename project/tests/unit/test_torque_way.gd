extends GutTest
## n45 torque-walls: Torque's leaps have a free way before he tells them (TorqueWay): a kick starts
## at a solid and comes down on free floor, a spin stops short of what stands in its way.

const FLOOR: Rect2 = Rect2(0.0, 0.0, 30.0, 20.0)
const ON: PackedStringArray = [
	"--duel-stack=on", "--boss-brain=on", "--boss-track=on", "--torque-walls-n45=on"
]
const OFF: PackedStringArray = ["--duel-stack=on", "--boss-brain=on", "--boss-track=on"]
const PLANTER: Rect2 = Rect2(12.0, 8.0, 1.0, 4.5)

var _walls: ArenaWalls


func before_each() -> void:
	_walls = ArenaWalls.new()


func after_each() -> void:
	LaunchArgs.parse()


## Torque at `at` in phase 2 on FLOOR among `boxes`, his lot's cars left out, Rivet at `rivet`.
func _fight(
	flags: PackedStringArray, at: Vector2, rivet: Vector2, boxes: Array[Rect2]
) -> BossFight:
	LaunchArgs.parse(flags)
	_walls.boxes = boxes
	var spec: BossSpec = BossSpec.shipped(&"torque")
	spec.arena.parked.clear()
	var rng: RngRegistry = RngRegistry.new(5)
	var f: BossFight = BossFight.new(spec, rng.stream(spec.rng), at)
	f.moves.bind(f, rng)
	f.brain = BossBrain.enrol(f, rng.stream(spec.rng))
	f.start(1)
	f.track.target_r = 0.4
	_see(f, rivet)
	return f


func _see(f: BossFight, rivet: Vector2) -> void:
	f.brain.feed(f, rivet)
	f.track.walk.observe(f, _walls, FLOOR)


## Tells `id` at a Rivet who stands: did a step of his cross a box?
func _tell(f: BossFight, id: StringName, rivet: Vector2) -> bool:
	f.begin(f.spec.attacks[id], rivet)
	var crossed: bool = false
	for i: int in f.spec.attacks[id].windup:
		var from: Vector2 = f.body.pos
		_see(f, rivet)
		@warning_ignore("return_value_discarded")
		f.step(i + 1, rivet, 0.4)
		crossed = crossed or _walls.blocks(from, f.body.pos)
		f.body.pos = _walls.push_out(f.body.pos, f.body.radius_m)
	return crossed


func _way(f: BossFight) -> TorqueWay:
	return (f.moves as TorqueMoves).way


func test_the_spin_goes_through_a_planter_without_the_switch_and_not_with_it() -> void:
	var at: Vector2 = Vector2(10.5, 10.0)
	var rivet: Vector2 = Vector2(15.8, 10.0)
	var off: BossFight = _fight(OFF, at, rivet, [PLANTER])
	assert_true(_tell(off, TorqueMoves.SPIN, rivet), "the fault is there with the switch off")
	var f: BossFight = _fight(ON, at, rivet, [PLANTER])
	assert_false(_tell(f, TorqueMoves.SPIN, rivet))
	assert_ne(f.state, BossFight.State.ACTIVE, "a spin that cannot reach him is dropped")


func test_a_shut_spin_weighs_nothing_and_an_open_one_does() -> void:
	var rivet: Vector2 = Vector2(15.8, 10.0)
	var f: BossFight = _fight(ON, Vector2(10.5, 10.0), rivet, [PLANTER])
	_way(f).look(f)
	assert_true(_way(f).shut(TorqueMoves.SPIN))
	assert_eq(f.moves.pick_k(TorqueMoves.SPIN), 0.0)
	f = _fight(ON, Vector2(10.5, 10.0), rivet, [])
	_way(f).look(f)
	assert_false(_way(f).shut(TorqueMoves.SPIN))
	assert_gt(f.moves.pick_k(TorqueMoves.SPIN), 0.0)


func test_a_kick_starts_at_a_wall_and_comes_round_the_planter() -> void:
	var rivet: Vector2 = Vector2(15.0, 10.0)
	var kerb: Rect2 = Rect2(8.0, 2.0, 12.0, 1.0)
	var f: BossFight = _fight(ON, Vector2(9.0, 10.0), rivet, [PLANTER, kerb])
	var crossed: bool = _tell(f, TorqueMoves.WALL_KICK, rivet)
	var kick: Vector2 = (f.moves as TorqueMoves).kick_at
	assert_almost_eq(
		kick.distance_to(kick.clamp(kerb.position, kerb.end)), 0.8, 0.01, "at the kerb"
	)
	assert_false(crossed)
	assert_eq(f.state, BossFight.State.ACTIVE)
	assert_lt(f.body.pos.distance_to(f.origin), 0.05, "he lands where he planted")
	assert_lt(f.body.pos.distance_to(rivet), 2.7, "with Rivet in the ring")


func test_a_wall_with_a_run_up_comes_before_the_one_at_his_elbow() -> void:
	var rivet: Vector2 = Vector2(12.0, 10.0)
	var near: Rect2 = Rect2(8.0, 11.0, 2.0, 1.0)
	var far: Rect2 = Rect2(3.0, 4.0, 4.0, 1.0)
	var f: BossFight = _fight(ON, Vector2(9.0, 10.0), rivet, [near, far])
	f.begin(f.spec.attacks[TorqueMoves.WALL_KICK], rivet)
	var kick: Vector2 = (f.moves as TorqueMoves).kick_at
	assert_almost_eq(kick.distance_to(kick.clamp(far.position, far.end)), 0.8, 0.01)
	f = _fight(ON, Vector2(9.0, 10.0), rivet, [near])
	f.begin(f.spec.attacks[TorqueMoves.WALL_KICK], rivet)
	assert_ne((f.moves as TorqueMoves).kick_at, Vector2.INF, "with only that one he uses it")


func test_no_wall_no_kick() -> void:
	var rivet: Vector2 = Vector2(18.0, 10.0)
	var f: BossFight = _fight(ON, Vector2(10.0, 10.0), rivet, [])
	f.t = 60
	_way(f).look(f)
	assert_true(_way(f).shut(TorqueMoves.WALL_KICK))
	f.begin(f.spec.attacks[TorqueMoves.WALL_KICK], rivet)
	assert_eq(f.state, BossFight.State.IDLE, "a tell begun all the same is dropped at once")


func test_a_car_that_comes_into_the_run_up_ends_the_tell() -> void:
	var rivet: Vector2 = Vector2(16.0, 10.0)
	var f: BossFight = _fight(ON, Vector2(9.0, 10.0), rivet, [Rect2(8.0, 2.0, 12.0, 1.0)])
	f.begin(f.spec.attacks[TorqueMoves.WALL_KICK], rivet)
	assert_eq(f.state, BossFight.State.WINDUP)
	_walls.moving.add(Vector2(9.0, 6.5), Vector2.RIGHT, Vector2(2.0, 0.9), 1)
	_see(f, rivet)
	@warning_ignore("return_value_discarded")
	f.step(1, rivet, 0.4)
	assert_ne(f.state, BossFight.State.WINDUP)


func test_once_planted_the_landing_stays() -> void:
	var rivet: Vector2 = Vector2(16.0, 10.0)
	var f: BossFight = _fight(ON, Vector2(9.0, 10.0), rivet, [Rect2(8.0, 2.0, 12.0, 1.0)])
	var a: BossAttack = f.spec.attacks[TorqueMoves.WALL_KICK]
	f.begin(a, rivet)
	var planted: Vector2 = Vector2.INF
	for i: int in a.windup - 1:
		rivet += Vector2(0.1, 0.0)
		_see(f, rivet)
		@warning_ignore("return_value_discarded")
		f.step(i + 1, rivet, 0.4)
		if f.locked and planted == Vector2.INF:
			planted = f.origin
	assert_ne(planted, Vector2.INF)
	assert_eq(f.origin, planted, "the blow goes where the body said")


func test_touches_is_the_body_and_not_the_square_round_it() -> void:
	var box: Rect2 = Rect2(0.0, 0.0, 2.0, 2.0)
	assert_true(TorqueGround.touches(box, Vector2(-3, 1), Vector2(5, 1), 0.5), "through")
	assert_true(
		TorqueGround.touches(box, Vector2(-3, -0.3), Vector2(5, -0.3), 0.5), "along, too near"
	)
	assert_false(
		TorqueGround.touches(box, Vector2(-3, -0.6), Vector2(5, -0.6), 0.5), "along, clear"
	)
	assert_false(
		TorqueGround.touches(box, Vector2(-0.4, -0.4), Vector2(-3, -0.4), 0.5), "off the corner"
	)


func test_the_street_has_none_of_his_lots_cars() -> void:
	LaunchArgs.parse(ON)
	assert_eq(GauntletBoss.scaled(&"torque").arena.parked.size(), 0)
	LaunchArgs.parse(OFF)
	assert_eq(GauntletBoss.scaled(&"torque").arena.parked.size(), 4)


func test_without_the_switch_nothing_is_shut() -> void:
	var f: BossFight = _fight(OFF, Vector2(10.5, 10.0), Vector2(15.8, 10.0), [PLANTER])
	f.t = 60
	_way(f).look(f)
	assert_false(_way(f).shut(TorqueMoves.SPIN))
	assert_false(_way(f).shut(TorqueMoves.WALL_KICK))
