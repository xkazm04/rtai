extends GutTest
## BossRecall (n43): what a boss says to a Rivet who comes back is a habit he has seen, and is owed.


func _sees(answer: StringName, side: StringName, beat: StringName) -> BossInsight:
	var s: BossInsight = BossInsight.new(BossMindTable.shipped())
	for i: int in 8:
		BossMemory.add(s.memory.answers, answer, s.table.keep)
		if side != &"":
			BossMemory.add(s.memory.sides, side, s.table.keep)
		if beat != &"":
			BossMemory.add(s.memory.beats, beat, s.table.keep)
	return s


func test_each_habit_has_its_line() -> void:
	var r: BossRecall = BossRecall.new()
	r.greet(_sees(BossMemory.ROLL, BossMemory.LEFT, &""))
	assert_eq([r.owed, r.line], [BossBet.CUT, &"BOSS_MIND__SAME_WAY"])
	r.greet(_sees(BossMemory.PARRY, &"", BossMemory.COUNT))
	assert_eq([r.owed, r.line], [BossBet.HOLD, &"BOSS_MIND__SAME_BEAT"])
	for key: StringName in BossRecall.LINES.values():
		assert_ne(Loc.lookup(key), "", "the line is written: %s" % key)


func test_he_says_nothing_without_a_habit() -> void:
	var r: BossRecall = BossRecall.new()
	r.greet(BossInsight.new(BossMindTable.shipped()))
	r.greet(_sees(BossMemory.PARRY, &"", &""))
	r.greet(_sees(BossMemory.ROLL, BossMemory.AWAY, BossMemory.COUNT))
	assert_eq([r.said, r.owed], [0, BossBet.NONE])


func test_a_changed_rivet_releases_him() -> void:
	var r: BossRecall = BossRecall.new()
	r.greet(_sees(BossMemory.ROLL, BossMemory.LEFT, &""))
	r.review(_sees(BossMemory.PARRY, &"", &""))
	assert_eq([r.owed, r.kept, r.released], [BossBet.NONE, 0, 1])


func test_the_strip_shows_the_line_and_goes() -> void:
	var v: BossRecallView = autofree(BossRecallView.new())
	v.recall = BossRecall.new()
	v.step(0.1)
	assert_eq(v.words, "")
	v.recall.greet(_sees(BossMemory.ROLL, BossMemory.LEFT, &""))
	v.step(0.1)
	assert_eq(v.words, Loc.t(&"BOSS_MIND__SAME_WAY"))
	v.step(BossRecallView.SHOW_S)
	assert_eq(v.words, "")
