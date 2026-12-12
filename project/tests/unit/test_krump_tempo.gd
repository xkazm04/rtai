extends GutTest
## Krump's rhythm (KrumpTempo, n37): a burst of blows, then a breath in which no blow starts and
## he gives ground; hits end a breath; a heavy hit or a destroyed Rivet is followed by a gloat.

var _fight: BossFight
var _moves: KrumpMoves
var _tempo: KrumpTempo
var _table: KrumpTable = KrumpTable.shipped()
var _r: float = CombatTuning.shipped().rivet["radius_m"]
var _tick: int = 0


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"krump")
	var rng: RngRegistry = RngRegistry.new(3)
	_fight = BossFight.new(spec, rng.stream(spec.rng), Vector2(10, 0))
	_fight.moves.bind(_fight, rng)
	_fight.brain = BossBrain.new(_fight, rng.stream(spec.rng))
	_fight.start(0)
	_moves = _fight.moves as KrumpMoves
	_tempo = _moves.tempo
	_tick = 0


func _step(n: int, target: Vector2) -> void:
	for i: int in n:
		_tick += 1
		_fight.brain.seen.hp_frac = 1.0
		@warning_ignore("return_value_discarded")
		_fight.step(_tick, target, _r)


func _blows(n: int) -> void:
	for i: int in n:
		_tempo.blow()


func test_the_rows_are_read() -> void:
	var parade: Dictionary = _table.tempo["parade"]
	var burst: Array = parade["burst"]
	assert_eq(burst, [1.0, 3.0])
	assert_eq(BossAttack.opt(BossAttack.opt_object(_table.tempo, "last_stand"), "back_m", 0.0), 4.5)
	assert_true(_tempo.on(), "set up as the phase is entered under the brain")
	var plain: BossFight = BossFight.new(_fight.spec, RngRegistry.new(3).stream(&"t"), Vector2.ZERO)
	plain.start(0)
	assert_false((plain.moves as KrumpMoves).tempo.on(), "never without the brain")


func test_a_burst_ends_in_a_breath_with_no_blow() -> void:
	var target: Vector2 = Vector2(5.5, 0)
	_step(1, target)
	_fight.state = BossFight.State.IDLE
	_blows(3)  # the parade's longest burst
	var tries: Array[StringName] = []  # a lambda keeps its own copy of an int
	var err: Error = _fight.attack_windup.connect(func(id: StringName) -> void: tries.append(id))
	assert_eq(err, OK)
	var from: Vector2 = _fight.body.pos
	_step(96, target)  # the parade's breath is at least 1.6 s
	assert_eq(_tempo.breaths, 1)
	assert_eq(tries.size(), 0, "no blow starts in a breath")
	assert_gt(_fight.body.pos.distance_to(target), from.distance_to(target), "he gave ground")
	var carry: float = 0.5  # n38: the suit's weight carries it a little past back_m
	assert_lte(_fight.body.pos.distance_to(target), 6.5 + carry, "to back_m, no farther")
	_step(110, target)  # 2.4 s at most, then he presses again
	assert_gt(tries.size(), 0, "the press is back")


func _hurt_end() -> int:
	return roundi(BossAttack.opt(BossAttack.opt_object(_table.tempo, "parade"), "hurt_end", 0.0))


func test_hurt_end_hits_end_the_breath() -> void:
	var target: Vector2 = Vector2(5.5, 0)
	_step(1, target)
	_blows(4)
	_step(5, target)
	assert_gt(_tempo.left, 0)
	assert_eq(_hurt_end(), 3, "the parade's row")
	for i: int in _hurt_end() - 1:
		_fight.body.hurt_tick = _tick + 1
		_step(1, target)
	assert_gt(_tempo.left, 0, "one hit short: still Rivet's turn")
	_fight.body.hurt_tick = _tick + 1
	_step(1, target)
	assert_eq(_tempo.left, 0, "the last one: he answers")
	assert_eq(_tempo.cut_short, 1)


