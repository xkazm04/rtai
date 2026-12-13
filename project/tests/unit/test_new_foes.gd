extends GutTest
## n39 foes: the flag, the table, the rows and the gauntlet's waves with the flag off and on.


func before_each() -> void:
	LaunchArgs.parse([])


func after_each() -> void:
	LaunchArgs.parse()


func test_the_flag_is_off_by_default_on_under_the_umbrella_and_its_own_off_wins() -> void:
	assert_false(NewFoes.on())
	LaunchArgs.parse(["--new-foes=on"])
	assert_true(NewFoes.on())
	LaunchArgs.parse(["--n39=on"])
	assert_true(NewFoes.on())
	LaunchArgs.parse(["--n39=on", "--new-foes=off"])
	assert_false(NewFoes.on())


func test_the_table_reads_clean_and_every_kind_has_a_row_everywhere() -> void:
	var table: NewFoeTable = NewFoeTable.from_table(
		DataTable.open(NewFoeTable.TABLE, NewFoeTable.SCHEMA)
	)
	assert_eq(table.errors, [] as Array[String])
	var roster: EnemyRoster = EnemyRoster.shipped(EnemyRoster.TABLE, true)
	for id: StringName in NewFoes.KINDS:
		var arch: EnemyRoster.Archetype = roster.archetype(id)
		assert_eq(arch.id, id)
		assert_true(arch.explicit_spawn and arch.body == &"robot", "%s is a machine" % id)
		assert_true(arch.weapon.melee and arch.alt_weapon != null, "%s has two attacks" % id)
		assert_gt(table.row(id).ticks("parry_stagger_s"), SimClock.TICK_RATE, "a real window")
		assert_true(StanceTable.shipped().foes.has(id), "%s has a stance row" % id)
	assert_gt(table.row(NewFoes.POUNCER).ticks("crouch_s"), 30, "a tell a player can read")
	assert_gt(table.row(NewFoes.WINCH).ticks("windup_s"), 30)
	assert_gt(table.row(NewFoes.LOBBER).ticks("windup_s"), 30)


func test_the_default_waves_never_hold_a_new_kind() -> void:
	var composer: GauntletComposer = GauntletComposer.shipped(RngRegistry.new(5))
	for wave: int in range(1, 31):
		for id: StringName in composer.compose(wave):
			assert_false(NewFoes.is_kind(id), "wave %d" % wave)


func test_the_flag_gives_them_places_and_keeps_the_wave_its_size() -> void:
	var composer: GauntletComposer = GauntletComposer.shipped(RngRegistry.new(5))
	var base: Array[Array] = []
	for wave: int in range(1, 15):
		base.append(composer.compose(wave))
	LaunchArgs.parse(["--new-foes=on"])
	for wave: int in range(1, 15):
		var roster: Array[StringName] = composer.compose(wave)
		var plan: Array[StringName] = NewFoeWaves.plan(wave)
		assert_eq(roster.size(), base[wave - 1].size(), "wave %d size" % wave)
		if wave % composer.boss_every == 0:
			assert_eq(roster, base[wave - 1], "a boss wave is left alone (wave %d)" % wave)
			continue
		for id: StringName in NewFoes.KINDS:
			assert_eq(roster.count(id), plan.count(id), "wave %d %s" % [wave, id])
	assert_eq(NewFoeWaves.plan(1), [] as Array[StringName])
	assert_eq(NewFoeWaves.plan(2), [NewFoes.POUNCER, NewFoes.POUNCER] as Array[StringName])
	assert_eq(NewFoeWaves.plan(3), [NewFoes.WINCH] as Array[StringName])
	assert_eq(NewFoeWaves.plan(4), [NewFoes.LOBBER] as Array[StringName])
	var first_snap: Array[StringName] = [NewFoes.SNAPPER, NewFoes.POUNCER, NewFoes.POUNCER]
	assert_eq(NewFoeWaves.plan(6), first_snap, "the snapper is met beside a pair to roll from")
	assert_eq(NewFoeWaves.plan(8), [NewFoes.POUNCER, NewFoes.POUNCER, NewFoes.WINCH])
	assert_eq(NewFoeWaves.plan(9), [NewFoes.WINCH, NewFoes.LOBBER, NewFoes.SNAPPER], "three units")
	assert_eq(NewFoeWaves.plan(40).size(), NewFoeWaves.MAX_NEW)


func test_each_kind_arrives_with_the_company_its_question_needs() -> void:
	var roster: EnemyRoster = EnemyRoster.shipped(EnemyRoster.TABLE, true)
	for id: StringName in NewFoeWaves.MELEE:
		assert_true(roster.archetype(id).weapon.melee, "%s is a melee kind" % id)
	assert_false(roster.archetype(NewFoeWaves.GUN_KIND).weapon.melee)
	LaunchArgs.parse(["--new-foes=on"])
	for seed: int in [1, 5, 9]:
		var composer: GauntletComposer = GauntletComposer.shipped(RngRegistry.new(seed))
		for wave: int in range(2, 15):
			var got: Array[StringName] = composer.compose(wave)
			var melee: int = 0
			var guns: int = 0
			for id: StringName in got:
				melee += int(NewFoeWaves.MELEE.has(id))
				guns += int(not NewFoeWaves.MELEE.has(id) and not NewFoes.is_kind(id))
			var where: String = "seed %d wave %d: %s" % [seed, wave, got]
			assert_ne(got.count(NewFoes.POUNCER), 1, "pouncers come in pairs, " + where)
			if got.has(NewFoes.WINCH):
				assert_gte(melee, NewFoeWaves.LINE, "a line for the winch, " + where)
			if got.has(NewFoes.LOBBER):
				assert_gte(guns, NewFoeWaves.GUNS, "gunmen with the lobber, " + where)


