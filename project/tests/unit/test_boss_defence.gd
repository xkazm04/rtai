extends GutTest

var _arena: CombatArena
var _fight: BossFight
var _stance: BossStance
var _d: BossDefence
var _guard: PlayerGuard
var _tick: int = 0


func before_each() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var rng: RngRegistry = RngRegistry.new(3)
	_arena = CombatArena.new(CombatTuning.shipped(), bus, rng.stream(&"combat"))
	var spec: BossSpec = BossSpec.shipped(&"king")
	_fight = BossFight.new(spec, rng.stream(spec.rng), Vector2(2, 0))
	_fight.start()
	_fight.moves = BossMoves.new()
	_fight.brain = BossBrain.new(_fight, rng.stream(&"brain"))
	_arena.rivet.pos = Vector2.ZERO
	_arena.rivet.facing = Vector2.RIGHT
	_guard = PlayerGuard.new()
	_arena.guard = _guard
	LaunchArgs.parse(PackedStringArray(["--boss-brain=on", "--defence-pays=on"]))
	_stance = BossStance.enrol(_arena, _fight)
	LaunchArgs.parse()
	_d = _stance.defence
	DuelParry.arm(_arena, _guard)
	_fight.attack = BossAttack.new()
	_fight.attack.parryable = true
	_fight.attack.shape = BossAttack.Shape.CIRCLE
	_fight.attack.radius_m = 4.0
	_fight.attack.damage = 10.0
	_fight.state = BossFight.State.ACTIVE
	_tick = 0


func _step() -> void:
	_tick += 1
	_stance.step(_arena, _fight)
	@warning_ignore("return_value_discarded")
	_fight.step(_tick, Vector2.ZERO, 0.5)


func test_fourth_guard_tick_earns_one_finisher_even_at_the_last_moment() -> void:
	for i: int in 4:
		_guard.step(true, true)
	assert_eq(_stance.meet(_arena, _fight, 10.0), 0.0)
	assert_eq(_d.perfect_parries, 1)
	_step()
	_step()
	assert_eq(_fight.state, BossFight.State.DOWN)
	assert_eq(_fight.down_ticks, 66)
	var finish: BossFinish = _fight.brain.finish
	var melee: PlayerMelee = PlayerMelee.new()
	finish.step(_arena, _fight, melee)
	assert_false(finish.active())
	_fight.t = 65
	melee.combo.starts += 1
	finish.step(_arena, _fight, melee)
	assert_true(finish.active())
	var hp: float = _fight.body.hp
	for i: int in _fight.brain.table.finish_hit:
		_step()
		finish.step(_arena, _fight, melee)
	assert_eq(_fight.body.hp, hp - 12.0)
	assert_eq(_d.ripostes, 1)
	assert_false(_d.riposte)


func test_fifth_tick_still_parries_but_gets_only_normal_recovery() -> void:
	for i: int in 5:
		_guard.step(true, true)
	assert_eq(_stance.meet(_arena, _fight, 10.0), 0.0)
	_step()
	_step()
	assert_eq(_fight.state, BossFight.State.RECOVER)
	assert_eq(_d.perfect_parries, 0)
	assert_lt(_stance.share(), 1.0)


func test_unarmed_guard_and_add_cannot_drop_main_boss() -> void:
	_guard.step(true, true)
	_guard.step(false, true)
	_guard.step(true, true)
	assert_eq(_stance.meet(_arena, _fight, 10.0), 10.0)
	assert_false(Perfect.parry(_guard.perfect))  # n39: Perfect is the one definition
	_guard.parry.landed()
	_guard.step(false, true)
	_guard.step(true, true)
	var add: BossFight = BossFight.new(_fight.spec, RngRegistry.new(4).stream(&"a"), Vector2.ONE)
	add.attack = _fight.attack
	assert_eq(_stance.meet(_arena, add, 10.0), 0.0)
	assert_eq(_d.perfect_parries, 0)


