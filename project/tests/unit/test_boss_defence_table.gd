extends GutTest


func test_all_five_load() -> void:
	var table: BossDefenceTable = BossDefenceTable.shipped()
	assert_eq(table.errors.size(), 0)
	assert_eq(table.rows.size(), 5)
	for id: StringName in table.rows:
		assert_not_null(BossSpec.shipped(id))
		assert_eq(table.rows[id].parry_ticks, 4)
		assert_eq(table.rows[id].dodge_ticks, 5)


func test_bad_id_invalidates_the_whole_table() -> void:
	var t: DataTable = DataTable.open(BossDefenceTable.PATH, BossDefenceTable.SCHEMA)
	t.raw["bosses"]["king"]["id"] = "servo"
	var table: BossDefenceTable = BossDefenceTable.from_table(t)
	assert_false(table.errors.is_empty())
	assert_true(table.rows.is_empty())


func test_either_flag_alone_preserves_a_bare_arena_and_hash() -> void:
	var rng: RngRegistry = RngRegistry.new(3)
	var bus: EventBus = autofree(EventBus.new())
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), bus, rng.stream(&"fight"))
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, rng.stream(spec.rng), Vector2.ZERO)
	f.brain = BossBrain.new(f, rng.stream(&"brain"))
	var base: StreamPeerBuffer = StreamPeerBuffer.new()
	f.brain.write_state(base)
	for flag: String in ["--boss-brain=on", "--defence-pays=on"]:
		LaunchArgs.parse(PackedStringArray([flag]))
		BossDefence.enrol(arena, f)
		LaunchArgs.parse()
		assert_null(f.brain.defence)
		assert_null(arena.duel)
		var after: StreamPeerBuffer = StreamPeerBuffer.new()
		f.brain.write_state(after)
		assert_eq(after.data_array, base.data_array)
