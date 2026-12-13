extends GutTest
## n39 rivet (--rivet-feel): a perfectly parried street blow or round opens its attacker
## (PerfectStreet); a held, mashed or late guard, a far attacker and the flag off pay nothing.

var arena: CombatArena
var guard: PlayerGuard
var foe: Fighter


func before_each() -> void:
	LaunchArgs.parse(["--rivet-feel=on"])
	var bus: EventBus = autofree(EventBus.new())
	arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(22).stream(&"combat"))
	guard = PlayerGuard.new()
	arena.guard = guard
	DeflectRule.of(arena).pass_ratio_k = 0.0
	arena.rivet.facing = Vector2.RIGHT
	foe = arena.spawn_guard(Vector2.RIGHT * 1.2)
	foe.swing_left = 5
	foe.burst_left = 3


func after_each() -> void:
	LaunchArgs.parse()


func _round_from(at: Vector2) -> void:
	foe.pos = at
	var s: Shot = Shot.new()
	s.from_rivet = false
	s.pos = arena.rivet.pos + Vector2.RIGHT
	s.vel = Vector2.LEFT * 120.0
	s.weapon = &"pistol"
	s.shooter_id = foe.id
	s.damage = 3.0
	arena.shots.append(s)
	ArenaProjectiles.step_shots(arena)


func _held() -> int:
	var fx: FighterFx = PlayerShock.areas_of(arena).effect(foe)
	return fx.stun_ticks if fx != null else 0


func test_a_blow_met_by_a_fresh_guard_opens_the_attacker() -> void:
	guard.step(true, true)
	var hp: float = arena.rivet.hp
	arena.damage(arena.rivet, 10.0, foe.id, &"baton", &"melee")
	assert_eq(arena.rivet.hp, hp, "blocked")
	assert_eq(_held(), Perfect.row().street_stagger_ticks, "long enough for one heavy strike")
	assert_eq(foe.swing_left, 0, "his swing ends")
	assert_eq(foe.burst_left, 0)
	assert_eq(guard.perfect.paid, 1)
	assert_eq(guard.perfect.foe_id, foe.id)


func test_a_round_met_by_a_fresh_guard_opens_the_shooter() -> void:
	guard.step(true, true)
	_round_from(Vector2.RIGHT * 9.0)
	assert_eq(guard.deflects, 1)
	assert_eq(_held(), Perfect.row().street_stagger_ticks)


func test_a_held_guard_only_blocks() -> void:
	for i: int in Perfect.row().parry_ticks + 1:
		guard.step(true, true)
	arena.damage(arena.rivet, 10.0, foe.id, &"baton", &"melee")
	assert_eq(guard.melee_blocks, 1)
	assert_eq(_held(), 0)
	assert_eq(guard.perfect.paid, 0)


func test_a_mashed_guard_never_pays() -> void:
	for i: int in Perfect.row().parry_ticks + 1:  # the fight's first raise is fresh: spent here
		guard.step(true, true)
	for i: int in 200:
		guard.step(i % 4 < 2, true)
		if guard.up():
			arena.damage(arena.rivet, 1.0, foe.id, &"baton", &"melee")
	assert_gt(guard.melee_blocks, 3, "it did block, until the meter went")
	assert_eq(guard.perfect.paid, 0)
	assert_eq(_held(), 0)


func test_one_raise_opens_one_attacker_per_tick_and_no_more() -> void:
	guard.step(true, true)
	arena.damage(arena.rivet, 10.0, foe.id, &"baton", &"melee")
	guard.step(true, true)
	var other: Fighter = arena.spawn_guard(Vector2.RIGHT * 1.4)
	arena.damage(arena.rivet, 10.0, other.id, &"baton", &"melee")
	assert_eq(guard.perfect.paid, 1, "the second blow met a spent raise")


func test_a_shooter_out_of_reach_is_not_opened() -> void:
	guard.step(true, true)
	_round_from(Vector2.RIGHT * (Perfect.row().street_reach_m + 2.0))
	assert_eq(guard.deflects, 1)
	assert_eq(guard.perfect.landed, 1, "still a perfect parry (the souls and the views see it)")
	assert_eq(_held(), 0)


func test_a_boss_and_his_adds_pay_nothing_here() -> void:
	foe.brain_owned = true
	guard.step(true, true)
	arena.damage(arena.rivet, 10.0, foe.id, &"baton", &"melee")
	assert_eq(_held(), 0)


func test_flag_off_and_draw_only_pay_nothing_and_hash_nothing() -> void:
	for flags: Array in [[], ["--rivet-feel=draw"]]:
		LaunchArgs.parse(PackedStringArray(flags))
		var g: PlayerGuard = PlayerGuard.new()
		arena.guard = g
		g.step(true, true)
		var before: StreamPeerBuffer = StreamPeerBuffer.new()
		g.write_state(before)
		arena.damage(arena.rivet, 10.0, foe.id, &"baton", &"melee")
		assert_eq(g.melee_blocks, 1)
		assert_eq(g.perfect.landed, 1, "counted for the views")
		assert_eq(_held(), 0, "but nobody is opened")
		var after: StreamPeerBuffer = StreamPeerBuffer.new()
		g.write_state(after)
		assert_eq(after.get_size(), before.get_size(), "and the tape hashes as before")


func test_with_the_stance_on_a_perfect_parry_breaks_him_outright() -> void:
	arena.duel = Duel.make(true, false)
	DuelParry.arm(arena, guard)
	foe.archetype = &"riot_cop"
	guard.step(true, true)
	arena.damage(arena.rivet, 10.0, foe.id, &"baton", &"melee")
	assert_true(arena.duel.stance.broken(foe.id), "the finisher is on")
	assert_eq(guard.perfect.paid, 1)


func test_a_boss_in_the_arena_is_a_duel_only_under_the_flag() -> void:
	assert_false(PerfectStreet.duelling(arena), "a street enemy is no duel")
	foe.kind = Fighter.Kind.BOSS
	assert_true(PerfectStreet.duelling(arena))
	foe.hp = 0.0
	assert_false(PerfectStreet.duelling(arena), "a dead boss neither")
	foe.hp = 10.0
	LaunchArgs.parse([])
	assert_false(PerfectStreet.duelling(arena), "flag off: the souls answer as they did")
