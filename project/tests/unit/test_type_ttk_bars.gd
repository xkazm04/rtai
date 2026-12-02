extends GutTest
## wk03 CB-01: the S2 bars, the report-only checks and the niche table in the tool, over a small
## synthetic `gtai.ttk/1` report (5 robots x 6 weapons x front / rear).

const WEAPONS: Array[String] = ["pistol", "machine_pistol", "gloria", "chainsaw", "plasma_sword"]
const EXTRA: Array[String] = ["ray_gun", "plasma_rifle"]


func _report(light_s: float, rear_share: float) -> Dictionary:
	var rows: Array = []
	for k: String in TypeTtkBars.ROBOTS:
		for f: String in ["front", "rear"]:
			for w: String in WEAPONS + EXTRA:
				var s: float = 1.0
				if w in ["pistol", "machine_pistol", "gloria"]:
					s = light_s * (rear_share if f == "rear" else 1.0)
				elif w == "plasma_sword":
					s = 2.0  # always slower than the chainsaw: dominated
				var type: String = String(DamageTypes.of_weapon(StringName(w)))
				rows.append({"weapon": w, "kind": k, "face": f, "type": type, "median_s": s})
	return {"schema": "gtai.ttk/1", "limit_s": 30.0, "seeds": 5, "rows": rows, "rows_off": []}


func test_light_guns_come_from_the_weapons_table() -> void:
	assert_eq(TypeTtkS2.light_guns(_report(9.0, 0.5)), ["pistol", "machine_pistol", "gloria"])


func test_s2_prints_42_lines_and_an_identical_base_passes_the_counters() -> void:
	var r: Dictionary = _report(9.0, 0.5)
	var lines: Array[String] = TypeTtkS2.bars(r, r)
	assert_eq(lines.size(), 42)
	var counters: Array[String] = lines.filter(func(l: String) -> bool: return "counter" in l)
	assert_eq(counters.size(), 10)
	for l: String in counters:
		assert_true(l.begins_with("- PASS"), l)
	assert_true(lines[-2].begins_with("- PASS only light guns"), lines[-2])


func test_a_slow_pistol_misses_the_12_s_bar_and_a_timeout_is_named() -> void:
	var r: Dictionary = _report(13.0, 0.5)
	var lines: Array[String] = TypeTtkS2.bars(r, r)
	assert_true(lines.has("- MISS war_machine front pistol 13.00 s <= 12 s"))
	r.rows[0].median_s = null
	lines = TypeTtkS2.bars(r, r)
	assert_true(lines[0].begins_with("- MISS robot_thug front pistol kills (timeout s)"), lines[0])


func test_checks_flag_a_flat_flank_and_a_close_counter() -> void:
	var ok: Array[String] = TypeTtkS2.checks(_report(9.0, 0.5))
	assert_eq(ok.size(), 3 * 3 + 3)
	for l: String in ok:
		assert_true(l.begins_with("- CHECK ok"), l)
	var flat: Array[String] = TypeTtkS2.checks(_report(2.0, 0.9))
	var over: Array[String] = flat.filter(func(l: String) -> bool: return "over" in l)
	assert_eq(over.size(), 12)  # rear 0.9 x front, and 2 s < 3 x the 1 s counter


func test_niche_names_the_dominated_weapon() -> void:
	var r: Dictionary = _report(9.0, 0.5)
	var dom: Dictionary = TypeTtkNiche.dominated_by(r)
	assert_eq(str(dom.get("plasma_sword", "")), "chainsaw")
	assert_false(dom.has("chainsaw"))  # ties with ray_gun / plasma_rifle everywhere: not dominated
	var lines: Array[String] = TypeTtkNiche.lines(r)
	assert_eq(lines.size(), 2 + 10 + 1 + dom.size())
	assert_true(lines[2].begins_with("| robot_thug | front | chainsaw | 1.00 |"), lines[2])
