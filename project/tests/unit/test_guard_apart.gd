extends GutTest
## GuardApart and KronkCultEdge (n45 --cult-apart-n45): of two helpers of a boss the one who is free
## to walk leaves the other's drawn body, no later with his blow; and a cultist in front of Kronk
## has a pale edge.

const FLOOR: Rect2 = Rect2(-20.0, -20.0, 40.0, 40.0)
const ROWS: Dictionary[StringName, StringName] = {&"kronk": &"kronk_cultist", &"king": &"king_gang"}


func after_each() -> void:
	LaunchArgs.parse(PackedStringArray())
	KronkCultEdge.forced = -1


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
	var f: BossFight = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), Vector2(-12.0, 0.0))
	f.start(2)
	f.body.pos = Vector2(-12.0, 0.0)
	return f


func _helpers(
	arena: CombatArena, boss: BossFight, row: StringName, at: Array[Vector2], on: bool
) -> BossAdds:
	var flags: Array[String] = ["--boss-beat-n45=on", "--guard-room-n45=on"]
	flags.append("--cult-apart-n45=%s" % ("on" if on else "off"))
	LaunchArgs.parse(PackedStringArray(flags))
	var spec: BossSpec = BossSpec.shipped(row)
	var adds: BossAdds = BossAdds.new()
	adds.beat = BossBeat.enrol(boss, FLOOR)
	adds.room = GuardRoom.enrol(boss, FLOOR)
	var rng: RandomNumberGenerator = RngRegistry.new(3).stream(spec.rng)
	assert_eq(adds.spawn(arena, spec, rng, at, at.size()), at.size())
	for i: int in at.size():
		adds.fights[i].body.pos = at[i]
	return adds


func test_it_needs_the_switch_and_the_beat() -> void:
	LaunchArgs.parse(PackedStringArray(["--boss-beat-n45=on", "--cult-apart-n45=off"]))
	assert_null(BossBeat.enrol(_boss(&"king"), FLOOR).apart, "off")
	LaunchArgs.parse(PackedStringArray(["--boss-beat-n45=off", "--cult-apart-n45=on"]))
	assert_null(BossBeat.enrol(_boss(&"king"), FLOOR), "nothing without the beat")
	LaunchArgs.parse(PackedStringArray(["--boss-beat-n45=on", "--cult-apart-n45=on"]))
	assert_not_null(BossBeat.enrol(_boss(&"king"), FLOOR).apart)


func test_the_free_man_steps_out_of_one_whose_aim_is_fixed() -> void:
	for id: StringName in ROWS:
		var crowded: Array[int] = []
		for on: bool in [false, true]:
			var arena: CombatArena = _arena(Vector2.ZERO)
			var at: Array[Vector2] = [Vector2(0.0, 1.9), Vector2(0.1, 3.0)]
			var adds: BossAdds = _helpers(arena, _boss(id), ROWS[id], at, on)
			var fixed: BossFight = adds.fights[0]
			fixed.begin(fixed.spec.attacks[&"swipe"], arena.rivet.pos)
			fixed.locked = true
			adds.fights[1].ready_at[&"swipe"] = 600  # he has just struck: he may only walk
			var n: int = 0
			for tick: int in 40:
				adds.step(arena, tick)
				n += int(GuardRules.shipped().apart(adds.fights[1], fixed) < 0.75)
			crowded.append(n)
			assert_eq(fixed.body.pos, at[0], "%s: a fixed aim never moves" % id)
		assert_lt(crowded[1], 20, "%s: he is out of him within a third of a second" % id)
		assert_lt(crowded[1], crowded[0], "%s: sooner than he was" % id)


func test_alone_and_with_room_he_walks_as_he_did() -> void:
	var both: Array[Vector2] = [Vector2(6.0, 1.0), Vector2(-6.0, 1.0)]
	for n: int in [1, 2]:
		var at: Array[Vector2] = both.slice(0, n)
		var where: Array[Vector2] = []
		for on: bool in [false, true]:
			var arena: CombatArena = _arena(Vector2.ZERO)
			var adds: BossAdds = _helpers(arena, _boss(&"king"), &"king_gang", at, on)
			for tick: int in 60:
				adds.step(arena, tick)
			where.append(adds.fights[0].body.pos)
		assert_eq(where[0], where[1])


func test_stepping_aside_does_not_hold_his_blow() -> void:
	for id: StringName in ROWS:
		var when: Array[int] = [-1, -1]
		for on: int in 2:
			var arena: CombatArena = _arena(Vector2.ZERO)
			var at: Array[Vector2] = [Vector2(0.0, 1.9), Vector2(0.1, 3.0)]
			var adds: BossAdds = _helpers(arena, _boss(id), ROWS[id], at, on == 1)
			for tick: int in 200:
				adds.step(arena, tick)
				if when[on] < 0 and adds.fights[1].state == BossFight.State.WINDUP:
					when[on] = tick
		assert_gt(when[0], -1)
		assert_between(when[1], 0, when[0], "%s: his arm goes up as soon" % id)


func test_a_cultist_before_kronk_or_his_mate_has_an_edge() -> void:
	KronkCultEdge.forced = 0
	assert_null(KronkCultEdge.make(), "off")
	KronkCultEdge.forced = 1
	var edge: KronkCultEdge = KronkCultEdge.make()
	var boss: BossFight = _boss(&"kronk")
	boss.body.pos = Vector2.ZERO
	var at: Array[Vector2] = [Vector2(1.0, 1.5), Vector2(6.0, 1.5)]
	var men: Array[BossFight] = _helpers(_arena(at[0]), boss, &"kronk_cultist", at, false).fights
	assert_eq(KronkCultEdge.want(boss, men[0], men), 1.0, "before Kronk")
	assert_eq(KronkCultEdge.want(boss, men[1], men), 0.0, "in the open street")
	edge.step(boss, men, 60)
	assert_eq(edge.lit[men[0].body.id], 1.0)
	men[0].body.pos = Vector2(6.1, 0.4)
	assert_eq(KronkCultEdge.want(boss, men[1], men), 1.0, "before his mate")
	assert_eq(KronkCultEdge.want(boss, men[0], men), 0.0, "he who stands behind has none")
	men[1].state = BossFight.State.DEFEATED
	assert_eq(KronkCultEdge.want(boss, men[1], men), 0.0, "nor has one who lies there")


func test_the_edge_is_the_sheet_in_white() -> void:
	var flat: Image = KronkCultEdge.flat().get_image()
	var sheet: Image = KronkArt.tex(KronkCult.SHEET).get_image()
	assert_eq(flat.get_size(), sheet.get_size())
	var hood: Vector2i = Vector2i(KronkCultMarks.BOX[&"body_0"].get_center())
	assert_eq(flat.get_pixelv(hood), Color.WHITE)
	assert_eq(flat.get_pixel(0, 0).a, 0.0)
