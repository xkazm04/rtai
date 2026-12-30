extends GutTest
## HelperSeen (n45 --seen-helper-n45): a boss's helper strikes from where his boss's drawing does
## not hide him, and no later than a helper who takes no care of it.

const FLOOR: Rect2 = Rect2(-20.0, -20.0, 40.0, 40.0)


func after_each() -> void:
	LaunchArgs.parse(PackedStringArray())


func _arena(rivet: Vector2) -> CombatArena:
	var bus: EventBus = autofree(EventBus.new())
	var arena: CombatArena = CombatArena.new(
		CombatTuning.shipped(), bus, RngRegistry.new(3).stream(&"combat")
	)
	arena.rivet.pos = rivet
	arena.rivet.max_hp = 1000.0
	arena.rivet.hp = 1000.0
	arena.walls = ArenaWalls.new()
	return arena


func _boss(id: StringName) -> BossFight:
	var spec: BossSpec = BossSpec.shipped(id)
	var f: BossFight = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), Vector2.ZERO)
	f.start(2)  # King on foot: in his car his body is the car's
	f.body.pos = Vector2.ZERO
	return f


func _helpers(
	arena: CombatArena, boss: BossFight, row: StringName, at: Array[Vector2], on: bool
) -> BossAdds:
	LaunchArgs.parse(
		PackedStringArray(["--boss-beat-n45=on", "--seen-helper-n45=%s" % ("on" if on else "off")])
	)
	var spec: BossSpec = BossSpec.shipped(row)
	var adds: BossAdds = BossAdds.new()
	adds.beat = BossBeat.enrol(boss, FLOOR)
	var rng: RandomNumberGenerator = RngRegistry.new(3).stream(spec.rng)
	assert_eq(adds.spawn(arena, spec, rng, at, at.size()), at.size())
	return adds


## The tick `f` raises his arm, -1 if he never does.
func _raised(arena: CombatArena, boss: BossFight, adds: BossAdds, f: BossFight) -> int:
	for tick: int in 300:
		adds.step(arena, tick)
		adds.separate(boss)
		if f.state == BossFight.State.WINDUP:
			return tick
	return -1


## The boss's drawing alone, without the steps he will take.
func _hidden(boss: BossFight, at: Vector2) -> bool:
	var hide: Vector3 = GuardRules.shipped().hides[boss.spec.id]
	var d: Vector2 = at - boss.body.pos
	return absf(d.x) < hide.x and d.y < 0.0 and -d.y < hide.y


func test_it_needs_the_switch_the_beat_and_a_boss_who_hides_somebody() -> void:
	LaunchArgs.parse(PackedStringArray(["--boss-beat-n45=on", "--seen-helper-n45=off"]))
	assert_null(BossBeat.enrol(_boss(&"kronk"), FLOOR).seen, "off")
	LaunchArgs.parse(PackedStringArray(["--boss-beat-n45=off", "--seen-helper-n45=on"]))
	assert_null(BossBeat.enrol(_boss(&"kronk"), FLOOR), "nothing without the beat")
	LaunchArgs.parse(PackedStringArray(["--boss-beat-n45=on", "--seen-helper-n45=on"]))
	assert_not_null(BossBeat.enrol(_boss(&"kronk"), FLOOR).seen)
	assert_null(BossBeat.enrol(_boss(&"torque"), FLOOR).seen, "he has no row")


func test_he_comes_out_from_behind_his_boss_before_he_raises_his_arm() -> void:
	var rows: Dictionary[StringName, StringName] = {
		&"kronk": &"kronk_cultist", &"king": &"king_gang"
	}
	for id: StringName in rows:
		var hidden: Array[bool] = []
		var when: Array[int] = []
		for on: bool in [false, true]:
			var boss: BossFight = _boss(id)
			var north: float = -boss.body.radius_m
			var arena: CombatArena = _arena(Vector2(boss.body.radius_m + 0.6, north))
			var x: float = 0.3 if id == &"king" else -0.4  # he has walked as near as he comes
			var at: Array[Vector2] = [Vector2(x, north - 0.8)]
			var adds: BossAdds = _helpers(arena, boss, rows[id], at, on)
			when.append(_raised(arena, boss, adds, adds.fights[0]))
			hidden.append(_hidden(boss, adds.fights[0].body.pos))
		assert_true(hidden[0], "%s, as it was: he swings from behind him" % id)
		assert_false(hidden[1], "%s: he can be seen" % id)
		var most: int = when[0] + GuardRules.shipped().seen_wait + 2
		assert_between(when[1], when[0], most, "%s: a step, no more" % id)


func test_with_no_free_place_he_strikes_all_the_same() -> void:
	var boss: BossFight = _boss(&"kronk")
	var arena: CombatArena = _arena(Vector2(0.0, -3.0))
	arena.walls.boxes = [Rect2(-4.4, -9.0, 1.8, 9.0), Rect2(2.6, -9.0, 1.8, 9.0)]
	var adds: BossAdds = _helpers(arena, boss, &"kronk_cultist", [Vector2(0.0, -5.0)], true)
	var tick: int = _raised(arena, boss, adds, adds.fights[0])
	assert_between(tick, 1, 60 + GuardRules.shipped().seen_wait)


func test_the_step_does_not_push_his_next_blow_back() -> void:
	var boss: BossFight = _boss(&"kronk")
	var arena: CombatArena = _arena(Vector2(2.6, -2.0))
	var adds: BossAdds = _helpers(arena, boss, &"kronk_cultist", [Vector2(-0.4, -3.2)], true)
	var f: BossFight = adds.fights[0]
	var tick: int = _raised(arena, boss, adds, f)
	assert_gt(adds.beat.seen.steps, 0, "he took the step")
	adds.step(arena, tick + 1)
	var rest: int = f.attack.length() + f.attack.cooldown
	assert_eq(f.ready_at[f.attack.id], tick + rest - adds.beat.seen.steps)


func test_a_helper_in_the_open_does_what_he_did() -> void:
	var where: Array[Vector2] = []
	var when: Array[int] = []
	for on: bool in [false, true]:
		var boss: BossFight = _boss(&"kronk")
		var arena: CombatArena = _arena(Vector2(0.0, 4.0))
		var adds: BossAdds = _helpers(arena, boss, &"kronk_cultist", [Vector2(9.0, 5.0)], on)
		when.append(_raised(arena, boss, adds, adds.fights[0]))
		where.append(adds.fights[0].body.pos)
	assert_eq(when[0], when[1])
	assert_eq(where[0], where[1])


func test_of_two_with_their_arms_up_the_one_in_sight_goes_first() -> void:
	for on: bool in [false, true]:
		var boss: BossFight = _boss(&"kronk")
		var arena: CombatArena = _arena(Vector2(0.5, -3.0))
		var at: Array[Vector2] = [Vector2(0.5, -5.5), Vector2(5.0, 0.0)]
		var adds: BossAdds = _helpers(arena, boss, &"kronk_cultist", at, on)
		for f: BossFight in adds.fights:
			f.body.pos = at[adds.fights.find(f)]
			f.begin(f.spec.attacks[&"swipe"], arena.rivet.pos)
			f.locked = true
		var first: int = -1
		for tick: int in 120:
			adds.step(arena, tick)
			for i: int in 2:
				if first < 0 and adds.fights[i].state == BossFight.State.ACTIVE:
					first = i
		assert_eq(first, 1 if on else 0)
