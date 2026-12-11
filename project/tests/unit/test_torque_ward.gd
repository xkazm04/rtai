extends GutTest
## Torque's forearms against a gun (TorqueWard, torque.json `ward`): standing ready and facing
## Rivet he takes ward.k of a round; committed, open, flanked or facing a blade he takes it all.

var _t: TorqueTuning = TorqueTuning.shipped()
var _fight: BossFight
var _ward: TorqueWard
var _read: BossRead


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	_fight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2.ZERO)
	_fight.start()
	_fight.body.facing = Vector2.RIGHT
	_ward = TorqueWard.new(_t)
	_read = BossRead.new()
	_read.rel = Vector2(4.0, 0.0)
	_read.dist = 4.0


func test_ready_and_facing_he_turns_a_round() -> void:
	_ward.step(_fight, _read, false)
	assert_true(_ward.up)
	assert_eq(_fight.body.damage_k, _t.ward_k)
	assert_eq(_t.ward_k, 0.35)


func test_a_blade_a_flank_or_an_open_state_lowers_the_ward() -> void:
	_read.swinging = true
	_ward.step(_fight, _read, false)
	assert_eq(_fight.body.damage_k, 1.0, "a blade is never warded")
	_read.swinging = false
	_read.winding = true
	_ward.step(_fight, _read, false)
	assert_eq(_fight.body.damage_k, 1.0, "nor its wind-up")
	_read.winding = false
	_read.rel = Vector2(4.0, 0.0).rotated(deg_to_rad(_t.ward_deg + 5.0))
	_ward.step(_fight, _read, false)
	assert_eq(_fight.body.damage_k, 1.0, "outside the front cone")
	_read.rel = Vector2(4.0, 0.0).rotated(deg_to_rad(_t.ward_deg - 5.0))
	_ward.step(_fight, _read, false)
	assert_eq(_fight.body.damage_k, _t.ward_k, "inside it")
	_ward.step(_fight, _read, true)
	assert_eq(_fight.body.damage_k, 1.0, "rebuffed, hopping or venting")


func test_committed_to_a_blow_or_dazed_he_takes_it_all() -> void:
	_fight.begin(_fight.spec.attacks[&"jab"], Vector2(2.0, 0.0))
	_ward.step(_fight, _read, false)
	assert_eq(_fight.body.damage_k, 1.0, "in a tell")
	_fight.state = BossFight.State.IDLE
	_fight.dazed = 10
	_ward.step(_fight, _read, false)
	assert_eq(_fight.body.damage_k, 1.0, "dazed")


func test_a_round_that_lands_on_the_ward_is_counted_once() -> void:
	_ward.step(_fight, _read, false)
	_fight.body.hurt_tick = 40
	_ward.step(_fight, _read, false)
	_ward.step(_fight, _read, false)
	assert_eq(_ward.turned, 1)
	assert_eq(_ward.turn_tick, 40)
	_read.swinging = true
	_ward.step(_fight, _read, false)
	_fight.body.hurt_tick = 50
	_ward.step(_fight, _read, false)
	assert_eq(_ward.turned, 1, "a hit while the ward is down is not a turned round")


func test_through_the_vent_every_hit_is_cashed_in() -> void:
	_ward.step(_fight, _read, false, true)
	assert_false(_ward.up, "no ward in his own steam")
	assert_eq(_fight.body.damage_k, _t.vent_k)
	assert_eq(_t.vent_k, 1.5)
	_ward.step(_fight, _read, false, false)
	assert_eq(_fight.body.damage_k, _t.ward_k, "the vent over: the forearms are up again")
