extends GutTest
## Krump's grounding (KrumpGait, n37): the legs cycle by the metres covered over the drawn stride,
## a stop brings the lifted foot down, a dash is in the air and lands in a plant, and the meter
## says how much of the travel the pose explains (against the old view's 0.55 m a frame).

const DT: float = SimClock.TICK_DT

var _table: KrumpTable = KrumpTable.shipped()
var _facing: Vector2 = Vector2.RIGHT


func before_each() -> void:
	_facing = Vector2.RIGHT


func _suit() -> KrumpGait:
	return KrumpGait.new().setup(_table.gait_suit)


## Walks `g` along +x at `mps` for `ticks`, facing `_facing`; returns where it ended.
func _go(g: KrumpGait, from: Vector2, mps: float, ticks: int, air: bool) -> Vector2:
	var at: Vector2 = from
	for i: int in ticks:
		at += Vector2.RIGHT * mps * DT
		g.step(at, _facing, air)
	return at


func test_the_suit_strides_what_the_sheet_draws() -> void:
	assert_eq(_suit().stride_m, 1.3)
	assert_eq(_suit().drawn_m, 1.3, "measured from the sheet at 8 m a cell")
	assert_eq(KrumpGait.new().setup(_table.gait_general).stride_m, 0.68)


func test_one_walk_cycle_covers_four_strides_of_ground() -> void:
	var g: KrumpGait = _suit()
	g.step(Vector2.ZERO, Vector2.RIGHT, false)
	var at: Vector2 = _go(g, Vector2.ZERO, 4.6, 60, false)
	assert_almost_eq(at.x, 4.6, 0.001)
	assert_almost_eq(g.cycles, 4.6 / (1.3 * 4.0), 0.001)
	assert_almost_eq(g.metres_per_cycle(), 5.2, 0.001)
	assert_eq(g.frame(), 3, "4.6 m at 1.3 m a frame: the fourth frame")
	assert_eq(g.pose, KrumpGait.Pose.STEP)


func test_a_footfall_is_an_event_on_each_contact_frame() -> void:
	var g: KrumpGait = _suit()
	g.step(Vector2.ZERO, Vector2.RIGHT, false)
	var falls: Array[Vector2] = []
	var at: Vector2 = Vector2.ZERO
	for i: int in 120:  # 9.2 m: contacts at 2.6, 5.2 and 7.8 m
		at += Vector2.RIGHT * 4.6 * DT
		g.step(at, Vector2.RIGHT, false)
		for k: int in g.events.size():
			if g.events[k] == KrumpGait.Event.FOOT:
				falls.append(g.events_at[k])
	assert_eq(falls.size(), 3)
	assert_almost_eq(falls[0].x, 2.6, 0.08)
	assert_almost_eq(absf(falls[0].y), 0.9, 0.001, "on its track, to one side")
	assert_almost_eq(falls[0].y, -falls[1].y, 0.001, "the feet alternate")


func test_backing_off_runs_the_cycle_backwards_in_shorter_steps() -> void:
	var g: KrumpGait = _suit()
	_facing = Vector2.LEFT
	g.step(Vector2.ZERO, Vector2.LEFT, false)
	@warning_ignore("return_value_discarded")
	_go(g, Vector2.ZERO, 3.0, 13, false)  # 0.65 m backwards
	# 0.65 m at 1.3 x 0.6 m a frame = 0.833 frames back from 0
	assert_almost_eq(g.phase, 4.0 - 0.65 / (1.3 * 0.6), 0.001)
	assert_eq(g.frame(), 3)


func test_a_stop_brings_the_lifted_foot_down() -> void:
	var g: KrumpGait = _suit()
	g.step(Vector2.ZERO, Vector2.RIGHT, false)
	var at: Vector2 = _go(g, Vector2.ZERO, 4.6, 20, false)  # 1.53 m: frame 1
	assert_eq(g.frame(), 1, "a passing pose: one foot in the air")
	var fell: int = 0
	for i: int in KrumpGait.SETTLE_TICKS:
		g.step(at, Vector2.RIGHT, false)
		fell += g.events.size()
	assert_eq(g.pose, KrumpGait.Pose.STAND)
	assert_eq(g.frame(), 2, "the next contact pose")
	assert_eq(fell, 1, "one footfall as it lands")
	assert_almost_eq(g.bob(), 0.0, 0.001)


func test_a_dash_is_in_the_air_and_lands_in_a_plant() -> void:
	var g: KrumpGait = _suit()
	g.step(Vector2.ZERO, Vector2.RIGHT, false)
	var at: Vector2 = _go(g, Vector2.ZERO, 17.0, 10, true)
	assert_eq(g.pose, KrumpGait.Pose.AIR)
	assert_eq(g.lift, 1.0, "full lift after rise_s (5 ticks)")
	assert_eq(g.cycles, 0.0, "no leg cycle in the air")
	assert_gt(g.lean, 0.8, "into the push")
	g.step(at, Vector2.RIGHT, false)
	assert_eq(g.pose, KrumpGait.Pose.SKID)
	assert_eq(g.plant, 1.0)
	assert_eq(g.events[0], KrumpGait.Event.LAND)
	assert_eq(g.frame() % 2, 0, "both feet down")
	for i: int in 18:  # skid_s 0.3 = 18 ticks
		g.step(at, Vector2.RIGHT, false)
	assert_eq(g.pose, KrumpGait.Pose.STAND)
	assert_eq(g.lift, 0.0)
	assert_lt(g.lean, 0.0, "back on his heels through the brake")


func test_the_meter_calls_the_old_view_a_slide_and_the_new_one_grounded() -> void:
	var now: KrumpGait = _suit()
	var was: KrumpGait = KrumpMoves._old_gait(_table.gait_suit)
	for g: KrumpGait in [now, was]:
		g.step(Vector2.ZERO, Vector2.RIGHT, false)
		var at: Vector2 = _go(g, Vector2.ZERO, 4.6, 60, false)
		@warning_ignore("return_value_discarded")
		_go(g, at, 17.0, 30, true)
	assert_eq(now.moving, 90)
	assert_eq(now.grounded, 90)
	var share: float = now.telemetry()["slide_share"]
	assert_eq(share, 0.0)
	assert_eq(
		was.grounded, 0, "0.55 m a frame under a 1.3 m stride, and a dash walked at 31 frames/s"
	)
	share = was.telemetry()["slide_share"]
	assert_eq(share, 1.0)
	assert_almost_eq(was.metres_per_cycle(), 2.2, 0.001)


func test_a_teleport_is_not_travel() -> void:
	var g: KrumpGait = _suit()
	g.step(Vector2.ZERO, Vector2.RIGHT, false)
	g.step(Vector2(30, 0), Vector2.RIGHT, false)
	assert_eq(g.moving, 0)
	assert_eq(g.pose, KrumpGait.Pose.STAND)


func test_the_moves_step_the_gait_and_swap_it_at_the_eject() -> void:
	var spec: BossSpec = BossSpec.shipped(&"krump")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), Vector2(10, 0))
	f.start(0)
	var m: KrumpMoves = f.moves as KrumpMoves
	var r: float = CombatTuning.shipped().rivet["radius_m"]
	for i: int in 30:
		@warning_ignore("return_value_discarded")
		f.step(i + 1, Vector2(-20, 0), r)
	assert_gt(m.gait.moving, 0, "he walked toward Rivet")
	assert_eq(m.gait.stride_m, 1.3)
	assert_true(m.telemetry().has("gait"))
	f.start(2)
	assert_eq(m.gait.stride_m, 0.68, "the general's own stride")
	assert_false(m.gait_was.airs)
