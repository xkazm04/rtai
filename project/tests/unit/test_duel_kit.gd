extends GutTest
## --duel-kit: the blades' three-hit chains (the tables' `duel` blocks), the recovery cut and the
## step-in. Every number is read from the live tables.

const BLADES: Array[StringName] = [&"claw", &"katana", &"plasma_sword", &"electro_baton"]

var arena: CombatArena


func before_each() -> void:
	DuelKit.on = true
	var bus: EventBus = autofree(EventBus.new())
	arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(22).stream(&"combat"))
	var boxes: Array[Rect2] = []
	arena.squad_ai = ArenaSquad.new(GuardRouteMap.new(Rect2(-20, -20, 40, 40), boxes, null, 0.45))
	arena.rivet.facing = Vector2.RIGHT


func after_each() -> void:
	DuelKit.on = false


func _table(id: StringName) -> MeleeTable:
	return MeleeTable.shipped() if id == MeleeTable.CLAW else MeleeTable.weapon(id)


func _single(id: StringName) -> MeleeTable:
	DuelKit.on = false
	var t: MeleeTable = _table(id)
	DuelKit.on = true
	return t


## Ticks one held chain takes: each hit but the last is cut at its cancel tick.
func _cycle(t: MeleeTable) -> int:
	var ticks: int = t.hits[-1].length()
	for i: int in t.hits.size() - 1:
		ticks += t.hits[i].windup + t.hits[i].active + t.cancel_ticks
	return ticks


func _foe(at: Vector2) -> Fighter:
	var f: Fighter = arena.squad_ai.spawn_member(arena, at, &"war_machine")
	f.pos = at
	return f


## Plays one hit from a press; returns how far Rivet moved (m).
func _swing(m: PlayerMelee, facing: Vector2) -> float:
	var from: Vector2 = arena.rivet.pos
	m.combo.press()
	for i: int in m.combo.current().length():
		arena.tick += 1
		arena.rivet.pos += m.step(arena, false, facing)
	return arena.rivet.pos.distance_to(from)


func test_off_is_the_single_swing() -> void:
	for id: StringName in BLADES:
		var t: MeleeTable = _single(id)
		assert_true(t.single_swing, "%s" % id)
		assert_false(t.duel)
		assert_eq(t.hits.size(), 1)
		assert_null(PlayerMelee.new(t).step_in)


func test_blades_chain_three_faster_hits_and_the_last_is_the_heavy_one() -> void:
	for id: StringName in BLADES:
		var t: MeleeTable = _table(id)
		var swing: MeleeHit = _single(id).hits[0]
		assert_true(t.ok(), str(t.errors))
		assert_true(t.duel and not t.single_swing, "%s runs its duel block" % id)
		assert_eq(t.hits.size(), 3)
		var dealt: float = 0.0
		for h: MeleeHit in t.hits:
			assert_lt(h.length(), swing.length(), "%s is faster than %s" % [h.id, swing.id])
			dealt += h.damage
		for i: int in 2:
			assert_lte(t.hits[i].windup, swing.windup, "%s is out no later" % t.hits[i].id)
		assert_gt(t.hits[2].damage, t.hits[0].damage, "%s: the last hit is the heavy one" % id)
		var dps: float = dealt * 60.0 / float(_cycle(t))
		var before: float = swing.damage * 60.0 / float(swing.length())
		gut.p(
			"%s: %.2f dps held chain (%d ticks), single swing %.2f" % [id, dps, _cycle(t), before]
		)
		assert_gt(dps, before * 1.75, "%s is worth closing in for" % id)


func test_the_chainsaw_keeps_its_drive() -> void:
	var t: MeleeTable = _table(&"chainsaw")
	assert_true(t.single_swing)
	assert_false(t.duel)


func test_a_held_attack_keeps_chaining() -> void:
	for id: StringName in BLADES:
		var t: MeleeTable = _table(id)
		var c: MeleeCombo = MeleeCombo.new(t)
		var order: Array[int] = []
		var seen: int = 0
		for tick: int in _cycle(t) * 2:
			c.press()
			c.step()
			if c.starts != seen:
				seen = c.starts
				order.append(c.hit_index)
		assert_eq(order, [1, 2, 3, 1, 2, 3] as Array[int], "%s: two chains in two cycles" % id)


func test_a_press_inside_the_window_goes_on_and_a_late_one_restarts() -> void:
	var t: MeleeTable = _table(MeleeTable.CLAW)
	for wait: int in [t.combo_window_ticks, t.combo_window_ticks + 1]:
		var c: MeleeCombo = MeleeCombo.new(t)
		c.press()
		for i: int in t.hits[0].length() + wait:
			c.step()
		assert_eq(c.hit_index, 0)
		c.press()
		assert_eq(
			c.hit_index, 2 if wait <= t.combo_window_ticks else 1, "after %d idle ticks" % wait
		)


