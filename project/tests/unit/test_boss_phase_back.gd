extends GutTest
## n39 unify round 4: a death gives the boss back the hp his phase began at (the stack only).


func after_each() -> void:
	LaunchArgs.parse()


func _fight(flags: PackedStringArray, phase: int = 0) -> BossFight:
	LaunchArgs.parse(flags)
	var spec: BossSpec = BossSpec.shipped(&"king")
	var rng: RngRegistry = RngRegistry.new(5)
	var f: BossFight = BossFight.new(spec, rng.stream(spec.rng), Vector2.ZERO)
	f.moves.bind(f, rng)
	f.start(phase)
	return f


func test_a_death_gives_back_the_first_phase_whole() -> void:
	var f: BossFight = _fight(["--duel-stack=on"])
	var full: float = f.body.hp
	f.body.hp = full * 0.8
	var back: BossPhaseBack = BossPhaseBack.new()
	assert_true(back.apply(f))
	assert_almost_eq(f.body.hp, full, 0.01)
	assert_eq(back.resets, 1)
	assert_almost_eq(back.given, 0.2, 0.001)
	assert_false(back.apply(f), "nothing to give at full hp")


func test_a_later_phase_comes_back_to_its_own_line_not_further() -> void:
	var f: BossFight = _fight(["--n39=on"], 1)
	var start: float = f.spec.hp * f.spec.phases[1].hp_below
	f.body.hp = start - 10.0
	assert_true(BossPhaseBack.new().apply(f))
	assert_almost_eq(f.body.hp, start, 0.01, "his phase's hp, never the phase before")


func test_a_crossed_line_or_a_down_boss_stays_as_it_is() -> void:
	var f: BossFight = _fight(["--duel-stack=on"])
	var line: float = f.spec.hp * f.spec.phases[1].hp_below
	f.body.hp = line
	assert_false(BossPhaseBack.new().apply(f), "held at the next line: the change is pending")
	f.body.hp = line + 5.0
	f.state = BossFight.State.TRANSITION
	assert_false(BossPhaseBack.new().apply(f), "changing phase")
	f.state = BossFight.State.DEFEATED
	f.body.hp = 0.0
	assert_false(BossPhaseBack.new().apply(f), "a defeated boss stays down")


func test_the_base_keeps_his_damage() -> void:
	for flags: PackedStringArray in [[], ["--boss-brain=on"], ["--n39=on", "--duel-stack=off"]]:
		var f: BossFight = _fight(flags)
		f.body.hp *= 0.5
		var hp: float = f.body.hp
		assert_false(BossPhaseBack.new().apply(f), "%s" % [flags])
		assert_eq(f.body.hp, hp)


func test_the_respawn_carries_it_and_the_meter_reports_it() -> void:
	var f: BossFight = _fight(["--duel-stack=on"])
	f.brain = BossBrain.enrol(f, RngRegistry.new(5).stream(f.spec.rng))
	assert_not_null(f.brain.respawn.back)
	var t: Dictionary = BossMeter.new().telemetry(f.brain)
	var resets: int = t["phase_resets"]
	var given: float = t["hp_given_back"]
	assert_eq(resets, 0)
	assert_eq(given, 0.0)
