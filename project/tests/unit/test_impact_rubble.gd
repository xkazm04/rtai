extends GutTest
## n39 impact, round 2: a rocket-sized blast leaves rubble that stays (WreckBeats reads
## FightAreas.blasts as FightScorch does). Once per blast; not for a shard's pop, a bottle's fire
## burst or the nuke; the pieces lie 30 s and count against the ground's cap.

var _got: Array[StringName] = []
var _at: Array[Vector2] = []


func before_each() -> void:
	_got.clear()
	_at.clear()
	ImpactFlag.mode = &"on"


func after_each() -> void:
	ImpactFlag.mode = &""


func _arena() -> CombatArena:
	var bus: EventBus = autofree(EventBus.new())
	var rng: RandomNumberGenerator = RngRegistry.new(3).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), bus, rng)
	arena.areas = FightAreas.new()
	return arena


func _beats(arena: CombatArena) -> WreckBeats:
	var w: WreckBeats = WreckBeats.attach(arena, WreckTable.shipped())
	@warning_ignore("return_value_discarded")
	w.beat.connect(
		func(kind: StringName, at: Vector2, _dir: Vector2) -> void:
			_got.append(kind)
			_at.append(at)
	)
	return w


func test_a_rocket_s_blast_leaves_rubble_once() -> void:
	var arena: CombatArena = _arena()
	var w: WreckBeats = _beats(arena)
	var wait: int = w.table.rubble_delay
	w.step(9)
	assert_eq(_got.size(), 0)
	arena.areas.note_blast(Vector2(6.0, 2.0), 3.5, 10)
	w.step(10)
	assert_eq(_got.size(), 0, "not on top of the burst's core: it comes out of the smoke")
	w.step(10 + wait)
	w.step(11 + wait)
	assert_eq(_got, [w.table.rubble_row] as Array[StringName])
	assert_eq(_at[0], Vector2(6.0, 2.0))
	arena.areas.note_blast(Vector2(8.0, 2.0), 3.5, 40)  # two more on one tick
	arena.areas.note_blast(Vector2(9.0, 4.0), 3.5, 40)
	w.step(40 + wait)
	assert_eq(_got.size(), 3)
	assert_eq(w.rubbled, 3)


func test_no_rubble_for_a_pop_a_fire_burst_or_the_nuke() -> void:
	var arena: CombatArena = _arena()
	var w: WreckBeats = _beats(arena)
	arena.areas.note_blast(Vector2(1.0, 0.0), w.table.rubble_min_m - 0.5, 5)  # a shard's pop
	arena.areas.note_blast(Vector2(2.0, 0.0), w.table.rubble_max_m, 5)  # the nuke
	arena.areas.patches.append(Vector4(3.0, 0.0, 2.5, 100.0))  # a bottle's fire: its patch
	arena.areas.note_blast(Vector2(3.0, 0.0), 2.5, 5)
	w.step(5 + w.table.rubble_delay)
	assert_eq(_got.size(), 0)


func test_the_rubble_row_is_pieces_that_stay_and_nothing_else() -> void:
	var t: ImpactTable = ImpactTable.shipped()
	var row: ImpactTable.Row = t.rows[WreckTable.shipped().rubble_row]
	assert_gt(row.chips, 4)
	assert_gte(row.chip_stay_ticks, 1200, "it is still there when the fight has moved on")
	assert_eq(row.sparks + row.lines, 0)
	assert_eq(row.flash_m + row.ring_m, 0.0, "the blast's own burst is the weapon art's")
	assert_eq(row.stop_ticks, 0)
	assert_true(row.cues.is_empty())
	assert_lte(row.chips * 3, t.chip_cap, "three blasts fit under the ground's cap")


func test_the_layer_lays_the_rubble_down() -> void:
	var arena: CombatArena = _arena()
	var host: Node2D = autofree(Node2D.new())
	var fx: ImpactFx = ImpactFx.attach(host, arena, 32.0)
	arena.tick = 20
	arena.areas.note_blast(arena.rivet.pos + Vector2(5.0, 1.0), 3.5, 20)
	arena.tick = 20 + fx.wrecks.table.rubble_delay
	fx.wrecks.step(arena.tick)
	assert_eq(fx.answered[&"blast_rubble"], 1)
	assert_true(fx.bursts[0].chips_moving(3, ClashArt.FADE_TICKS), "the pieces are in the air")
	assert_false(fx.bursts[0].done(600), "and lie there ten seconds on")