func test_only_a_recovery_is_cut_and_the_chain_keeps_its_place() -> void:
	var t: MeleeTable = _table(&"katana")
	var c: MeleeCombo = MeleeCombo.new(t)
	c.press()
	c.step()
	assert_false(c.cut_recovery(), "the wind-up is committed")
	assert_eq(c.hit_index, 1)
	for i: int in t.hits[0].windup + t.hits[0].active:
		c.step()
	assert_eq(c.phase(), MeleeCombo.Phase.RECOVERY)
	assert_true(c.cut_recovery())
	assert_eq(c.hit_index, 0, "the swing is over")
	c.press()
	assert_eq(c.hit_index, 2, "the next press is the chain's second hit")


func test_a_swing_steps_in_on_a_body_out_of_reach_and_lands() -> void:
	for id: StringName in BLADES:
		arena.rivet.pos = Vector2.ZERO
		var t: MeleeTable = _table(id)
		var h: MeleeHit = t.hits[0]
		var foe: Fighter = _foe(Vector2.ZERO)
		foe.pos = Vector2.RIGHT * (h.reach_m + foe.radius_m + t.step.step_m * 0.8)
		var m: PlayerMelee = PlayerMelee.new(t)
		var moved: float = _swing(m, Vector2.RIGHT)
		assert_gt(moved, 0.0, "%s steps in" % id)
		assert_lte(moved, t.step.step_m + 0.0001, "%s: never more than step_m" % id)
		assert_gt(arena.rivet.pos.x, 0.0, "toward the body")
		assert_eq(m.landed, 1, "%s lands on a body that was out of reach" % id)
		var keep: float = foe.radius_m + h.reach_m * t.step.keep_k
		assert_gte(arena.rivet.pos.distance_to(foe.pos), keep - 0.0001, "stops short of it")
		foe.hp = 0.0


func test_a_step_follows_a_body_that_moves() -> void:
	var t: MeleeTable = _table(MeleeTable.CLAW)
	var h: MeleeHit = t.hits[0]
	var foe: Fighter = _foe(Vector2.RIGHT * (h.reach_m + 1.2))
	var m: PlayerMelee = PlayerMelee.new(t)
	m.combo.press()
	for i: int in h.length():
		foe.pos += Vector2.DOWN * 0.05
		arena.rivet.pos += m.step(arena, false, Vector2.RIGHT)
	assert_gt(arena.rivet.pos.y, 0.0, "the slide bent after the body")


func test_no_step_through_a_wall_behind_him_or_out_of_range() -> void:
	var t: MeleeTable = _table(MeleeTable.CLAW)
	var gap: float = t.hits[0].reach_m + t.step.step_m * 0.8
	var foe: Fighter = _foe(Vector2.RIGHT * (gap + 1.0))
	arena.walls = ArenaWalls.new()
	arena.walls.boxes.append(Rect2(1.0, -2.0, 0.3, 4.0))
	assert_null(MeleeStep.pick(arena, t.step, Vector2.RIGHT), "a wall stands between")
	assert_eq(_swing(PlayerMelee.new(t), Vector2.RIGHT), 0.0)
	arena.walls.boxes.clear()
	assert_eq(MeleeStep.pick(arena, t.step, Vector2.RIGHT), foe)
	assert_null(MeleeStep.pick(arena, t.step, Vector2.LEFT), "behind him")
	foe.pos = Vector2.RIGHT * (t.step.reach_m + foe.radius_m + arena.rivet.radius_m + 0.1)
	assert_null(MeleeStep.pick(arena, t.step, Vector2.RIGHT), "past step_reach_m")
	foe.pos = Vector2.RIGHT * (foe.radius_m + 0.3)
	assert_eq(_swing(PlayerMelee.new(t), Vector2.RIGHT), 0.0, "already inside: no step")


func test_the_finisher_still_starts_on_a_chains_first_swing() -> void:
	arena.duel = Duel.make(true, false)
	var guard: PlayerGuard = PlayerGuard.new()
	arena.guard = guard
	DuelParry.arm(arena, guard)
	var stance: StanceTable = StanceTable.shipped()
	var thug: Fighter = arena.squad_ai.spawn_member(arena, Vector2.RIGHT, &"robot_thug")
	thug.pos = Vector2.RIGHT * stance.reach_m
	assert_true(StanceBreak.take(arena, thug, StanceBreak.row_of(thug).size))
	var m: PlayerMelee = PlayerMelee.new(_table(MeleeTable.CLAW))
	@warning_ignore("return_value_discarded")
	_swing(m, Vector2.RIGHT)
	assert_false(thug.alive(), "the first swing of the chain finished him")
	assert_eq(arena.duel.stance.tally.finishers, 1)