func _roll(tick: int) -> void:
	var actions: PlayerActions = PlayerActions.shipped()
	var motion: PlayerMotion = PlayerMotion.new()
	var c: PlayerCommand = PlayerCommand.new()
	c.pressed = 1 << actions.bit(&"roll")
	c.move = Vector2.RIGHT
	for i: int in tick + 1:
		@warning_ignore("return_value_discarded")
		motion.step(c, 5.0, actions)
		c.pressed = 0
	_d.watch(motion)
	assert_true(motion.invulnerable())


func test_roll_six_cuts_the_blow_only_on_real_contact() -> void:
	_roll(6)
	assert_eq(BossBlow.step(_fight, Vector2(20, 0), 0.5, false), 0.0)
	assert_eq(_d.perfect_dodges, 0)
	assert_eq(BossBlow.step(_fight, Vector2.ZERO, 0.5, false), 0.0)
	_step()
	assert_eq(_d.perfect_dodges, 1)
	assert_eq(_fight.state, BossFight.State.DOWN)
	assert_true(_d.riposte)


func test_roll_seven_and_non_roll_safety_leave_the_attack_live() -> void:
	_roll(7)
	assert_eq(BossBlow.step(_fight, Vector2.ZERO, 0.5, false), 0.0)
	assert_eq(_d.perfect_dodges, 0)
	_fight.was_met = false
	_d.watch(PlayerMotion.new())
	assert_eq(BossBlow.step(_fight, Vector2.ZERO, 0.5, false), 0.0)
	assert_eq(_d.perfect_dodges, 0)
	assert_eq(BossBlow.step(_fight, Vector2.ZERO, 0.5, true), 10.0)


func test_brace_counts_contact_ticks_and_refuses_damage_push_and_stun() -> void:
	for i: int in 3:
		_d.contact()
		_d.contact()
		_step()
	assert_eq(_d.braces, 1)
	assert_almost_eq(_stance.share(), 1.0 - 0.6 / 30.0, 0.00001)
	var hp: float = _fight.body.hp
	_arena.damage(_fight.body, 20.0, _arena.rivet.id, &"gloria")
	var combo: MeleeCombo = MeleeCombo.new(MeleeTable.shipped())
	combo.press()
	var contact: MeleeContact = MeleeContact.new()
	var normal: MeleeLethal.Contact = MeleeLethal.Contact.NORMAL
	assert_false(contact.land(_arena, _fight.body, combo, Vector2.RIGHT, normal))
	assert_eq(_fight.body.hp, hp)
	_fight.state = BossFight.State.WINDUP
	assert_false(_fight.daze(24))
	assert_eq(_fight.state, BossFight.State.WINDUP)
	_step()
	assert_eq(_d.deflections, 1)
	assert_almost_eq(_stance.share(), 1.0 - 0.8 / 30.0, 0.00001)
	_guard.step(true, true)
	assert_true(_d.parried(_fight, _guard.parry))
	assert_false(_d.braced)


func test_a_block_that_holds_buys_access_but_no_riposte() -> void:
	_d.braced = true
	_guard.step(true, true)
	_fight.attack.blockable = true
	assert_lt(BossGuard.meet(_arena, _fight, _fight.attack, 10.0), 10.0)
	assert_false(_d.braced)
	assert_false(_d.riposte)
	_d.braced = true
	_fight.attack.guard_drain = 1000.0
	assert_lt(BossGuard.meet(_arena, _fight, _fight.attack, 10.0), 10.0)
	assert_true(_guard.broken())
	assert_true(_d.braced)


func test_a_turn_after_a_clean_miss_or_73_quiet_ticks_drops_armour() -> void:
	_fight.state = BossFight.State.WINDUP
	_fight.attack.windup = 200
	for i: int in 3:
		_d.contact()
		_step()
	for i: int in 71:
		_step()
	_fight.state = BossFight.State.RECOVER
	_fight.t = 0
	_arena.rivet.facing = Vector2.LEFT
	assert_eq(_d.step(_arena, _fight), 0.0)
	assert_true(_d.braced)
	_arena.rivet.facing = Vector2.RIGHT
	assert_eq(_d.step(_arena, _fight), 0.0)
	assert_false(_d.braced)
	_d.braced = true
	_arena.rivet.pos = Vector2(30, 0)
	_step()
	assert_true(_d.braced)
	_step()
	assert_false(_d.braced)
