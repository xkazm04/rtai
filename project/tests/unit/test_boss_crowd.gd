extends GutTest
## n39 unify round 2: the hug telemetry (BossCrowd) and the human bot's guard lead
## (BossBotRead.lead).


func after_each() -> void:
	LaunchArgs.parse()


func _fight(flags: PackedStringArray) -> BossFight:
	LaunchArgs.parse(flags)
	var spec: BossSpec = BossSpec.shipped(&"torque")
	var rng: RngRegistry = RngRegistry.new(5)
	var f: BossFight = BossFight.new(spec, rng.stream(spec.rng), Vector2.ZERO)
	f.moves.bind(f, rng)
	f.brain = BossBrain.enrol(f, rng.stream(spec.rng))
	f.start()
	f.body.facing = Vector2.RIGHT
	return f


func test_the_crowd_meter_counts_the_hug_and_the_hits_from_behind() -> void:
	var f: BossFight = _fight(["--boss-brain=on", "--boss=torque"])
	var r: Fighter = Fighter.make(Fighter.Kind.BOSS, 901, Vector2(-1.2, 0.0), 10.0)
	var c: BossCrowd = BossCrowd.new()
	for i: int in 10:
		f.body.hurt_tick = i if i < 4 else 3
		c.step(f, r)
	r.pos = Vector2(1.2, 0.0)
	for i: int in 10:
		c.step(f, r)
	r.pos = Vector2(9.0, 0.0)
	f.body.hurt_tick = 50
	for i: int in 20:
		c.step(f, r)
	var t: Dictionary = c.telemetry(40)
	var hug: float = t["hug_share"]
	var back: float = t["hug_behind_share"]
	var hits: int = t["hit_ticks"]
	var hits_back: int = t["hit_ticks_behind"]
	assert_almost_eq(hug, 0.5, 0.001)
	assert_almost_eq(back, 0.25, 0.001)
	assert_eq(hits, 5)
	assert_eq(hits_back, 4)


func test_a_persons_guard_lead_is_rolled_per_tell_and_the_perfect_bot_has_none() -> void:
	var f: BossFight = _fight(["--boss-brain=on", "--boss=torque"])
	assert_eq(BossBotRead.lead(null, f), 0)
	var human: BossBotRead = BossBotRead.new(RngRegistry.new(9).stream(&"boss_bot"))
	assert_eq(BossBotRead.lead(human, f), 0, "no tell seen yet")
	var seen: Dictionary[int, bool] = {}
	for i: int in 200:
		f.state = BossFight.State.IDLE
		human.see(f)
		f.state = BossFight.State.WINDUP
		human.see(f)
		var lead: int = BossBotRead.lead(human, f)
		assert_between(lead, BossBotRead.GUARD_EARLY.x, BossBotRead.GUARD_EARLY.y)
		seen[lead] = true
	assert_eq(seen.size(), BossBotRead.GUARD_EARLY.y - BossBotRead.GUARD_EARLY.x + 1)
