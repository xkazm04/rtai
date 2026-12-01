extends GutTest

const SWORDS: Array[StringName] = [&"katana", &"plasma_sword"]
const PROLOGUE: Array[StringName] = [&"sergeant_mulroney", &"appliance_warden"]


func test_prologue_swords_fit_the_cut_and_fall_to_the_equipped_card() -> void:
	var saved: PackedStringArray = ReplayFlags._cli(true)
	for flag: String in ["", "--prologue-splits=on", "--prologue-splits=off"]:
		LaunchArgs.parse(PackedStringArray([flag]) if flag else PackedStringArray())
		var table: SignatureKillTable = SignatureKillTable.load_table()
		for weapon: StringName in SWORDS:
			for kind: StringName in PROLOGUE:
				var row: SignatureKill = table.for_human(weapon, kind)
				if flag == "--prologue-splits=off":
					assert_eq(row, table.for_weapon(weapon))
				else:
					assert_eq(row.victim, kind)
					assert_eq(row.cut_up_m, 1.1 if kind == &"sergeant_mulroney" else 1.0)
					assert_eq(row.split_topple_deg, 115.0)
					assert_eq(
						row.pieces, PackedInt32Array([SignatureKill.HALF_A, SignatureKill.HALF_B])
					)
			assert_eq(table.for_human(weapon, &"swat").victim, &"swat")
		table.gore_full = false
		assert_null(table.for_human(&"plasma_sword", &"appliance_warden"))
	LaunchArgs.parse(saved)


func _prologue_strikes(table: SignatureKillTable) -> PackedByteArray:
	var kills: SignatureKills = SignatureKills.new(table, RngRegistry.new(48).stream(&"brutality"))
	var out: StreamPeerBuffer = StreamPeerBuffer.new()
	for kind: StringName in PROLOGUE:
		for weapon: StringName in SWORDS:
			var dir: Vector2 = Vector2(-0.3, 0.8) if kind == PROLOGUE[0] else Vector2(0.7, -0.5)
			var event: KillEvent = KillEvent.make(kills.gibs.kills, Vector2.ONE, dir, weapon)
			event.archetype = kind
			assert_true(kills.on_kill(event))
			var mark: KillMarks.Mark = kills.marks.marks.back()
			var angle: float = 55.0 if kills.gibs.kills % 2 == 1 else -55.0
			assert_almost_eq(
				mark.dir, dir.normalized().rotated(deg_to_rad(angle)), Vector2.ONE * 1e-5
			)
			out.put_var(mark.dir)
			out.put_var(mark.drops)
			for tick: int in 91:
				kills.step(kills.tick + 1)
				kills.write_state(out)
	return out.data_array


func test_fitting_the_card_keeps_the_strikes_gibs_and_marks_byte_identical() -> void:
	var table: SignatureKillTable = SignatureKillTable.load_table()
	table.prologue_splits = false
	var before: PackedByteArray = _prologue_strikes(table)
	table.prologue_splits = true
	assert_true(before == _prologue_strikes(table))


func test_a_wave_cops_authored_sword_angle_still_runs_across_the_screen() -> void:
	var table: SignatureKillTable = SignatureKillTable.load_table()
	var kills: SignatureKills = SignatureKills.new(table, RngRegistry.new(53).stream(&"brutality"))
	var event: KillEvent = KillEvent.make(7, Vector2.ONE, Vector2(-0.3, 0.8), &"katana")
	event.archetype = &"patrol_cop"
	assert_true(kills.on_kill(event))
	assert_almost_eq(
		kills.marks.marks[0].dir, Vector2.LEFT.rotated(deg_to_rad(7)), Vector2.ONE * 1e-5
	)


func test_each_actual_fighter_selects_its_kill_including_dropped_gear() -> void:
	var table: SignatureKillTable = SignatureKillTable.load_table()
	assert_true(table.problems.is_empty(), str(table.problems))
	for w: StringName in [&"katana", &"plasma_sword", &"chainsaw", &"electro_baton"]:
		var base: SignatureKill = table.for_weapon(w)
		var k: SignatureKills = SignatureKills.new(table, RngRegistry.new(48).stream(&"brutality"))
		var played: Array[SignatureKill] = []
		@warning_ignore("return_value_discarded")
		k.killed.connect(
			func(_id: int, _n: int, row: SignatureKill, _at: Vector2, _dir: Vector2) -> void:
				played.append(row)
		)
		for id: StringName in [
			&"patrol_cop", &"riot_cop", &"swat", &"contractor", &"rocket_trooper"
		]:
			var f: Fighter = Fighter.make(Fighter.Kind.GUARD, played.size(), Vector2.ZERO, 1)
			f.archetype = id
			assert_true(k.on_kill(KillEvent.of_fighter(f, Vector2.RIGHT, w)))
			var row: SignatureKill = played.back()
			assert_ne(row, base)
			assert_eq(row, table.for_weapon(w, id))
			assert_true(row.pieces.has(SignatureKill.KIT))
		assert_eq(played.size(), 5)
		assert_eq(table.for_weapon(w, &"future_human"), base)
	table.gore_full = false
	assert_null(table.for_weapon(&"katana", &"patrol_cop"))
	var reduced: SignatureKills = SignatureKills.new(
		table, RngRegistry.new(48).stream(&"brutality")
	)
	var patrol: Fighter = Fighter.make(Fighter.Kind.GUARD, 1, Vector2.ZERO, 1)
	patrol.archetype = &"patrol_cop"
	for w: StringName in [&"katana", &"plasma_sword", &"chainsaw", &"electro_baton"]:
		assert_false(reduced.on_kill(KillEvent.of_fighter(patrol, Vector2.RIGHT, w)))
	assert_true(reduced.consumed.is_empty())
	assert_eq(reduced.gibs.kills, 0)
