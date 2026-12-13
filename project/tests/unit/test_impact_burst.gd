extends GutTest
## n39 impact: fx_impact.json loads, and a burst is a fixed function of its row and age: sparks
## stay inside their cone and reach and die, chips land inside their reach and rest, the ground
## never holds more chips than the cap.


func _row(id: StringName) -> ImpactTable.Row:
	return ImpactTable.shipped().rows[id]


func test_the_shipped_table_loads_every_contact() -> void:
	var t: ImpactTable = ImpactTable.shipped()
	assert_eq(t.errors, [] as Array[String])
	for id: StringName in [
		ClashWatch.PARRY, ClashWatch.PERFECT, ClashWatch.SLIP, ClashWatch.RIPOSTE
	]:
		assert_true(t.rows.has(id), String(id))
	assert_gt(t.chip_cap, 0)


func test_the_perfect_parry_is_a_bigger_answer_than_the_plain_one() -> void:
	var plain: ImpactTable.Row = _row(ClashWatch.PARRY)
	var best: ImpactTable.Row = _row(ClashWatch.PERFECT)
	assert_gt(best.sparks, plain.sparks * 2)
	assert_gt(best.flash_m, plain.flash_m * 2.0)
	assert_gt(best.stop_ticks, 0)
	assert_eq(plain.stop_ticks, 0, "a plain parry tops nothing up past the camera's own stop")
	assert_gt(_row(ClashWatch.RIPOSTE).chips, best.chips, "the counter throws the most plating")


func test_every_feel_class_and_cue_a_row_names_exists() -> void:
	var feel: HitFeel = HitFeel.shipped()
	var cues: DataTable = DataTable.open("res://data/tables/audio_cues.json", "gtai.audio_cues/1")
	var known: Dictionary[String, bool] = {}
	for c: Dictionary in cues.array(cues.raw, "cues"):
		known[str(c.get("id", ""))] = true
	for row: ImpactTable.Row in ImpactTable.shipped().rows.values():
		if row.feel_class != &"":
			var kick: float = feel.camera_row(&"", row.feel_class, false)["kick_px"]
			assert_gt(kick, 1.5, String(row.id))
		for cue: StringName in row.cues:
			assert_true(known.has(String(cue)), String(cue))


func test_sparks_stay_in_their_cone_and_reach_and_die() -> void:
	var row: ImpactTable.Row = _row(ClashWatch.RIPOSTE)
	var b: ClashBurst = ClashBurst.make(row, Vector2(5.0, 5.0), Vector2.RIGHT, 100)
	var origin: Vector2 = b.at
	for i: int in row.sparks:
		for age: int in [0, 3, 9, row.spark_ticks - 1]:
			var s: Vector4 = b.spark(i, age)
			if not is_finite(s.x):
				continue
			var head: Vector2 = Vector2(s.z, s.w) - origin
			assert_lt(head.length(), row.spark_reach_m + 0.35)
			if head.length() > 0.5:
				assert_lt(absf(head.angle()), row.spark_cone * 0.5 + 0.45, "spark %d" % i)
		assert_false(is_finite(b.spark(i, row.spark_ticks).x), "out after its life")


func test_a_burst_is_repeatable_and_differs_by_place() -> void:
	var row: ImpactTable.Row = _row(ClashWatch.PERFECT)
	var a: ClashBurst = ClashBurst.make(row, Vector2(1.0, 2.0), Vector2.UP, 40)
	var same: ClashBurst = ClashBurst.make(row, Vector2(1.0, 2.0), Vector2.UP, 40)
	var other: ClashBurst = ClashBurst.make(row, Vector2(4.0, 2.0), Vector2.UP, 77)
	assert_eq(a.spark(3, 5), same.spark(3, 5))
	assert_ne(a.rnd(3, 0), other.rnd(3, 0))


func test_chips_land_inside_their_reach_rest_and_fade_out() -> void:
	var row: ImpactTable.Row = _row(ClashWatch.RIPOSTE)
	var b: ClashBurst = ClashBurst.make(row, Vector2.ZERO, Vector2.RIGHT, 0)
	for i: int in row.chips:
		var landed: Vector4 = b.chip(i, 60)
		assert_lt(Vector2(landed.x, landed.y).length(), row.chip_reach_m + 0.01)
		assert_almost_eq(landed.z, 0.0, 0.001, "on the ground")
		assert_eq(b.chip(i, 60), b.chip(i, 400), "and it stays put")
	assert_eq(b.chip_alpha(100, ClashArt.FADE_TICKS), 1.0)
	assert_eq(b.chip_alpha(row.chip_stay_ticks, ClashArt.FADE_TICKS), 0.0)
	assert_true(b.moving(5))
	assert_true(b.chips_moving(5, ClashArt.FADE_TICKS))
	assert_false(b.moving(200))
	assert_false(b.chips_moving(200, ClashArt.FADE_TICKS), "resting chips ask for no redraw")
	assert_true(b.chips_moving(row.chip_stay_ticks - 5, ClashArt.FADE_TICKS), "fading")
	assert_true(b.done(row.chip_stay_ticks + 1))


func test_the_ground_never_holds_more_chips_than_the_cap() -> void:
	ImpactFlag.mode = &"on"
	var bus: EventBus = autofree(EventBus.new())
	var rng: RandomNumberGenerator = RngRegistry.new(3).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), bus, rng)
	var host: Node2D = autofree(Node2D.new())
	var fx: ImpactFx = ImpactFx.attach(host, arena, 48.0)
	ImpactFlag.mode = &""
	fx.land(HitSpray.LIGHT, Vector2.ZERO, Vector2.RIGHT)  # no chips: the cap must not take it
	for n: int in 12:
		arena.tick = n * 30
		fx.land(ClashWatch.RIPOSTE, Vector2(n, 0.0), Vector2.RIGHT)
	var chips: int = 0
	for b: ClashBurst in fx.bursts:
		chips += b.row.chips
	assert_lte(chips, fx.table.chip_cap)
	assert_eq(fx.bursts[-1].tick, 330, "the newest stays")
	assert_eq(fx.bursts[0].row.id, HitSpray.LIGHT, "a burst without chips is not trimmed for them")


func test_drawing_a_burst_at_every_age_is_clean() -> void:
	var host: Node2D = add_child_autofree(Node2D.new())
	var row: ImpactTable.Row = _row(ClashWatch.RIPOSTE)
	var b: ClashBurst = ClashBurst.make(row, Vector2(2.0, 2.0), Vector2(1.0, 1.0), 10)
	@warning_ignore("return_value_discarded")
	host.draw.connect(
		func() -> void:
			var ages: Array[int] = [0, 1, 4, 12, 30, row.chip_stay_ticks - 20]
			for age: int in ages:
				ClashArt.draw(host, b, 48.0, 10 + age)
				ClashArt.chips(host, b, 48.0, age)
	)
	host.queue_redraw()
	await wait_frames(2)
	assert_true(true, "no script error while drawing")
