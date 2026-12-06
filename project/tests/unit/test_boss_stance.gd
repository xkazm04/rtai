extends GutTest
## --stance on a boss (BossStance): hits wear it down, a break cuts his attack and lays him open,
## it comes back larger, and a parryable blow into an open parry window costs Rivet nothing.

var _arena: CombatArena
var _fight: BossFight
var _stance: BossStance


func before_each() -> void:
	_arena = _make_arena()
	_arena.duel = Duel.make(true, false)
	_enter(&"servo")


func _make_arena() -> CombatArena:
	var bus: EventBus = autofree(EventBus.new())
	return CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(3).stream(&"combat"))


func _enter(boss: StringName) -> void:
	var spec: BossSpec = BossSpec.shipped(boss)
	_fight = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), Vector2(8, 0))
	_fight.start()
	_stance = BossStance.enrol(_arena, _fight)


func _num(key: String) -> float:
	return BossAttack.opt(_fight.spec.stance, key, 0.0)


## A gun hit of `hp` through the arena's signal, as CombatArena.damage emits it.
func _shoot(hp: float) -> void:
	_arena.damaged.emit(_fight.body, hp, &"gloria", Vector2.ZERO, 1.0)


func _tick(n: int = 1) -> void:
	for i: int in n:
		_arena.duel.stance.step()
		_stance.step(_arena, _fight)
		@warning_ignore("return_value_discarded")
		_fight.step(i, Vector2(-100, 0), 0.5)


func _windup(attack: StringName, s: BossFight.State) -> void:
	_fight.attack = _fight.spec.attacks[attack]
	_fight.state = s
	_fight.t = 1


func test_nothing_without_the_flag() -> void:
	assert_null(BossStance.enrol(_make_arena(), _fight))


func test_a_break_cuts_the_attack_and_hits_count_more() -> void:
	_windup(&"rotor_dash", BossFight.State.WINDUP)
	_shoot(_num("most") / _num("gun_k") + 1.0)
	_tick()
	assert_eq(_fight.state, BossFight.State.DOWN)
	assert_eq(_stance.breaks, 1)
	assert_almost_eq(_fight.hurt(4.0), 4.0 * _num("down_k"), 0.001)
	_tick(BossAttack.ticks(_num("down_s")))
	assert_ne(_fight.state, BossFight.State.DOWN, "up again")


func test_it_comes_back_larger() -> void:
	var one: float = _num("most") / _num("gun_k") + 1.0
	_shoot(one)
	_tick(BossAttack.ticks(_num("down_s")) + 3)
	_fight.state = BossFight.State.IDLE
	_shoot(one)
	_tick()
	assert_eq(_stance.breaks, 1, "the same hit no longer breaks him")
	_shoot(one)
	_tick()
	assert_eq(_stance.breaks, 2)


func test_a_break_bites_past_the_phase_line_but_never_skips_a_phase() -> void:
	assert_true(_fight.knock_down(60, 1.0))
	var line: float = _fight.spec.hp * _fight.spec.phases[1].hp_below
	@warning_ignore("return_value_discarded")
	_fight.hurt(_fight.spec.hp)
	assert_lt(_fight.body.hp, line)
	assert_gt(_fight.body.hp, _fight.spec.hp * _fight.spec.phases[2].hp_below)
	for i: int in 60:
		@warning_ignore("return_value_discarded")
		_fight.step(i, Vector2(-100, 0), 0.5)
	assert_eq(_fight.state, BossFight.State.TRANSITION, "the next phase begins as he gets up")


func test_a_parried_blow_costs_nothing_and_ends() -> void:
	_windup(&"rotor_dash", BossFight.State.ACTIVE)
	var hit: float = _fight.attack.damage
	assert_eq(_stance.meet(_arena, _fight, hit), hit, "no parry: the whole hit")
	_stance.window = func(_a: CombatArena, _from: Vector2) -> bool: return true
	var share: float = _stance.share()
	assert_eq(_stance.meet(_arena, _fight, hit), 0.0)
	assert_eq(_fight.state, BossFight.State.RECOVER)
	_tick()
	assert_lt(_stance.share(), share, "and it cost him stance")


func test_the_real_window_takes_the_dash() -> void:
	var g: PlayerGuard = PlayerGuard.new()
	_arena.guard = g
	DuelParry.arm(_arena, g)
	_arena.rivet.facing = _arena.rivet.pos.direction_to(_fight.body.pos)
	_windup(&"rotor_dash", BossFight.State.ACTIVE)
	var hit: float = _fight.attack.damage
	assert_eq(_stance.meet(_arena, _fight, hit), hit, "guard down")
	g.step(true, true)
	assert_eq(_stance.meet(_arena, _fight, hit), 0.0, "a fresh guard toward him")
	assert_eq(_arena.duel.stance.tally.parries, 1)


func test_a_body_the_arena_thought_dead_keeps_a_stance() -> void:
	_arena.duel.stance.forget(_fight.body.id)
	_tick()
	_shoot(_num("most") / _num("gun_k") + 1.0)
	_tick()
	assert_eq(_stance.breaks, 1)


func test_a_bomb_comes_through_a_parry() -> void:
	_stance.window = func(_a: CombatArena, _from: Vector2) -> bool: return true
	_windup(&"rotor_dash", BossFight.State.ACTIVE)
	_fight.late_hit = 7.0
	assert_eq(_stance.meet(_arena, _fight, _fight.attack.damage + 7.0), 7.0)


func test_the_marked_ones_must_be_dodged() -> void:
	_stance.window = func(_a: CombatArena, _from: Vector2) -> bool: return true
	for boss: StringName in [&"servo", &"king"]:
		_enter(boss)
		_stance.window = func(_a: CombatArena, _from: Vector2) -> bool: return true
		for a: BossAttack in _fight.spec.attacks.values():
			_windup(a.id, BossFight.State.ACTIVE)
			var left: float = _stance.meet(_arena, _fight, 10.0)
			assert_eq(left, 0.0 if a.parryable else 10.0, "%s %s" % [boss, a.id])


func test_the_saw_edge_stands_outside_the_zone() -> void:
	var box: PackedVector2Array = [
		Vector2.ZERO, Vector2(200, 0), Vector2(200, 100), Vector2(0, 100)
	]
	var saw: PackedVector2Array = BossTellEdge.saw(box)
	assert_gt(saw.size(), 20)
	for p: Vector2 in saw:
		assert_false(Rect2(1, 1, 198, 98).has_point(p))
