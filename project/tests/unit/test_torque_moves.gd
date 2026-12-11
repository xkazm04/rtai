extends GutTest
## Torque's own moves (TorqueMoves, TorqueHeat, torque.json): the lot's cars are solid, the dash
## zigzags, a swinging blade in his face makes him hop back, the wall-kick darts to a car and
## lands on its ring, the burst needs a line of sight, and the heat is a state of his body.

var _fight: BossFight
var _brain: BossBrain
var _moves: TorqueMoves
var _t: TorqueTuning = TorqueTuning.shipped()
var _origin: Vector2 = Vector2(100, 50)


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	_fight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), _origin + spec.arena.boss_at)
	_moves = _fight.moves as TorqueMoves
	_moves.bind(_fight, RngRegistry.new(5))
	_brain = BossBrain.new(_fight, RngRegistry.new(5).stream(&"t"))
	_fight.brain = _brain
	_fight.start()


func _see(rivet: Vector2) -> void:
	_brain.feed(_fight, rivet)
	_fight._tick += 1


func test_the_table_reads() -> void:
	assert_true(DataTable.open(TorqueTuning.TABLE, TorqueTuning.SCHEMA).ok())
	assert_gt(_t.zig_mps, 0.0)
	assert_gt(_t.hot_stance_k, 1.0, "the price of the heat")


func test_the_lots_cars_are_solid() -> void:
	var cars: Array[Rect2] = _moves.solids()
	assert_eq(cars.size(), _fight.spec.arena.parked.size())
	for i: int in cars.size():
		var pk: BossSpec.Parked = _fight.spec.arena.parked[i]
		assert_true(cars[i].has_point(_origin + pk.at), "a car's box sits on its parked spot")
		assert_false(cars[i].has_point(_fight.body.pos), "none on Torque")
		assert_false(cars[i].has_point(_origin + _fight.spec.arena.rivet_at), "none on Rivet")
		var long_x: bool = cars[i].size.x > cars[i].size.y
		assert_eq(long_x, absf(pk.head.x) > absf(pk.head.y), "its length lies along its heading")


func test_the_dash_zigzags() -> void:
	var rivet: Vector2 = _fight.body.pos + Vector2(-14, 0)
	var side: Array[float] = []
	for i: int in 30:
		_see(rivet)
		var y: float = _fight.body.pos.y
		_moves.brain_step(_fight, _brain)
		if _brain.mover.dashing():
			side.append(signf(_fight.body.pos.y - y))
	assert_gt(side.size(), 6, "he dashed at a far Rivet")
	assert_true(side.has(1.0) and side.has(-1.0), "to both sides of the line")
	assert_lt(_fight.body.pos.distance_to(rivet), 12.0, "and still closed in")


func test_a_swinging_blade_in_his_face_makes_him_hop_back() -> void:
	var rivet: Vector2 = _fight.body.pos + Vector2(-1.6, 0)
	for i: int in _t.hop_after:
		_see(rivet)
		_brain.seen.swinging = true
		_moves.brain_step(_fight, _brain)
	assert_eq(_moves.hop.count, 0, "the chain's first hit may land")
	_see(rivet)
	_brain.seen.swinging = true
	_moves.brain_step(_fight, _brain)
	assert_eq(_moves.hop.count, 1)
	for i: int in BossAttack.ticks(_t.hop_m / _t.hop_mps):
		_see(rivet)
		_brain.seen.swinging = true
		_moves.brain_step(_fight, _brain)
	var gap: float = _fight.body.pos.distance_to(rivet)
	assert_gt(gap, 1.6 + _t.hop_m * 0.6, "out of the blade's reach")
	assert_eq(_moves.hop.count, 1, "one hop per cooldown")
	assert_true(_fight.spec.attacks[&"lunge"].fits(gap), "where his lunge punishes the whiff")


func test_the_wall_kick_darts_to_a_car_and_lands_on_its_ring() -> void:
	var a: BossAttack = _fight.spec.attacks[&"wall_kick"]
	var car: Rect2 = _moves.solids()[0]
	_fight.body.pos = car.get_center() + Vector2(0, car.size.y * 0.5 + 3.0)
	var rivet: Vector2 = _fight.body.pos + Vector2(8, 4)
	_fight.begin(a, rivet)
	_fight.locked = true
	assert_ne(_moves.kick_at, Vector2.INF, "a car in reach")
	assert_false(car.has_point(_moves.kick_at), "the kick-off point is off its side")
	var nearest: float = INF
	for i: int in a.windup:
		@warning_ignore("return_value_discarded")
		_fight.step(i, rivet, 0.6)
		nearest = minf(nearest, _fight.body.pos.distance_to(_moves.kick_at))
	assert_lt(nearest, 0.5, "he touched the car")
	assert_eq(_fight.state, BossFight.State.ACTIVE)
	assert_lt(_fight.body.pos.distance_to(_fight.origin), 0.2, "and landed on the ring he drew")
	assert_eq(_moves.car_kicks, 1)


