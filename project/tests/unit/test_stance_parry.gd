extends GutTest
## Weekend lab --stance: the timed parry, stance costs and finishers against real squad members.

const NEAR_M: float = 1.4

var arena: CombatArena
var guard: PlayerGuard
var map: GuardRouteMap
var table: StanceTable = StanceTable.shipped()


func before_each() -> void:
	var bus: EventBus = autofree(EventBus.new())
	arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(22).stream(&"combat"))
	arena.duel = Duel.make(true, false)
	var boxes: Array[Rect2] = []
	map = GuardRouteMap.new(Rect2(-20, -20, 40, 40), boxes, null, 0.45)
	arena.squad_ai = ArenaSquad.new(map)
	arena.rivet.facing = Vector2.RIGHT
	guard = PlayerGuard.new()
	arena.guard = guard
	DuelParry.arm(arena, guard)


func _foe(kind: StringName, at: Vector2 = Vector2.RIGHT * NEAR_M) -> Fighter:
	var f: Fighter = arena.squad_ai.spawn_member(arena, at, kind)
	f.pos = at
	return f


func _blow(f: Fighter, weapon: StringName) -> float:
	var before: float = arena.rivet.hp
	arena.damage(arena.rivet, 5.0, f.id, weapon, &"melee")
	return before - arena.rivet.hp


func _break(f: Fighter) -> void:
	assert_true(StanceBreak.take(arena, f, StanceBreak.row_of(f).size), "%s breaks" % f.archetype)


func _swing(m: PlayerMelee, facing: Vector2) -> void:
	m.combo.press()
	for i: int in m.combo.current().length():
		arena.tick += 1
		arena.rivet.pos += m.step(arena, false, facing)


func test_every_squad_archetype_has_a_row_and_the_table_reads_clean() -> void:
	assert_eq(table.errors, [] as Array[String])
	for id: StringName in table.foes:
		assert_not_null(arena.squad_ai.pit.roster.archetype(id), "%s is an enemies.json row" % id)
	for id: StringName in table.unparryable:
		assert_true(EnemyRounds.is_melee(id), "%s is a melee weapon" % id)


func test_a_fresh_guard_parries_and_a_held_one_only_blocks() -> void:
	var thug: Fighter = _foe(&"robot_thug")
	guard.step(true, true)
	assert_eq(_blow(thug, &"claw"), 0.0)
	assert_eq(guard.melee_blocks, 0, "a parry costs no guard meter")
	assert_eq(guard.meter(), 1.0)
	var size: float = StanceBreak.row_of(thug).size
	assert_almost_eq(arena.duel.stance.share(thug.id), 1.0 - table.parry_cost / size, 0.0001)
	for i: int in table.window_ticks:
		guard.step(true, true)
	assert_false(DuelParry.window_open(arena, thug.pos))
	assert_eq(_blow(thug, &"claw"), 0.0)
	assert_eq(guard.melee_blocks, 1, "today's guard")


func test_the_window_lasts_its_ticks_and_mashing_opens_no_second_one() -> void:
	var at: Vector2 = Vector2.RIGHT
	var open: int = 0
	for i: int in table.window_ticks * 2:
		guard.step(true, true)
		open += int(DuelParry.window_open(arena, at))
	assert_eq(open, table.window_ticks)
	for tap: int in 12:
		for i: int in table.rearm_ticks - 1:
			guard.step(false, true)
		guard.step(true, true)
		assert_false(DuelParry.window_open(arena, at), "tap %d" % tap)
	for i: int in table.rearm_ticks:
		guard.step(false, true)
	guard.step(true, true)
	assert_true(DuelParry.window_open(arena, at))


func test_a_landed_parry_readies_the_next_raise() -> void:
	var a: Fighter = _foe(&"robot_thug")
	guard.step(true, true)
	assert_eq(_blow(a, &"claw"), 0.0)
	guard.step(false, true)
	guard.step(true, true)
	assert_true(DuelParry.window_open(arena, a.pos))


func test_unparryable_blows_and_blows_from_behind_are_not_parried() -> void:
	guard.step(true, true)
	var shield: Fighter = _foe(&"shield_robot")
	assert_false(DuelParry.takes(arena, shield.id, &"shove"))
	var behind: Fighter = _foe(&"robot_thug", Vector2.LEFT * NEAR_M)
	assert_gt(_blow(behind, &"claw"), 0.0)


