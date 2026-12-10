extends GutTest
## Torque's grounding (TorqueGait, TorqueCard): beyond a prowl he bounds; every bound pushes off,
## rises and lands; the card walks at his own size.

const DT: float = SimClock.TICK_DT


func _run(g: TorqueGait, kind: TorqueGait.Kind, mps: float, ticks: int, span: float = 0.0) -> void:
	var at: Vector2 = Vector2.ZERO
	g.step(at, TorqueGait.Kind.PROWL)
	for i: int in ticks:
		at += Vector2.RIGHT * mps * DT
		g.step(at, kind, span)


func test_plan_splits_a_long_span_into_equal_bounds() -> void:
	assert_eq(TorqueGait.plan(TorqueGait.Kind.HOP, 3.2), Vector2(3.2, 0.45))
	assert_eq(TorqueGait.plan(TorqueGait.Kind.DART, 5.0), Vector2(2.5, 0.4 * 2.5 / 2.6))
	assert_eq(TorqueGait.plan(TorqueGait.Kind.DART, 0.5), Vector2(0.5, 0.4 * 0.3), "a short skip")
	assert_eq(TorqueGait.plan(TorqueGait.Kind.LEAP, 9.0), Vector2(9.0, 1.2), "one arc")
	assert_eq(TorqueGait.plan(TorqueGait.Kind.BOUND, 0.0), Vector2(2.4, 0.3 * 2.4 / 2.6))


func test_arc_is_zero_at_both_feet_and_full_in_the_middle() -> void:
	assert_almost_eq(TorqueGait.arc(0.0, 2.0, 0.4), 0.0, 0.0001)
	assert_almost_eq(TorqueGait.arc(1.0, 2.0, 0.4), 0.4, 0.0001)
	assert_almost_eq(TorqueGait.arc(3.0, 2.0, 0.4), 0.4, 0.0001, "the next bound")


func test_a_hop_pushes_off_rises_and_lands_planted() -> void:
	var g: TorqueGait = TorqueGait.new()
	_run(g, TorqueGait.Kind.HOP, 16.0, 6, 3.2)
	assert_eq(g.kind, TorqueGait.Kind.HOP)
	assert_almost_eq(g.lift_m, 0.45 * sin(PI * 0.5), 0.0001, "half way: the top")
	var first: TorqueGait.Event = g.marks[0]
	assert_eq(first.mark, TorqueGait.Mark.PUSH)
	g.step(Vector2.RIGHT * 1.6, TorqueGait.Kind.PROWL)
	assert_eq(g.kind, TorqueGait.Kind.PROWL)
	assert_eq(g.lift_m, 0.0, "down")
	var last: TorqueGait.Event = g.marks[g.marks.size() - 1]
	assert_eq(last.mark, TorqueGait.Mark.LAND)
	assert_lt(g.squash, 1.0, "the landing squashes him")
	for i: int in TorqueGait.PLANT_TICKS:
		g.step(Vector2.RIGHT * 1.6, TorqueGait.Kind.PROWL)
	assert_eq(g.squash, 1.0, "and he stands up again")


func test_a_dash_is_a_row_of_bounds_with_a_footfall_each() -> void:
	var g: TorqueGait = TorqueGait.new()
	_run(g, TorqueGait.Kind.BOUND, 20.0, 21)  # 7 m at 20 m/s: his dash
	var steps: int = 0
	for e: TorqueGait.Event in g.marks:
		steps += 1 if e.mark == TorqueGait.Mark.STEP else 0
	assert_eq(steps, 2, "7 m in 2.4 m bounds: two footfalls on the way")
	assert_eq(g.bounds, 2)
	assert_gt(g.lean, 0.0, "he leans the way he goes")


func test_a_shove_skids_and_never_lifts() -> void:
	var g: TorqueGait = TorqueGait.new()
	_run(g, TorqueGait.Kind.SHOVE, 9.0, 9)
	assert_eq(g.lift_m, 0.0)
	assert_lt(g.lean, 0.0, "shoved right, he leans back")
	var skids: int = 0
	for e: TorqueGait.Event in g.marks:
		skids += 1 if e.mark == TorqueGait.Mark.SKID else 0
	assert_eq(skids, 3, "a scuff every third tick")


func test_standing_still_is_never_a_move() -> void:
	var g: TorqueGait = TorqueGait.new()
	g.step(Vector2.ZERO, TorqueGait.Kind.PROWL)
	g.step(Vector2.ZERO, TorqueGait.Kind.DART, 3.0)
	assert_eq(g.kind, TorqueGait.Kind.PROWL, "a tell that does not travel stays on the ground")
	assert_true(g.marks.is_empty())


func test_the_fight_names_the_move() -> void:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2.ZERO)
	var moves: TorqueMoves = f.moves as TorqueMoves
	f.start()
	assert_eq(TorqueCard.move_of(f, moves), TorqueGait.Kind.PROWL)
	f.begin(spec.attacks[&"spin_kick"], Vector2(3, 0))
	assert_eq(TorqueCard.move_of(f, moves), TorqueGait.Kind.DART)
	assert_eq(TorqueCard.pose_row(f, TorqueGait.Kind.DART), 0, "the tell's draw-back row")
	f.begin(spec.attacks[&"wall_kick"], Vector2(8, 0))
	assert_eq(TorqueCard.move_of(f, moves), TorqueGait.Kind.LEAP, "no car: one leap")
	assert_eq(TorqueCard.pose_row(f, TorqueGait.Kind.HOP), 0)