func test_no_car_in_reach_is_a_plain_leap() -> void:
	assert_eq(_moves.lot.car_point(Vector2(9000, 9000), 0.5, _t), Vector2.INF)


func test_the_burst_needs_a_line_of_sight() -> void:
	var a: BossAttack = _fight.spec.attacks[&"rivet_burst"]
	var rivet: Vector2 = _fight.body.pos + Vector2(-10, 0)
	_fight.body.facing = Vector2.LEFT  # a blow only starts with Rivet inside his face cone
	_fight.begin(a, rivet)
	_fight.state = BossFight.State.ACTIVE
	assert_true(_moves.active_step(_fight, rivet, 0.6))
	_brain.seen.los_blocked = true
	assert_false(_moves.active_step(_fight, rivet, 0.6), "cover stops the rivets")
	assert_eq(_moves.bursts_stopped, 1)


func test_heat_is_a_state_of_his_body() -> void:
	var heat: TorqueHeat = _moves.heat
	var melee_k: float = BossAttack.opt(_fight.spec.stance, "melee_k", 0.0)
	var shipped: Dictionary = BossSpec.shipped(&"torque").stance
	heat.add(2.0, 0)
	heat.step(_fight)
	assert_true(heat.hot())
	assert_eq(_moves.speed_k, _t.hot_speed_k, "faster")
	var hot_k: float = BossAttack.opt(_fight.spec.stance, "melee_k", 0.0)
	assert_almost_eq(hot_k, melee_k * _t.hot_stance_k, 0.001, "his stance drains faster")
	assert_eq(BossAttack.opt(shipped, "melee_k", 0.0), melee_k, "the shipped row is untouched")
	for i: int in _t.hot_ticks + 1:
		heat.step(_fight)
	assert_eq(heat.state, TorqueHeat.State.VENT)
	assert_eq(_fight.dazed, _t.vent_ticks, "he stands in his steam")
	for i: int in _t.vent_ticks + 1:
		heat.step(_fight)
	assert_eq(heat.state, TorqueHeat.State.COOL)
	assert_eq(heat.level, 0.0)
	assert_eq(_moves.speed_k, 1.0)
	assert_almost_eq(BossAttack.opt(_fight.spec.stance, "melee_k", 0.0), melee_k, 0.001)
	assert_eq(heat.overheats, 1)


func test_every_tell_heats_him_more_in_a_later_phase() -> void:
	var heat: TorqueHeat = _moves.heat
	heat.add(_t.heat_per_attack, 0)
	var cold: float = heat.level
	heat.level = 0.0
	heat.add(_t.heat_per_attack, 2)
	assert_gt(heat.level, cold)
	assert_lt(float(_t.vent_ticks) * SimClock.TICK_DT, 2.5, "the vent is shorter than the idle cap")


func test_a_roll_on_the_spot_ends_inside_the_spin() -> void:
	var a: BossAttack = _fight.spec.attacks[&"spin_kick"]
	var rivet: Vector2 = _fight.body.pos + Vector2(-1.5, 0)
	_fight.begin(a, rivet)
	_fight.state = BossFight.State.ACTIVE
	_fight.origin = _fight.body.pos
	_brain.seen.rolling = true
	assert_true(_moves.active_step(_fight, rivet, 0.6), "his script no longer holds a blow back")
	assert_eq(_fight.step(1, rivet, 0.6, false), 0.0, "the roll does not spend the blow")
	assert_eq(_fight.step(2, rivet, 0.6, true), a.damage, "still in the ring when it ends: struck")
	var roll: Dictionary = (
		DataTable.open("res://data/tables/rivet_motion.json", "gtai.rivet-motion/1").raw["roll"]
	)
	var iframes: float = roll["iframe_to"]
	assert_gt(a.active, int(iframes), "the ring outlasts a roll's i-frames")
	var roll_m: float = roll["roll_m"]
	assert_gt(roll_m, a.radius_m, "and a roll out of it clears it")


func test_the_spin_lands_beside_rivet_and_its_ring_still_holds_him() -> void:
	var a: BossAttack = _fight.spec.attacks[&"spin_kick"]
	var rivet: Vector2 = _fight.body.pos + Vector2(-4, 0)
	_fight.begin(a, rivet)
	assert_almost_eq(_fight.origin.distance_to(rivet), _t.spin_short_m, 0.01, "short of him")
	assert_true(BossZone.hits(a, _fight.origin, _fight.aim, rivet, 0.6), "the ring holds him")
	assert_lt(_t.spin_short_m + 0.6, a.radius_m, "well inside it")
