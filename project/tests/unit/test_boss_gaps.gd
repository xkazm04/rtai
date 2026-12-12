extends GutTest
## n38 core: BossGaps, the owner's gaps 2 and 4 as numbers (idle in reach, lost target, lock).

var f: BossFight
var rivet: Fighter
var near_m: float = 0.0
var far_m: float = 0.0


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	f = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), Vector2.ZERO)
	f.state = BossFight.State.IDLE
	rivet = Fighter.make(Fighter.Kind.RIVET, 1, Vector2.ZERO, 100)
	var top: float = 0.0
	near_m = INF
	for id: StringName in spec.phases[0].attacks:
		var a: BossAttack = spec.attacks[id]
		top = maxf(top, a.max_m)
		near_m = minf(near_m, maxf(a.min_m, 0.0) + 0.1)
	far_m = top + 5.0


func test_reach_is_the_phase_attacks_bands() -> void:
	assert_true(BossGaps.in_reach(f, near_m))
	assert_false(BossGaps.in_reach(f, far_m))


func test_standing_in_reach_counts_idle_and_moving_does_not() -> void:
	var g: BossGaps = BossGaps.new()
	rivet.pos = Vector2(near_m, 0.0)
	for i: int in 10:
		g.step(f, rivet)
	for i: int in 10:
		f.body.pos.x -= 0.05  # 3 m/s
		g.step(f, rivet)
	assert_eq(g.free_in, 20)
	assert_eq(g.idle_in, 10)
	var share: float = g.telemetry()["idle_in_reach"]
	assert_almost_eq(share, 0.5, 0.001)


func test_a_blow_is_not_free_time() -> void:
	var g: BossGaps = BossGaps.new()
	rivet.pos = Vector2(near_m, 0.0)
	f.state = BossFight.State.RECOVER
	for i: int in 10:
		g.step(f, rivet)
	assert_eq(g.free_in + g.free_out, 0)


func test_out_of_reach_and_not_closing_is_lost() -> void:
	var g: BossGaps = BossGaps.new()
	rivet.pos = Vector2(far_m, 0.0)
	for i: int in 6:
		g.step(f, rivet)  # stands: lost
	for i: int in 6:
		f.body.pos.x += 0.05  # walks at him at 3 m/s
		g.step(f, rivet)
	assert_eq(g.free_out, 12)
	assert_eq(g.lost_out, 6)


func test_a_stream_of_hits_without_a_tell_is_one_lock() -> void:
	var g: BossGaps = BossGaps.new()
	rivet.pos = Vector2(near_m, 0.0)
	g.step(f, rivet)
	for i: int in 200:  # a hit every 20 ticks for 200 ticks
		if i % 20 == 0:
			f.body.hp -= 1.0
		g.step(f, rivet)
	f.state = BossFight.State.WINDUP  # he answers
	g.step(f, rivet)
	assert_eq(g.lock_longest, 180)
	assert_eq(g.locks_over_2s, 1)
	var lock_s: float = g.telemetry()["longest_lock_s"]
	assert_almost_eq(lock_s, 3.0, 0.001)


func test_hits_far_apart_are_separate() -> void:
	var g: BossGaps = BossGaps.new()
	g.step(f, rivet)
	for i: int in 200:
		if i % 40 == 0:
			f.body.hp -= 1.0
		g.step(f, rivet)
	assert_eq(g.lock_longest, 0)
	assert_eq(g.locks_over_2s, 0)


func test_the_brain_sees_a_shot_from_the_stage_count() -> void:
	var b: BossBrain = BossBrain.new(f, RngRegistry.new(3).stream(&"t"))
	var seen: Array[bool] = []
	for fired: int in [0, 0, 1, 1, 3, 3]:  # a GunHand-less Gloria: only the stage counts
		b.seen.shooting = false  # what RivetRead saw (nothing)
		b._shot(fired)
		seen.append(b.seen.shooting)
	assert_eq(seen, [false, false, true, false, true, false] as Array[bool])
	assert_eq(b.shots_seen, 2)


func test_rounds_from_out_of_reach_are_a_chase_not_a_lock() -> void:
	var g: BossGaps = BossGaps.new()
	rivet.pos = Vector2(far_m, 0.0)
	g.step(f, rivet)
	for i: int in 200:
		if i % 20 == 0:
			f.body.hp -= 1.0
		g.step(f, rivet)
	assert_eq(g.lock_longest, 0)
	assert_eq(g.locks_over_2s, 0)


func test_why_idle_names_the_gap_the_cooldown_or_a_free_row() -> void:
	f.brain = BossBrain.new(f, RngRegistry.new(3).stream(&"t"))
	f.t = 0
	assert_eq(BossGaps.why_idle(f, near_m), &"gap" if BossPicker.gap(f) > 0 else &"free")
	f.t = 100000
	assert_eq(BossGaps.why_idle(f, near_m), &"free")
	for id: StringName in f.spec.phases[0].attacks:
		f.ready_at[id] = f.now() + 600
	assert_eq(BossGaps.why_idle(f, near_m), &"cooldown")


func test_idle_ticks_are_split_by_why() -> void:
	var g: BossGaps = BossGaps.new()
	rivet.pos = Vector2(near_m, 0.0)
	f.t = 100000
	for i: int in 5:
		g.step(f, rivet)
	assert_eq(g.idle_why[&"free"] + g.idle_why[&"held"], 5)
	assert_eq(g.idle_in, 5)


func test_a_held_pick_is_told_from_a_free_one() -> void:
	f.brain = BossBrain.new(f, RngRegistry.new(3).stream(&"t"))
	f.t = 100000
	assert_eq(BossGaps.why_idle(f, near_m), &"free")
	f.brain.mover.hold = true
	assert_eq(BossGaps.why_idle(f, near_m), &"held")
