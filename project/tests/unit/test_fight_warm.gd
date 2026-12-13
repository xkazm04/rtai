extends GutTest
## PF-06b: FightWarm finds, from data only, every strip a foe kind can show on a kill, so the death
## frame decodes nothing on the main thread.

const ART: String = "p70"


func test_the_contractor_warm_holds_the_cold_strips_of_the_city_fight() -> void:
	var paths: PackedStringArray = FightWarm.paths(&"contractor", ART)
	for file: String in [
		"contractor_pistol_snap.png",
		"contractor_fall.png",
		"contractor_cast_fall.png",
		"contractor_cast_hit.png",
		"contractor_attack.png",
		"contractor_flinch_hit.png",
		"contractor_planted8_armed_walk.png",
		"contractor_planted8_run.png",
		"contractor_gib.png",
	]:
		assert_true(paths.has(StreetWalkerCards.DIR + ART + "/" + file), file)


func test_a_street_kind_maps_to_its_row_prefix() -> void:
	var paths: PackedStringArray = FightWarm.paths(&"patrol_cop", ART)
	assert_true(paths.has(StreetWalkerCards.DIR + ART + "/cop_patrol_planted8_armed_walk.png"))
	for p: String in paths:
		assert_false(p.get_file().begins_with("swat_"), "only the kind's own strips: " + p)


func test_every_signature_kill_victim_file_is_reachable_and_warmed() -> void:
	var table: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FightWarm.KILLS))
	var checked: int = 0
	for row: Dictionary in table["kills"]:
		var variants: Dictionary = row.get("variants", {})
		for kind: String in variants:
			for art: String in FightWarm.PITCHES:
				var files: PackedStringArray = PackedStringArray()
				FightWarm._collect(variants[kind], art, "", files)
				var warm: PackedStringArray = FightWarm.paths(StringName(kind), art)
				for file: String in files:
					var path: String = StreetWalkerCards.DIR + art + "/" + file
					var other: String = StreetWalkerCards.DIR + _other(art) + "/" + file
					assert_true(
						ResourceLoader.exists(path) or ResourceLoader.exists(other),
						"%s names %s for %s: no such strip" % [row["id"], file, kind]
					)
					if ResourceLoader.exists(path):
						assert_true(warm.has(path), "%s %s %s not warmed" % [row["id"], kind, file])
						checked += 1
	assert_gt(checked, 20)


func test_a_pitch_keyed_branch_of_the_other_pitch_is_skipped() -> void:
	var out: PackedStringArray = PackedStringArray()
	FightWarm._collect(
		{"p55": {"*": "a_p55.png"}, "p70": {"*": "a_p70.png"}, "x": "b.png"}, ART, "", out
	)
	assert_eq(Array(out), ["a_p70.png", "b.png"])
	var only: PackedStringArray = PackedStringArray()
	FightWarm._collect({"x": ["swat_a.png", "cop_b.png"]}, ART, "swat_", only)
	assert_eq(Array(only), ["swat_a.png"])


func test_no_art_no_warm() -> void:
	assert_eq(FightWarm.paths(&"contractor", "").size(), 0)


static func _other(art: String) -> String:
	return "p55" if art == "p70" else "p70"


func test_the_next_wave_kinds_come_from_boss_intel_when_it_is_there() -> void:
	assert_eq(FightWarm.next_kinds(null, self).size(), 0, "no BossIntel: nothing")
	var intel: GDScript = GDScript.new()
	intel.source_code = (
		"extends RefCounted\n\nstatic func next_kinds(_w: Object) -> Array:\n"
		+ '\treturn [&"swat", "contractor"]\n'
	)
	assert_eq(intel.reload(), OK)
	var kinds: Array[StringName] = FightWarm.next_kinds(intel, self)
	assert_eq(kinds, [&"swat", &"contractor"] as Array[StringName])
	assert_eq(FightWarm.next_kinds(intel, null).size(), 0, "no waves: nothing")


func test_a_warmed_kind_is_not_warmed_twice() -> void:
	var w: FightWarm = FightWarm.new()
	w.view_art = ART
	w._warm(&"contractor")
	assert_true(w._warmed.has(&"contractor"))
	w.free()


func test_the_warm_is_on_by_default_and_off_is_the_before() -> void:
	LaunchArgs.parse([])
	assert_true(FightWarm.enabled(), "n39 owner verdict: --warm-kills is on by default")
	LaunchArgs.parse(["--warm-kills=off"])
	assert_false(FightWarm.enabled())
	LaunchArgs.parse(["--warm-kills=on"])
	assert_true(FightWarm.enabled())
	LaunchArgs.parse()
