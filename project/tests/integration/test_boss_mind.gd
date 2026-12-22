extends GutTest
## The boss's model of the player in a real fight (--bossmind-n43): one habit is answered, a mixed
## player is not, a death and a retry keep the read, and a run that began with a memory replays.

const TICKS: int = 60 * 30

var _known: Array[StringName] = []


func before_all() -> void:
	_known = InputMap.get_actions()


func after_all() -> void:
	for id: StringName in InputMap.get_actions():
		if not _known.has(id):
			InputMap.erase_action(id)


func before_each() -> void:
	RunMemory.restore({})
	LaunchArgs.parse(["--boss=king", "--duel-stack=on", "--bossmind-n43=on"])


func after_each() -> void:
	RunMemory.restore({})
	LaunchArgs.parse()


## A habit bot's fight; the caller closes it.
func _open(plan: String, salt: int) -> ArenaSession:
	var s: ArenaSession = ArenaSession.open(Events, Data, salt)
	_stand(s)
	var bot: HabitBot = HabitBot.new(s.stage, s.actions, plan, salt)
	bot.swings = false
	bot.hook = _hook(s)
	s.world.loop().set_input(bot)
	return s


## The king against Rivet, as BossHook.setup does it from the command line.
func _stand(s: ArenaSession) -> void:
	var spec: BossSpec = BossSpec.shipped(&"king")
	BossFloor.clear(s.stage)
	var ground: Rect2 = s.stage.plan.area(String(spec.arena.area)).rect
	var at: Vector2 = ground.get_center()
	s.stage.arena.rivet.pos = at + spec.arena.rivet_at
	var hook: BossHook = _hook(s)
	hook.engage(s.stage, s.world.context().rng, spec, at + spec.arena.boss_at, ground)
	hook.fight.start(2)


func _hook(s: ArenaSession) -> BossHook:
	for h: ArenaHook in s.stage.hooks:
		if h is BossHook:
			return h
	return null


func _mind(s: ArenaSession) -> BossMind:
	return _hook(s).fight.brain.mind


func test_without_the_flag_there_is_no_mind() -> void:
	LaunchArgs.parse(["--boss=king", "--duel-stack=on"])
	var s: ArenaSession = _open("left", 1)
	assert_null(_mind(s))
	s.close()


func test_he_cuts_off_a_rivet_who_always_leaves_by_one_side() -> void:
	var s: ArenaSession = _open("left", 1)
	for i: int in TICKS:
		s.step()
	assert_eq(_mind(s).sees.side(), BossMemory.LEFT)
	assert_gt(_mind(s).book.bets(), 0)
	assert_true(_mind(s).book.placed.has(BossBet.CUT))
	assert_lt(_mind(s).bet.side, 0.0, "to that side")
	s.close()


func test_a_mixed_player_shows_him_no_habit() -> void:
	var s: ArenaSession = _open("mixed", 1)
	for i: int in TICKS:
		s.step()
	assert_gt(_mind(s).book.lines.size(), 8, "blows were met")
	assert_lt(_mind(s).book.bets(), 2)
	s.close()


func test_a_retry_starts_with_the_read_and_a_win_forgets_it() -> void:
	var s: ArenaSession = _open("left", 1)
	for i: int in TICKS:
		s.step()
	s.close()
	s = _open("left", 2)
	s.step()
	assert_eq(_mind(s).sees.side(), BossMemory.LEFT)
	_hook(s).fight.defeated.emit()
	assert_eq(RunMemory.of("boss_mind/king"), {})
	s.close()


func test_a_run_that_began_with_a_memory_replays_exactly() -> void:
	var s: ArenaSession = _open("left", 1)
	for i: int in TICKS:
		s.step()
	s.close()
	s = _open("left", 2)
	s.world.loop().start_recording()
	for i: int in TICKS:
		s.step()
	var tape: ReplayLog = s.world.loop().finish_recording()
	s.close()
	assert_true(tape.to_dict().has("carried"))
	var path: String = TestTmp.dir("boss_mind").path_join("tape.json")
	assert_eq(tape.save(path), OK)
	s = _open("left", 2)
	var again: ReplayLog = s.world.loop().replay(ReplayLog.load_file(path))
	s.close()
	assert_eq(tape.first_divergence(again), "")


