extends GutTest
## n39 impact, round 2: nobody has heard the mix, so it is checked. Every contact row declares
## the cues the game already plays on it (base_cues) beside its own; no tick of any contact
## stacks more than ImpactSound.MAX_PER_TICK cues, nor more than two plays of one sample; a
## delayed layer waits for its tick (a held frame stops the ticks); the layer itself never asks
## for more than OWN_PER_TICK cues in a tick.

const SAME_SAMPLE_MAX: int = 2

var _played: Array[StringName] = []


func before_each() -> void:
	_played.clear()
	ImpactFlag.mode = &"on"


func after_each() -> void:
	ImpactFlag.mode = &""


func _arena() -> CombatArena:
	var bus: EventBus = autofree(EventBus.new())
	var rng: RandomNumberGenerator = RngRegistry.new(3).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), bus, rng)
	arena.duel = Duel.make(true, false)
	return arena


func _record(arena: CombatArena) -> void:
	ImpactSound.offer(
		arena, func(id: StringName, _at: Vector2, _t: int) -> void: _played.append(id)
	)


func test_every_cue_a_row_names_is_a_cue_and_has_a_delay() -> void:
	var audio: AudioTables = AudioTables.shipped()
	var t: ImpactTable = ImpactTable.shipped()
	assert_true(t.errors.is_empty(), ", ".join(t.errors))
	for id: StringName in t.rows:
		var row: ImpactTable.Row = t.rows[id]
		assert_eq(row.cue_delays.size(), row.cues.size(), String(id))
		for cue: StringName in row.cues + row.base_cues:
			assert_true(audio.cues.has(cue), "%s names the cue %s" % [id, cue])


func test_no_tick_of_any_contact_stacks_more_than_three_cues() -> void:
	var audio: AudioTables = AudioTables.shipped()
	var t: ImpactTable = ImpactTable.shipped()
	for id: StringName in t.rows:
		var row: ImpactTable.Row = t.rows[id]
		var delays: Array[int] = [0]
		delays.append_array(row.cue_delays)
		for delay: int in delays:
			var n: int = ImpactSound.stack(row, delay)
			assert_lte(n, ImpactSound.MAX_PER_TICK, "%s, %d ticks in" % [id, delay])
			var samples: Dictionary[String, int] = {}
			var ids: Array[StringName] = []
			if delay == 0:
				ids.append_array(row.base_cues)
			for i: int in row.cues.size():
				if row.cue_delays[i] == delay:
					ids.append(row.cues[i])
			for cue: StringName in ids:
				var sample: String = audio.cues[cue].sound
				samples[sample] = samples.get(sample, 0) + 1
				assert_lte(samples[sample], SAME_SAMPLE_MAX, "%s stacks %s" % [id, sample])


func test_the_big_beats_keep_their_low_layer_for_the_frame_the_hold_releases() -> void:
	var t: ImpactTable = ImpactTable.shipped()
	for id: StringName in [ClashWatch.PERFECT, ClashWatch.RIPOSTE]:
		var row: ImpactTable.Row = t.rows[id]
		assert_eq(row.cues.size(), 2)
		assert_eq(row.cue_delays[0], 0, "the bright layer on the contact")
		assert_eq(row.cue_delays[1], 1, "the weight as time resumes")


func test_a_delayed_cue_waits_for_its_tick() -> void:
	var arena: CombatArena = _arena()
	_record(arena)
	var s: ImpactSound = ImpactSound.new()
	var row: ImpactTable.Row = ImpactTable.shipped().rows[ClashWatch.PERFECT]
	arena.tick = 40
	assert_eq(s.play(arena, row, Vector2.ZERO), 1)
	assert_eq(_played, [row.cues[0]] as Array[StringName])
	s.step(arena)  # the frame is held: the tick has not moved
	s.step(arena)
	assert_eq(_played.size(), 1)
	arena.tick = 41
	s.step(arena)
	assert_eq(_played, row.cues)
	assert_true(s.late.is_empty())


func test_the_layer_never_asks_for_more_than_two_cues_in_a_tick() -> void:
	var arena: CombatArena = _arena()
	_record(arena)
	var s: ImpactSound = ImpactSound.new()
	var t: ImpactTable = ImpactTable.shipped()
	arena.tick = 10
	for id: StringName in [ClashWatch.PERFECT, ClashWatch.BREAK_BOSS, ClashWatch.ANSWER]:
		@warning_ignore("return_value_discarded")
		s.play(arena, t.rows[id], Vector2.ZERO)
	assert_eq(_played.size(), ImpactSound.OWN_PER_TICK)
	assert_eq(s.refused, 1)
	arena.tick = 11  # a new tick: the perfect's low layer is due and plays
	s.step(arena)
	assert_eq(_played.size(), ImpactSound.OWN_PER_TICK + 1)


func test_a_perfect_parry_s_tick_as_the_stage_plays_it() -> void:
	var arena: CombatArena = _arena()
	var all: Array[StringName] = []
	var rec: Callable = func(id: StringName, _at: Vector2, _t: int) -> void: all.append(id)
	StanceSound.attach(arena, rec)  # the game's own: the parry's ring
	ImpactSound.offer(arena, rec)
	var d: BossDefence = BossDefence.new(BossDefenceTable.shipped().rows[&"torque"], 7)
	arena.duel.brace = d.absorb
	var host: Node2D = autofree(Node2D.new())
	var fx: ImpactFx = ImpactFx.attach(host, arena, 48.0)
	fx.watch.bind()
	var foe: Fighter = arena.spawn_guard(Vector2(2.0, 0.0))
	foe.kind = Fighter.Kind.BOSS
	foe.brain_owned = true
	arena.tick = 40
	d.earned = 40
	arena.duel.stance.tally.note_parry(foe, 40)
	arena.duel.parried.emit(Vector2(1.0, 0.0), Vector2.RIGHT)
	var row: ImpactTable.Row = fx.table.rows[ClashWatch.PERFECT]
	assert_eq(all.size(), ImpactSound.stack(row, 0), "what the table declares is what plays")
	assert_lte(all.size(), ImpactSound.MAX_PER_TICK)
	assert_true(all.has(&"stance_parry"))


func test_a_wreck_s_cues_are_quiet_and_rare() -> void:
	var audio: AudioTables = AudioTables.shipped()
	var t: ImpactTable = ImpactTable.shipped()
	var loudest_hit: float = audio.cues[&"melee_claw"].gain_db
	for id: StringName in [&"wreck_thud", &"wreck_sputter", &"wreck_short", &"wreck_plate"]:
		for cue: StringName in t.rows[id].cues:
			var row: AudioCue = audio.cues[cue]
			assert_lt(row.gain_db, loudest_hit, "%s sits under the claw's own knock" % cue)
			assert_gte(row.cooldown_ticks, 6, "%s cannot chatter" % cue)
			assert_lte(row.priority, 2, "%s never steals a voice from a hit" % cue)
