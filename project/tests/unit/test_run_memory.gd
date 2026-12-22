extends GutTest
## What one run of a launch leaves for the next (RunMemory), and how a tape carries it.


func before_each() -> void:
	RunMemory.restore({})


func after_all() -> void:
	RunMemory.restore({})


func test_it_keeps_copies_by_key() -> void:
	var given: Dictionary = {"n": 3}
	RunMemory.keep("a", given)
	given["n"] = 4
	assert_eq(RunMemory.of("a"), {"n": 3})
	RunMemory.of("a")["n"] = 9
	assert_eq(RunMemory.of("a"), {"n": 3})
	RunMemory.forget("a")
	assert_eq(RunMemory.of("a"), {})


func test_a_tape_brings_back_the_memory_its_run_began_with() -> void:
	RunMemory.keep("boss_mind/king", {"answers": {"parry": 1234}})
	var log: ReplayLog = ReplayLog.new(7)
	RunMemory.keep("boss_mind/king", {"answers": {"parry": 9999}})
	var path: String = TestTmp.dir("run_memory").path_join("tape.json")
	assert_eq(log.save(path), OK)
	var back: ReplayLog = ReplayLog.load_file(path)
	RunMemory.play(back)
	var m: BossMemory = BossMemory.unpack(RunMemory.of("boss_mind/king"))
	assert_eq(m.answers[BossMemory.PARRY], 1234)


func test_a_run_that_began_with_none_keeps_its_tape_as_it_was() -> void:
	var log: ReplayLog = ReplayLog.new(7)
	RunMemory.keep("boss_mind/king", {"answers": {"parry": 1}})
	assert_false(log.to_dict().has("carried"))
	RunMemory.play(log)
	assert_eq(RunMemory.snapshot(), {}, "and it is played with none")
