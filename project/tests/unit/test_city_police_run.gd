extends GutTest
## wk 04 AI-07: the headless police probe (dev/sim/police_run*.gd) writes a valid record, and the
## same seed gives the same record.

const Episode = preload("res://dev/sim/police_run_episode.gd")
const Entry = preload("res://dev/sim/police_run.gd")
const TICKS: int = 600


func test_600_ticks_write_a_valid_file() -> void:
	var out: Dictionary = Episode.new(1, false, 2, true).run(TICKS)
	var path: String = TestTmp.dir("police_run").path_join("run.json")
	assert_true(Entry.write(path, out))
	var back: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	assert_true(back is Dictionary)
	var d: Dictionary = back
	var schema: String = d.get("schema", "")
	var hot: float = d.get("hot_ticks", 0.0)
	var route_ok: bool = d.get("route_ok", false)
	var by_s: Array = d.get("heat_by_s", [])
	assert_eq(schema, Episode.SCHEMA)
	assert_eq(int(hot), TICKS - Episode.HEAT_AT)
	assert_true(route_ok, "the route found a road near A")
	assert_eq(by_s.size(), 7)


func test_the_same_seed_gives_the_same_record() -> void:
	var a: Dictionary = Episode.new(3, true, 2, true).run(TICKS)
	var b: Dictionary = Episode.new(3, true, 2, true).run(TICKS)
	assert_eq(JSON.stringify(a), JSON.stringify(b))
	var mode: String = a.get("mode", "")
	assert_eq(mode, "car")
