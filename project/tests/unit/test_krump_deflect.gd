extends GutTest
## The general bats a point-blank gun aside (KrumpDeflect, n38): Rivet's own fire path (GunHand)
## shooting into his front from close in meets the blade; the gun is knocked off line, his front is
## covered and Rivet is open for the riposte.

var _arena: CombatArena
var _fight: BossFight
var _moves: KrumpMoves
var _deflect: KrumpDeflect
var _table: KrumpTable = KrumpTable.shipped()


func before_each() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var reg: RngRegistry = RngRegistry.new(3)
	_arena = CombatArena.new(CombatTuning.shipped(), bus, reg.stream(&"combat"))
	_arena.gun = GunHand.make(WeaponTable.shipped(), &"gloria", reg.stream(&"gunplay"))
	var spec: BossSpec = BossSpec.shipped(&"krump")
	_fight = BossFight.new(spec, reg.stream(spec.rng), Vector2(2, 0))
	_fight.moves.bind(_fight, reg)
	_fight.brain = BossBrain.new(_fight, reg.stream(spec.rng))
	_fight.start(spec.phases.size() - 1)
	_moves = _fight.moves as KrumpMoves
	_deflect = _moves.fence.deflect
	_fight.body.pos = Vector2(2, 0)
	_fight.body.facing = Vector2.LEFT
	_arena.rivet.pos = Vector2.ZERO


## Rivet pulls the trigger at the general: the player's own gun makes the round.
func _fire() -> Shot:
	var out: Array[Shot] = _arena.gun.pull(_arena.rivet, _fight.body.pos)
	assert_eq(out.size(), 1, "the gun fires")
	_arena.shots.append_array(out)
	_arena.gun.settle()
	_arena.gun.settle()  # the release: a semi gun fires again on the next press
	return out[0]


func _cfg(key: String) -> float:
	return BossAttack.opt(BossAttack.opt_object(_table.fence, "deflect"), key, -1.0)


func test_on_only_on_foot_under_the_brain() -> void:
	assert_true(_deflect.on())
	var suit: BossFight = BossFight.new(_fight.spec, RngRegistry.new(3).stream(&"t"), Vector2.ZERO)
	suit.start(0)
	assert_false((suit.moves as KrumpMoves).fence.deflect.on())


func test_a_point_blank_round_meets_his_blade() -> void:
	var s: Shot = _fire()
	s.pos = _fight.body.pos + Vector2.LEFT * (_fight.body.radius_m + 0.2)  # one tick short
	assert_true(_deflect.step(_arena, _fight, _moves.fence, false))
	assert_false(s.from_rivet, "the round is knocked away")
	assert_eq(s.damage, 0.0)
	var jam: int = BossAttack.ticks(_cfg("jam_s"))
	assert_gte(_arena.gun.trigger.cooldown, jam, "the gun is off line")
	assert_eq(_arena.gun.pull(_arena.rivet, _fight.body.pos).size(), 0, "no shot while jammed")
	assert_true(_moves.fence.covered(), "his blade covers his front")
	assert_eq(_fight.brain.seen.opening, KrumpDeflect.OPENING, "Rivet is open: the riposte")


func test_once_per_cooldown() -> void:
	var s: Shot = _fire()
	s.pos = _fight.body.pos + Vector2.LEFT * (_fight.body.radius_m + 0.2)
	assert_true(_deflect.step(_arena, _fight, _moves.fence, false))
	var t: Shot = Shot.new()
	t.origin = Vector2.ZERO
	t.pos = s.pos
	t.vel = Vector2.RIGHT * 40.0
	_arena.shots.append(t)
	assert_false(
		_deflect.step(_arena, _fight, _moves.fence, false), "cd_s: the next one is his to take"
	)
	assert_eq(_deflect.count, 1)


func test_a_round_from_range_or_at_his_back_is_not_his() -> void:
	_arena.rivet.pos = Vector2(-6, 0)  # beyond reach_m
	var s: Shot = _fire()
	s.pos = _fight.body.pos + Vector2.LEFT * (_fight.body.radius_m + 0.2)
	assert_false(
		_deflect.step(_arena, _fight, _moves.fence, false), "a shooter at range is not batted"
	)
	_arena.shots.clear()
	_arena.rivet.pos = Vector2(4, 0)  # close, but at his back
	_arena.gun.trigger.cooldown = 0
	_arena.gun.trigger.reload_left = 0
	var b: Shot = _fire()
	b.pos = _fight.body.pos + Vector2.RIGHT * (_fight.body.radius_m + 0.2)
	assert_false(_deflect.step(_arena, _fight, _moves.fence, false), "his back is open")


func test_a_shot_fired_point_blank_is_answered_though_it_landed() -> void:
	_arena.rivet.pos = Vector2(0.4, 0)  # 1.6 m in front of him
	assert_true(_deflect.step(_arena, _fight, _moves.fence, true), "the stage counted a shot")
	assert_true(_moves.fence.covered())
	_arena.rivet.pos = Vector2(4, 0)
	assert_false(_deflect.step(_arena, _fight, _moves.fence, true), "cd_s")


func test_a_shot_fired_from_his_back_or_range_is_not() -> void:
	_arena.rivet.pos = Vector2(-4, 0)
	assert_false(_deflect.step(_arena, _fight, _moves.fence, true), "beyond reach_m")
	_arena.rivet.pos = Vector2(3.5, 0)
	assert_false(_deflect.step(_arena, _fight, _moves.fence, true), "at his back")


func test_not_in_the_middle_of_his_own_blow() -> void:
	var s: Shot = _fire()
	s.pos = _fight.body.pos + Vector2.LEFT * (_fight.body.radius_m + 0.2)
	_fight.begin(_fight.spec.attacks[&"sabre_cut"], _arena.rivet.pos)
	assert_false(_deflect.step(_arena, _fight, _moves.fence, false))
