extends GutTest
## Krump's medal shield (KrumpShield): Rivet's rounds that meet it come back at him; his back,
## his recoveries and the last stand are open.

var _arena: CombatArena
var _fight: BossFight
var _shield: KrumpShield
var _table: KrumpTable = KrumpTable.shipped()


func before_each() -> void:
	var bus: EventBus = autofree(EventBus.new())
	_arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(3).stream(&"combat"))
	var spec: BossSpec = BossSpec.shipped(&"krump")
	_fight = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), Vector2(10, 0))
	_fight.start()
	_fight.body.facing = Vector2.LEFT
	_arena.rivet.pos = Vector2.ZERO
	_shield = (_fight.moves as KrumpMoves).shield


## A round of Rivet's one tick short of the shield, flying along `dir` from `from`.
func _round(from: Vector2, dir: Vector2) -> Shot:
	var s: Shot = Shot.new()
	s.pos = from
	s.vel = dir * 40.0
	s.from_rivet = true
	s.weapon = &"gloria"
	s.damage = 3.0
	_arena.shots.append(s)
	return s


func _edge() -> Vector2:
	var r: float = _fight.body.radius_m + _table.shield_reach_m
	return _fight.body.pos + Vector2.LEFT * (r + 0.2)


func test_a_round_at_his_front_comes_back_at_rivet() -> void:
	var s: Shot = _round(_edge(), Vector2.RIGHT)
	assert_eq(_shield.step(_arena, _fight, false, Vector2.ZERO), 1)
	assert_false(s.from_rivet)
	assert_eq(s.weapon, KrumpShield.ROUND)
	assert_eq(s.damage, _table.shield_damage)
	assert_eq(s.shooter_id, _fight.body.id)
	assert_almost_eq(s.vel.length(), _table.shield_mps, 0.001)
	assert_gt(s.vel.normalized().dot((_arena.rivet.pos - s.pos).normalized()), 0.999)
	assert_eq(_shield.reflected, 1)
	assert_eq(_shield.step(_arena, _fight, false, Vector2.ZERO), 0, "his own round is left alone")


func test_the_return_leads_a_moving_rivet() -> void:
	var s: Shot = _round(_edge(), Vector2.RIGHT)
	var vel: Vector2 = Vector2(0, 6)
	assert_eq(_shield.step(_arena, _fight, false, vel), 1)
	var flight: float = s.pos.distance_to(_arena.rivet.pos) / _table.shield_mps
	var ahead: Vector2 = _arena.rivet.pos + vel * flight * _table.shield_lead_k
	assert_gt(s.vel.normalized().dot((ahead - s.pos).normalized()), 0.999)


func test_his_back_is_open() -> void:
	var r: float = _fight.body.radius_m + _table.shield_reach_m
	var s: Shot = _round(_fight.body.pos + Vector2.RIGHT * (r + 0.2), Vector2.LEFT)
	assert_eq(_shield.step(_arena, _fight, false, Vector2.ZERO), 0)
	assert_true(s.from_rivet)


func test_a_round_that_misses_him_is_not_turned() -> void:
	var s: Shot = _round(_edge() + Vector2(0, 6), Vector2.RIGHT)
	assert_eq(_shield.step(_arena, _fight, false, Vector2.ZERO), 0)
	assert_true(s.from_rivet)


func test_the_shield_drops_in_a_recovery_a_break_and_the_last_stand() -> void:
	assert_true(KrumpShield.up(_fight, false))
	for state: BossFight.State in [BossFight.State.RECOVER, BossFight.State.DOWN]:
		_fight.state = state
		var s: Shot = _round(_edge(), Vector2.RIGHT)
		assert_eq(_shield.step(_arena, _fight, false, Vector2.ZERO), 0)
		assert_true(s.from_rivet)
		_arena.shots.clear()
	_fight.state = BossFight.State.WINDUP
	assert_true(KrumpShield.up(_fight, false), "a tell keeps it up")
	assert_false(KrumpShield.up(_fight, true), "the general has no shield")


func test_a_round_the_guard_sent_back_goes_through() -> void:
	var s: Shot = _round(_edge(), Vector2.RIGHT)
	s.weapon = KrumpShield.ROUND
	assert_eq(_shield.step(_arena, _fight, false, Vector2.ZERO), 0)
	assert_true(s.from_rivet)


func test_the_hook_does_nothing_without_krump() -> void:
	var hook: KrumpHook = KrumpHook.new()
	assert_eq(hook.telemetry(), {})


func test_it_sends_back_one_round_per_beat_and_the_rest_ring_off() -> void:
	_fight.brain = BossBrain.new(_fight, RngRegistry.new(3).stream(&"t"))  # n37: the duel only
	assert_eq(_table.shield_every, 48, "return_every_s 0.8")
	var first: Shot = _round(_edge(), Vector2.RIGHT)
	var second: Shot = _round(_edge() + Vector2(0, 0.3), Vector2.RIGHT)
	assert_eq(_shield.step(_arena, _fight, false, Vector2.ZERO), 1)
	assert_eq(first.damage, _table.shield_damage)
	assert_eq(second.damage, 0.0, "it rang off the medal")
	assert_true(second.left_m <= 0.0, "and is gone")
	assert_false(second.from_rivet, "it never reaches him")
	assert_eq(_shield.swallowed, 1)
	assert_eq(_shield.reflected, 1)


func test_without_the_brain_every_round_comes_back() -> void:
	@warning_ignore("return_value_discarded")
	_round(_edge(), Vector2.RIGHT)
	@warning_ignore("return_value_discarded")
	_round(_edge() + Vector2(0, 0.3), Vector2.RIGHT)
	assert_eq(_shield.step(_arena, _fight, false, Vector2.ZERO), 2, "the base fight")
	assert_eq(_shield.swallowed, 0)