func test_a_parried_blow_does_not_shove_him() -> void:
	var cop: Fighter = _foe(&"patrol_cop")
	var e: EnemyAgent = arena.squad_ai.mind_for(cop).agent
	e.aim = Vector2.LEFT
	guard.step(true, true)
	var at: Vector2 = arena.rivet.pos
	FoeAttacks.strike_hit(e, arena, map, e.arch.alt_weapon, 2.0)
	assert_eq(arena.rivet.pos, at)
	assert_true(arena.duel.stance.broken(cop.id), "one parry breaks a human")


func test_a_broken_enemy_stands_still_until_the_break_ends() -> void:
	for kind: StringName in [&"robot_thug", &"war_machine"]:
		var f: Fighter = _foe(kind)
		_break(f)
		assert_gte(arena.squad_ai.mind_for(f).stun_until, StanceBreak.row_of(f).broken_ticks)
		assert_true(arena.areas.effect(f).holds())


func test_the_finisher_kills_from_out_of_claw_reach_and_rings_the_neighbours() -> void:
	var m: PlayerMelee = PlayerMelee.new()
	var thug: Fighter = _foe(&"robot_thug", Vector2.RIGHT * table.reach_m)
	var other: Fighter = _foe(&"robot_thug", thug.pos + Vector2.DOWN * (table.ring_m - 0.5))
	_break(thug)
	_swing(m, Vector2.RIGHT)
	assert_false(thug.alive())
	assert_true(other.alive())
	var want: float = 1.0 - table.ring_cost / StanceBreak.row_of(other).size
	assert_almost_eq(arena.duel.stance.share(other.id), want, 0.0001)
	assert_eq(arena.duel.stance.tally.finishers, 1)


func test_a_herd_of_people_falls_in_a_chain() -> void:
	var m: PlayerMelee = PlayerMelee.new()
	var herd: Array[Fighter] = []
	for i: int in 3:
		herd.append(_foe(&"riot_cop", Vector2(2.0, i - 1.0)))
	_break(herd[1])
	_swing(m, Vector2.RIGHT)
	assert_false(herd[1].alive())
	for f: Fighter in [herd[0], herd[2]]:
		@warning_ignore("return_value_discarded")
		StanceBreak.take(arena, f, StanceBreak.row_of(f).size - table.ring_cost)
		assert_true(arena.duel.stance.broken(f.id), "the ring did most of it")


func test_the_war_machine_survives_its_finisher_and_stands_up() -> void:
	var m: PlayerMelee = PlayerMelee.new()
	var war: Fighter = _foe(&"war_machine", Vector2.RIGHT * 2.0)
	_break(war)
	_swing(m, Vector2.RIGHT)
	assert_almost_eq(war.hp, war.max_hp * (1.0 - StanceBreak.row_of(war).finish_share), 0.001)
	assert_false(arena.duel.stance.broken(war.id))
	assert_lte(arena.squad_ai.mind_for(war).stun_until, arena.tick)


func test_a_swing_with_nobody_broken_is_todays_swing() -> void:
	var with_it: PlayerMelee = PlayerMelee.new()
	var thug: Fighter = _foe(&"robot_thug")
	_swing(with_it, Vector2.RIGHT)
	assert_eq(with_it.landed, 1)
	assert_eq(thug.hp, thug.max_hp - with_it.combo.table.hits[0].damage)
	assert_lt(arena.duel.stance.share(thug.id), 1.0)


func test_the_tell_names_the_blow_and_whether_a_parry_takes_it() -> void:
	for kind: StringName in [&"robot_thug", &"shield_robot"]:
		var f: Fighter = _foe(kind)
		@warning_ignore("return_value_discarded")
		arena.squad_ai.mind_for(f)
		assert_null(StanceTell.of(arena, f))
		f.swing_left = 5
		var tell: StanceTell = StanceTell.of(arena, f)
		assert_eq(tell.parryable, kind == &"robot_thug")
		assert_gte(tell.left, f.swing_left)


func test_heavy_weapons_cost_more_stance_than_small_rounds() -> void:
	assert_gt(table.cost(&"hand_cannon"), table.cost(&"pistol"))
	assert_gt(table.cost(&"pistol"), 0.0)
	assert_eq(table.cost(&"burn"), 0.0)


func test_with_the_flag_off_nothing_is_written_or_armed() -> void:
	arena.duel = null
	var g: PlayerGuard = PlayerGuard.new()
	DuelParry.arm(arena, g)
	assert_null(g.parry)
	assert_eq(DuelParry.blow_k(arena, &"claw"), 1.0)
	var m: PlayerMelee = PlayerMelee.new()
	_swing(m, Vector2.RIGHT)
	assert_null(m.finish)