func test_he_does_not_hold_a_blow_for_a_rivet_who_rolls_straight_back() -> void:
	var m: BossMind = BossMind.new(&"king", RngRegistry.new(1).stream(&"mind_test"))
	var f: BossFight = BossFight.new(
		BossSpec.shipped(&"king"), RngRegistry.new(1).stream(&"fight_test"), Vector2.ZERO
	)
	for side: StringName in [BossMemory.AWAY, BossMemory.LEFT]:
		m.sees.memory = BossMemory.new()
		for i: int in 8:
			BossMemory.add(m.sees.memory.answers, BossMemory.ROLL, m.table.keep)
			BossMemory.add(m.sees.memory.sides, side, m.table.keep)
		var kinds: Dictionary[StringName, bool] = {}
		f.attack = f.spec.attacks[&"press_jab"]
		for i: int in 40:
			kinds[m._choose(f)] = true
		assert_eq(kinds.has(BossBet.CUT), side == BossMemory.LEFT)
		assert_false(kinds.has(BossBet.HOLD), String(side))


## A King who meets a jab with this mind: what he bets on the first tell.
func _first_bet(salt: int, teach: Callable) -> BossMind:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var rng: RandomNumberGenerator = RngRegistry.new(salt).stream(&"fight_test")
	var f: BossFight = BossFight.new(spec, rng, Vector2.ZERO)
	f.start()
	f.brain = BossBrain.mount(f, RngRegistry.new(salt), true)
	f.brain.mind.step(f, Vector2(2.6, 0.0), 0.4)  # the memory opens
	teach.call(f.brain.mind)
	f.begin(spec.attacks[&"press_jab"], Vector2(2.6, 0.0))
	return f.brain.mind


func _teach(m: BossMind, answer: StringName, side: StringName) -> void:
	for i: int in 8:
		BossMemory.add(m.sees.memory.answers, answer, m.table.keep)
		if side != &"":
			BossMemory.add(m.sees.memory.sides, side, m.table.keep)


func test_the_first_blow_after_a_death_answers_the_habit() -> void:
	for salt: int in 12:
		RunMemory.restore({})
		var m: BossMind = _first_bet(
			salt,
			func(it: BossMind) -> void:
				_teach(it, BossMemory.ROLL, BossMemory.LEFT)
				it.died()
		)
		assert_eq(m.bet.kind, BossBet.CUT)
		assert_lt(m.bet.side, 0.0, "to his left")
		assert_eq([m.recall.said, m.recall.kept], [1, 1], "said, and kept")


func test_a_beat_he_never_saw_is_not_greeted_as_known() -> void:
	var held: int = 0
	for salt: int in 40:
		var m: BossMind = _first_bet(
			salt,
			func(it: BossMind) -> void:
				_teach(it, BossMemory.PARRY, &"")
				it.died()
		)
		held += int(m.bet.kind == BossBet.HOLD)
		assert_eq(m.recall.said, 0, "he claims nothing he has not seen")
	assert_between(held, 1, 39, "a probe stays a throw of the dice")


func test_the_first_blow_of_a_retry_answers_the_habit() -> void:
	for salt: int in 12:
		RunMemory.restore({})
		var first: BossMind = _first_bet(
			salt,
			func(it: BossMind) -> void:
				_teach(it, BossMemory.ROLL, BossMemory.LEFT)
				it.died()
		)
		assert_ne(first.bet.kind, BossBet.NONE)
		var again: BossMind = _first_bet(salt + 50, func(_it: BossMind) -> void: pass)
		assert_eq(again.bet.kind, BossBet.CUT, "a new fight, the old habit")