func test_a_kill_pays_the_kinds_own_tier_under_the_flag() -> void:
	var composer: GauntletComposer = GauntletComposer.shipped(RngRegistry.new(5))
	assert_false(composer.scoring_tiers().has(NewFoes.WINCH), "flag off: the tiers as they were")
	LaunchArgs.parse(["--new-foes=on"])
	var tiers: Dictionary[StringName, int] = composer.scoring_tiers()
	var roster: EnemyRoster = EnemyRoster.shipped(EnemyRoster.TABLE, true)
	for id: StringName in NewFoes.KINDS:
		assert_eq(tiers[id], roster.archetype(id).tier, "%s pays its enemies.json tier" % id)
	assert_gt(tiers[NewFoes.WINCH], tiers[&"patrol_cop"])


func test_a_roster_with_a_boss_is_never_touched() -> void:
	LaunchArgs.parse(["--new-foes=on"])
	var roster: Array[StringName] = [GauntletComposer.BOSS, &"patrol_cop", &"patrol_cop"]
	assert_eq(NewFoeWaves.mix(roster, 7), roster)


func test_the_card_draws_the_pose_the_brain_is_in() -> void:
	var card: NewFoeCard = autofree(NewFoeCard.new())
	card.kind = NewFoes.POUNCER
	var h: Fighter = Fighter.make(Fighter.Kind.GUARD, 7, Vector2.ZERO, 4.0)
	var brain: PouncerBrain = PouncerBrain.new()
	brain.row = NewFoeTable.shipped().row(NewFoes.POUNCER)
	assert_eq(card.row_of(h, brain, 100, false), 0, "standing")
	assert_true(card.row_of(h, brain, 100, true) in [1, 2], "walking")
	brain.pose = NewFoeBrain.TELL_A
	assert_eq(card.row_of(h, brain, 100, false), 4)
	brain.pose = NewFoeBrain.STRIKE_A
	assert_eq(card.row_of(h, brain, 100, false), 5)
	brain.pose = NewFoeBrain.STAGGER
	assert_eq(card.row_of(h, brain, 100, false), NewFoeCard.ROW_HIT)
	brain.pose = NewFoeBrain.RECOVER
	assert_eq(card.row_of(h, brain, 100, false), 4, "the pouncer rests folded low")
	brain.begin(PouncerBrain.P_LEAP, 100, 20)
	assert_eq(card.lift_px(brain, 100), 0.0)
	assert_gt(card.lift_px(brain, 110), 20.0, "in the air at mid leap")
	brain.begin(PouncerBrain.P_CROUCH, 100, 42)
	brain.pose = NewFoeBrain.TELL_A
	assert_eq(card.lock_shake(brain, 105), 0.0, "still while the aim follows")
	assert_ne(card.lock_shake(brain, 140), 0.0, "the springs tremble once it is locked")
	assert_false(card.locked(brain, 105), "no glint while the aim follows")
	assert_true(card.locked(brain, 140), "the glint marks the lock")
	brain.pose = NewFoeBrain.TELL_B
	assert_false(card.locked(brain, 140), "only the long attacks lock")


func test_each_blow_has_a_sound_on_the_tick_it_is_let_go() -> void:
	var roster: EnemyRoster = EnemyRoster.shipped(EnemyRoster.TABLE, true)
	var h: Fighter = Fighter.make(Fighter.Kind.GUARD, 7, Vector2.ZERO, 8.0)
	var mind: SquadMind = SquadMind.new(h, roster.archetype(NewFoes.WINCH), roster)
	var brain: WinchBrain = NewFoes.brain_of(mind) as WinchBrain
	mind.agent.shot_tick = 50
	brain.phase = WinchBrain.P_THROW
	assert_eq(NewFoeSound.released(mind, 49, 50), NewFoeSound.THROW)
	assert_eq(NewFoeSound.released(mind, 50, 51), &"", "once, not every tick after")
	brain.phase = NewFoeBrain.P_RECOVER
	assert_eq(NewFoeSound.released(mind, 49, 50), NewFoeSound.PUNCH)
	var cues: DataTable = DataTable.open("res://data/tables/audio_cues.json", "gtai.audio-cues/1")
	assert_true(cues.ok())
	var ids: Array = cues.array(cues.raw, "cues").map(func(c: Dictionary) -> String: return c["id"])
	var own: Array[StringName] = [NewFoeSound.LEAP, NewFoeSound.RAKE, NewFoeSound.THROW]
	own.append_array([NewFoeSound.PUNCH, NewFoeSound.LOB, NewFoeSound.SWAT])
	var seen: Dictionary[StringName, bool] = {}
	for cue: StringName in own:
		assert_true(ids.has(String(cue)), "%s is a shipped cue" % cue)
		assert_false(seen.has(cue), "%s is no other blow's cue" % cue)
		seen[cue] = true
	for cue: StringName in [&"foe_claw", &"foe_warden", &"foe_shield"]:
		assert_false(own.has(cue), "no blow of theirs plays another kind's cue (%s)" % cue)
