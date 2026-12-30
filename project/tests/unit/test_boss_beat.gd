extends GutTest
## BossBeat (n45 --boss-beat-n45): a boss leads, his helpers yield. A helper whose blow would land
## on the same moment as another one keeps his arm raised, then strikes with a cue Rivet can read.

const RIVET_AT: Vector2 = Vector2(2.0, 0.0)

## [tick, who] of every blow that landed: x the tick, y 0 = the boss.
var _landed: Array[Vector2i] = []


func _arena() -> CombatArena:
	var bus: EventBus = autofree(EventBus.new())
	var arena: CombatArena = CombatArena.new(
		CombatTuning.shipped(), bus, RngRegistry.new(3).stream(&"combat")
	)
	arena.rivet.pos = RIVET_AT
	arena.rivet.max_hp = 1000.0
	arena.rivet.hp = 1000.0
	return arena


func _king() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), Vector2(4.5, 0.0))
	f.start(2)
	return f


func _gang(arena: CombatArena, at: Array[Vector2]) -> BossAdds:
	var spec: BossSpec = BossSpec.shipped(&"king_gang")
	var adds: BossAdds = BossAdds.new()
	var rng: RandomNumberGenerator = RngRegistry.new(3).stream(spec.rng)
	assert_eq(adds.spawn(arena, spec, rng, at, at.size()), at.size())
	return adds


## Runs `ticks`; at `jab_at` King begins a jab. `_landed` gets every blow.
func _run(arena: CombatArena, king: BossFight, adds: BossAdds, jab_at: int, ticks: int) -> void:
	_landed.clear()
	for tick: int in ticks:
		var before: int = adds.landed
		adds.step(arena, tick)
		if adds.landed > before:
			_landed.append(Vector2i(tick, 1))
		if tick == jab_at:
			king.begin(king.spec.attacks[&"press_jab"], arena.rivet.pos)
		elif king.state != BossFight.State.IDLE:
			if king.step(tick, arena.rivet.pos, arena.rivet.radius_m) > 0.0:
				_landed.append(Vector2i(tick, 0))


func _beat_for(king: BossFight) -> BossBeat:
	LaunchArgs.parse(PackedStringArray(["--boss-beat-n45=on"]))
	return BossBeat.enrol(king)


func after_each() -> void:
	LaunchArgs.parse(PackedStringArray())


func test_off_there_is_no_beat() -> void:
	LaunchArgs.parse(PackedStringArray(["--boss-beat-n45=off"]))
	assert_null(BossBeat.enrol(_king()))


func test_a_helper_waits_for_the_bosss_quick_blow_and_then_strikes() -> void:
	for on: bool in [false, true]:
		var arena: CombatArena = _arena()
		var king: BossFight = _king()
		var adds: BossAdds = _gang(arena, [Vector2.ZERO] as Array[Vector2])
		adds.beat = _beat_for(king) if on else null
		_run(arena, king, adds, 50, 200)
		assert_eq(_landed.size(), 2, "both land, on %s" % on)
		var gap: int = _landed[1].x - _landed[0].x
		if not on:
			assert_lt(gap, 21, "as it was: on the same moment")
			continue
		assert_eq(_landed[0].y, 0, "the boss first")
		assert_between(gap, adds.beat.rules.boss_beat - 4, adds.beat.rules.boss_beat + 8)


func test_the_boss_never_waits() -> void:
	var hits: Array[int] = []
	for on: bool in [false, true]:
		var arena: CombatArena = _arena()
		var king: BossFight = _king()
		var adds: BossAdds = _gang(arena, [Vector2.ZERO, Vector2(2.0, 3.0)] as Array[Vector2])
		adds.beat = _beat_for(king) if on else null
		_run(arena, king, adds, 50, 100)
		for row: Vector2i in _landed:
			if row.y == 0:
				hits.append(row.x)
	assert_eq(hits.size(), 2)
	assert_eq(hits[0], hits[1], "his blow lands on the tick it always did")


func test_three_helpers_strike_one_after_the_other() -> void:
	var arena: CombatArena = _arena()
	var king: BossFight = _king()
	var at: Array[Vector2] = [Vector2.ZERO, Vector2(2.0, 2.0), Vector2(2.0, -2.0)]
	var adds: BossAdds = _gang(arena, at)
	adds.beat = _beat_for(king)
	_run(arena, king, adds, -1, 200)
	assert_gte(_landed.size(), 3)
	for i: int in range(1, _landed.size()):
		assert_gte(_landed[i].x - _landed[i - 1].x, adds.beat.rules.boss_beat - 6)


## However late the boss began, the release is never shorter than the cue, and the aim is fresh.
func test_a_held_helper_strikes_a_whole_cue_after_he_is_let_go() -> void:
	for jab_at: int in range(36, 74, 3):
		var arena: CombatArena = _arena()
		var king: BossFight = _king()
		var adds: BossAdds = _gang(arena, [Vector2.ZERO] as Array[Vector2])
		adds.beat = _beat_for(king)
		var f: BossFight = adds.fights[0]
		var let_go: int = -1
		var held: int = 0
		for tick: int in 220:
			adds.step(arena, tick)
			if adds.beat.held > held:
				let_go = tick
			held = adds.beat.held
			if f.state == BossFight.State.ACTIVE:
				if let_go >= 0:
					assert_gte(tick - let_go, adds.beat.rules.boss_cue - 2, "jab at %d" % jab_at)
				break
			if tick == jab_at:
				king.begin(king.spec.attacks[&"press_jab"], arena.rivet.pos)
			elif king.state != BossFight.State.IDLE:
				@warning_ignore("return_value_discarded")
				king.step(tick, arena.rivet.pos, arena.rivet.radius_m)
		assert_eq(f.state, BossFight.State.ACTIVE, "he strikes in the end, jab at %d" % jab_at)


func test_the_wait_does_not_push_his_next_blow_back() -> void:
	var arena: CombatArena = _arena()
	var king: BossFight = _king()
	var adds: BossAdds = _gang(arena, [Vector2.ZERO] as Array[Vector2])
	adds.beat = _beat_for(king)
	_run(arena, king, adds, 50, 60)
	assert_gt(adds.beat.held, 0)
	var swipe: BossAttack = adds.fights[0].attack
	var began: int = adds.fights[0].ready_at[swipe.id] - swipe.length() - swipe.cooldown
	assert_lt(began, 50, "his cooldown still runs from the tick he raised his arm")


func test_a_lunge_that_cannot_reach_rivet_waits_for_nobody() -> void:
	var arena: CombatArena = _arena()
	var king: BossFight = _king()
	var adds: BossAdds = _gang(arena, [Vector2.ZERO] as Array[Vector2])
	adds.beat = _beat_for(king)
	for tick: int in 60:
		if tick == 50:
			arena.rivet.pos = Vector2(9.0, 0.0)
			king.begin(king.spec.attacks[&"press_jab"], arena.rivet.pos)
		adds.step(arena, tick)
	assert_eq(adds.beat.held, 0, "a swing at the air")
	assert_true(adds.beat.calendar.has(king.body.id), "his blow has its place")
	assert_false(adds.beat.calendar.has(adds.fights[0].body.id), "and the helper takes none")