func test_a_heavy_hit_is_followed_by_a_gloat_and_he_stands() -> void:
	var target: Vector2 = Vector2(5.5, 0)
	_step(1, target)
	_tempo.watch(1.0)
	_tempo.watch(0.8)  # a blow took 20 % of his health
	_fight.state = BossFight.State.IDLE
	assert_true(_tempo.breathing(_fight, true))
	assert_true(_tempo.gloating)
	assert_eq(_tempo.left, BossAttack.ticks(2.8) - 1)
	var from: Vector2 = _fight.body.pos
	_tempo.step_back(_fight, _fight.brain)
	assert_eq(_fight.body.pos, from, "he stands and crows")


func test_a_heavy_blow_is_the_last_beat_of_the_burst() -> void:
	_step(1, Vector2(5.5, 0))
	_fight.state = BossFight.State.IDLE
	_tempo.blow(true)
	assert_true(_tempo.breathing(_fight, true), "one heavy blow and he breathes")
	assert_false(_tempo.gloating, "it did not land: a breath, not a gloat")


func test_the_fight_has_an_arc() -> void:
	var least: Array[float] = []
	var most_blows: Array[float] = []
	for id: String in ["parade", "barrage", "last_stand"]:
		var breath: Array = BossAttack.opt_object(_table.tempo, id)["breath_s"]
		var burst: Array = BossAttack.opt_object(_table.tempo, id)["burst"]
		var lo: float = breath[0]
		var hi: float = burst[1]
		least.append(lo)
		most_blows.append(hi)
	assert_gt(least[0], least[1], "the parade teaches: longer breaths than the barrage")
	assert_gt(most_blows[1], most_blows[0], "the barrage presses longest")
	assert_lt(most_blows[2], most_blows[0], "on foot he counters: his own bursts are the shortest")


func test_a_light_hit_owes_nothing() -> void:
	_step(1, Vector2(5.5, 0))
	_tempo.watch(1.0)
	_tempo.watch(0.9)
	assert_false(_tempo.breathing(_fight, true))


func test_a_destroyed_rivet_gets_the_gloat_from_his_respawn() -> void:
	_step(1, Vector2(5.5, 0))
	_tempo.watch(0.3)
	_tempo.watch(0.0)
	assert_true(_tempo.breathing(_fight, false))
	var held: int = _tempo.left
	for i: int in 90:  # the death beat: the clock does not run
		assert_true(_tempo.breathing(_fight, false))
	assert_eq(_tempo.left, held)
	assert_true(_tempo.breathing(_fight, true))
	assert_eq(_tempo.left, held - 1)


func test_on_foot_he_keeps_his_own_answers_and_rhythm() -> void:
	_step(1, Vector2(5.5, 0))
	_fight.start(2)
	var moves: Array[StringName] = []
	for row: BossReactions.Row in _fight.brain.reactions.rows:
		moves.append(row.move)
	assert_eq(moves, [&"sabre_lunge"] as Array[StringName], "no megaphone or shield charge on foot")
	_blows(3)
	_fight.state = BossFight.State.IDLE
	assert_true(_tempo.breathing(_fight, true), "the general's burst is 2-3")


func test_a_rivet_who_keeps_away_gets_no_breath() -> void:
	_step(1, Vector2(5.5, 0))
	_blows(3)
	_fight.state = BossFight.State.IDLE
	assert_true(_tempo.breathing(_fight, true, 5.0))
	assert_false(_tempo.breathing(_fight, true, 9.6), "beyond far_m 9.5 he presses")
	assert_eq(_tempo.kept_away, 1)
	_tempo.watch(1.0)
	_tempo.watch(0.7)
	assert_true(_tempo.breathing(_fight, true, 30.0), "a gloat is his whatever the distance")


func test_shots_at_him_end_a_breath_like_hits() -> void:
	_step(1, Vector2(5.5, 0))
	_blows(3)
	_fight.state = BossFight.State.IDLE
	for i: int in _hurt_end() - 1:
		assert_true(_tempo.breathing(_fight, true, 5.0, true), "one short: he still breathes")
	assert_false(_tempo.breathing(_fight, true, 5.0, true), "the last: he answers")
	assert_eq(_tempo.cut_short, 1)