func test_the_spin_whirls_through_its_live_window() -> void:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2.ZERO)
	f.start()
	f.begin(spec.attacks[&"spin_kick"], Vector2(1, 0))
	assert_eq(TorqueCard.drawn_facing(f), f.body.facing, "the tell faces Rivet")
	f.state = BossFight.State.ACTIVE
	f.t = f.attack.active / 3
	var turned: float = absf(TorqueCard.drawn_facing(f).angle_to(f.body.facing))
	assert_almost_eq(turned, PI, 0.01, "a third of the window: half a turn of one and a half")


func test_sideways_or_backwards_at_a_prowl_he_shuffles() -> void:
	var step: Vector2 = Vector2.RIGHT * 3.2 * DT
	assert_false(TorqueGait.shuffles(step, Vector2.RIGHT), "forwards: the walk")
	assert_true(TorqueGait.shuffles(step, Vector2.UP), "across his facing")
	assert_true(TorqueGait.shuffles(step, Vector2.LEFT), "backing off")
	assert_false(TorqueGait.shuffles(step * 0.1, Vector2.UP), "barely moving: no move at all")
	var g: TorqueGait = TorqueGait.new()
	_run(g, TorqueGait.Kind.SHUFFLE, 3.2, 20)
	assert_eq(g.kind, TorqueGait.Kind.SHUFFLE)
	assert_true(g.marks.is_empty(), "quiet feet: no dust")
	assert_lte(g.lift_m, 0.09)
	assert_eq(g.bounds, 1, "1.07 m in 0.55 m skips")
	assert_almost_eq(g.lean, 0.0, 0.0001, "his guard stays square to Rivet")


func test_broken_or_venting_he_doubles_over_and_between_phases_he_rears() -> void:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2.ZERO)
	f.start()
	assert_eq(TorqueCard.rest_row(f, false, -1), -1)
	assert_eq(TorqueCard.rest_row(f, true, -1), TorqueCard.TUCK, "venting")
	f.state = BossFight.State.DOWN
	assert_eq(TorqueCard.rest_row(f, false, 2), TorqueCard.TUCK, "broken")
	f.state = BossFight.State.TRANSITION
	assert_eq(TorqueCard.rest_row(f, false, -1), TorqueCard.REAR)
	assert_eq(
		TorqueCard.pose_row(f, TorqueGait.Kind.SHUFFLE), TorqueCard.TUCK, "the shuffle's guard"
	)


func test_forwards_at_speed_he_runs_in_low_bounds_and_a_fast_shuffle_lengthens() -> void:
	assert_false(TorqueGait.runs(Vector2.RIGHT * 3.2 * DT, Vector2.RIGHT), "a prowl walks")
	assert_true(TorqueGait.runs(Vector2.RIGHT * 7.5 * DT, Vector2.RIGHT), "his approach runs")
	assert_false(TorqueGait.runs(Vector2.RIGHT * 7.5 * DT, Vector2.UP), "sideways is the shuffle")
	var g: TorqueGait = TorqueGait.new()
	_run(g, TorqueGait.Kind.RUN, 7.5, 28)  # 3.5 m: two bounds of 1.7 m
	assert_eq(g.bounds, 2)
	assert_lte(g.lift_m, 0.16)
	var fast: TorqueGait = TorqueGait.new()
	_run(fast, TorqueGait.Kind.SHUFFLE, 7.5, 18)  # 2.25 m in skips of 7.5 x 0.15 = 1.125 m
	assert_eq(fast.bounds, 2, "nine ticks a skip, never the 0.55 m flutter")


func test_a_blow_flashes_through_its_live_window_and_a_little_after() -> void:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2.ZERO)
	f.start()
	assert_eq(TorqueStrikeFx.progress(f), -1.0, "no attack")
	f.begin(spec.attacks[&"jab"], Vector2(2, 0))
	assert_eq(TorqueStrikeFx.progress(f), -1.0, "a tell does not flash")
	f.state = BossFight.State.ACTIVE
	f.t = 3
	var whole: float = float(f.attack.active + TorqueStrikeFx.FADE_TICKS)
	assert_eq(TorqueStrikeFx.progress(f), 3.0 / whole)
	f.state = BossFight.State.RECOVER
	f.t = TorqueStrikeFx.FADE_TICKS
	assert_eq(TorqueStrikeFx.progress(f), 1.0, "the fade's last tick")
	f.t += 1
	assert_eq(TorqueStrikeFx.progress(f), -1.0)
	f.begin(spec.attacks[&"feint"], Vector2(2, 0))
	f.state = BossFight.State.ACTIVE
	assert_eq(TorqueStrikeFx.progress(f), -1.0, "a feint fires nothing")


func test_a_heavy_tell_charges_and_a_quick_one_does_not() -> void:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2.ZERO)
	f.start()
	f.begin(spec.attacks[&"jab"], Vector2(2, 0))
	f.t = 10
	assert_eq(TorqueStrikeFx.charging(f), 0.0, "quick")
	f.begin(spec.attacks[&"rivet_punch"], Vector2(2, 0))
	f.t = f.attack.windup / 2
	assert_eq(TorqueStrikeFx.charging(f), 0.5, "half way through the heavy tell")
	f.state = BossFight.State.ACTIVE
	assert_eq(TorqueStrikeFx.charging(f), 0.0, "the charge is the tell's")


func test_he_breathes_standing_and_not_in_a_bound() -> void:
	var quarter: int = roundi(TorqueCard.BREATH_S / SimClock.TICK_DT / 4.0)
	assert_eq(TorqueCard.breath(0, TorqueGait.Kind.PROWL), 1.0)
	var top: float = TorqueCard.breath(quarter, TorqueGait.Kind.PROWL)
	assert_almost_eq(top, 1.0 + TorqueCard.BREATH_K, 0.001, "a quarter period in: the top")
	assert_eq(TorqueCard.breath(quarter, TorqueGait.Kind.BOUND), 1.0)
