extends GutTest
## RangeLog (UX-11): hit and kill rows carry exactly the post's plate fields (damage, rating,
## side, TTK, hits), a respawned dummy is a new life, and the summary's median / DPS maths.


func _rate(_who: Fighter, _w: StringName, _d: Vector2) -> int:
	return TypeHint.EFFECTIVE


func _fighter(hp: float) -> Fighter:
	var f: Fighter = Fighter.new()
	f.hp = hp
	f.max_hp = hp
	f.facing = Vector2.DOWN
	return f


func test_hit_and_kill_rows_equal_the_plate() -> void:
	var post: RangePost = RangePost.new(&"robot_thug", Vector2(0, 6))
	var rl: RangeLog = RangeLog.new()
	post.stand(_fighter(4.0))
	post.fighter.pos = post.at
	post.note(&"chainsaw", Vector2(0, -1))
	post.fighter.hp = 2.5
	var died: bool = post.settle(10, _rate)
	rl.observe(post, 10, died, Vector2(0, 4.6), 1.5)
	var hit: Dictionary = rl.hits[0]
	assert_almost_eq(_f(hit, "k"), 1.5, 0.001, "03: the factor the game applied")
	assert_almost_eq(_f(hit, "amount"), post.last_damage, 0.001)
	assert_eq(str(hit["rating"]), "effective")
	assert_eq(str(hit["side"]), "front")
	assert_almost_eq(_f(hit, "distance_m"), 1.4, 0.01)
	post.note(&"chainsaw", Vector2(0, -1))
	post.fighter.hp = 0.0
	died = post.settle(70, _rate)
	rl.observe(post, 70, died, Vector2(0, 4.6))
	assert_true(died)
	var kill: Dictionary = rl.kills[0]
	assert_almost_eq(_f(kill, "ttk_s"), post.last_ttk_s, 0.01)
	assert_eq(roundi(_f(kill, "hits")), post.last_kill_hits)
	assert_eq(roundi(_f(kill, "life")), 1)


func test_a_respawned_dummy_is_a_new_life() -> void:
	var post: RangePost = RangePost.new(&"swat", Vector2.ZERO)
	var rl: RangeLog = RangeLog.new()
	post.stand(_fighter(1.0))
	rl.observe(post, 1, false, Vector2.ZERO)
	post.stand(_fighter(1.0))
	post.note(&"pistol", Vector2.UP)
	post.fighter.hp = 0.0
	rl.observe(post, 2, post.settle(2, _rate), Vector2.ZERO)
	assert_eq(roundi(_f(rl.kills[0], "life")), 2)


func test_summary_median_and_dps() -> void:
	assert_eq(
		RangeLog.median([1.0, 3.0, 2.0] as Array[float]), 3.0, "unsorted input is the caller's"
	)
	assert_eq(RangeLog.median([1.0, 2.0, 3.0] as Array[float]), 2.0)
	assert_eq(RangeLog.median([1.0, 2.0] as Array[float]), 1.5)
	var rl: RangeLog = RangeLog.new()
	rl.kills = [
		{
			"weapon": "pistol",
			"kind": "swat",
			"side": "front",
			"ttk_s": 1.0,
			"hits": 2,
			"damage": 4.0
		},
		{
			"weapon": "pistol",
			"kind": "swat",
			"side": "front",
			"ttk_s": 3.0,
			"hits": 4,
			"damage": 4.0
		},
	]
	var row: Dictionary = rl.summary()[0]
	assert_eq(roundi(_f(row, "kills")), 2)
	assert_almost_eq(_f(row, "ttk_s_median"), 2.0, 0.001)
	assert_almost_eq(_f(row, "dps"), 2.0, 0.001)
	assert_almost_eq(_f(row, "hits_per_kill"), 3.0, 0.001)


func test_to_dict_has_the_schema() -> void:
	assert_eq(str(RangeLog.new().to_dict()["schema"]), "gtai.range-log/1")


func _f(d: Dictionary, k: String) -> float:
	var v: float = d[k]
	return v


func test_summary_reads_and_min_of_unsorted_kills() -> void:
	var rl: RangeLog = RangeLog.new()
	rl.kills = [
		{
			"weapon": "katana",
			"kind": "swat",
			"side": "front",
			"ttk_s": 3.0,
			"hits": 3,
			"damage": 3.0
		},
		{
			"weapon": "katana",
			"kind": "swat",
			"side": "front",
			"ttk_s": 1.0,
			"hits": 1,
			"damage": 3.0
		},
	]
	rl.hits = [
		{"weapon": "katana", "kind": "swat", "side": "front", "rating": "effective"},
		{"weapon": "katana", "kind": "swat", "side": "front", "rating": "effective"},
		{"weapon": "katana", "kind": "swat", "side": "rear", "rating": "poor"},
		{"weapon": "pistol", "kind": "swat", "side": "front", "rating": "normal"},
	]
	var row: Dictionary = rl.summary()[0]
	assert_almost_eq(_f(row, "ttk_s_min"), 1.0, 0.001, "the least, not the first")
	var reads: Dictionary = row["ratings"]
	assert_eq(str(reads), str({"effective": 2, "normal": 0, "poor": 0}), "only this row's hits")
	rl.kills = [rl.kills[0]]
	rl.kills[0]["ttk_s"] = 0.0
	assert_almost_eq(_f(rl.summary()[0], "dps"), 0.0, 0.001, "no time, no rate")


func test_save_writes_the_file() -> void:
	var path: String = TestTmp.dir("range_log").path_join("log.json")
	var rl: RangeLog = RangeLog.new()
	assert_eq(str(rl.to_dict()["seed"]), "0", "no seed set: 0")
	rl.save(path)
	assert_true(FileAccess.file_exists(path))
	var back: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	assert_eq(str(back.get("schema")), RangeLog.SCHEMA)


func test_one_kill_with_no_time_has_no_rate() -> void:
	var rl: RangeLog = RangeLog.new()
	rl.kills = [
		{
			"weapon": "katana",
			"kind": "swat",
			"side": "front",
			"ttk_s": 0.0,
			"hits": 1,
			"damage": 3.0
		}
	]
	assert_almost_eq(_f(rl.summary()[0], "dps"), 0.0, 0.0001)
