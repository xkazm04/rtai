extends GutTest

const Probe = preload("res://dev/cast/cast_prologue_tracks.gd")
const ScenarioPilot = preload("res://tests/scenarios/scenario_prologue_pilot.gd")


## The pilot is pinned on the game as it ships, so the capture runs on that too.
func before_each() -> void:
	NightUmbrella.comparison = false


func after_each() -> void:
	NightUmbrella.comparison = true
	LaunchArgs.parse()
	PlayerActions.shipped().install()


func test_default_capture_matches_the_seed_seven_pilot() -> void:
	var out: String = TestTmp.dir("standard_tracks")
	var probe: Probe = autofree(Probe.new())
	assert_eq(probe.capture(ArenaArgs.parse(["--seeds=7", "--out=" + out])), 0)
	var tracks: Dictionary = _tracks(out, 7)
	var ended: bool = tracks.get("ended", false)
	assert_true(ended)
	assert_eq(str(tracks.get("result_sha256")), ScenarioPilot.ARCHED_SEED_7)
	var subjects: Array = tracks.get("subjects", [])
	assert_eq(subjects, ["appliance_warden", "sergeant_mulroney"])
	var bosses: int = 0
	for foe: Dictionary in tracks.get("foes", []):
		if foe.kind == "sergeant_mulroney":
			bosses += 1
	assert_eq(bosses, 1)


func test_explicit_skipper_writes_every_seed_and_reports_incomplete_runs() -> void:
	var out: String = TestTmp.dir("skipped_tracks")
	var args: ArenaArgs = ArenaArgs.parse(["--bot=skipper", "--seeds=7,1", "--out=" + out])
	var probe: Probe = autofree(Probe.new())
	var status: int = probe.capture(args)
	var first: Dictionary = _tracks(out, 7)
	var second: Dictionary = _tracks(out, 1)
	assert_true(first.has("ended"))
	assert_ne(str(first.get("result_sha256")), ScenarioPilot.ARCHED_SEED_7)
	var second_ended: bool = second.get("ended", false)
	assert_true(second_ended)
	assert_eq(status, 0 if first.get("ended", false) else 1)


func _tracks(out: String, seed_value: int) -> Dictionary:
	var path: String = out.path_join("prologue-%d.tracks.json" % seed_value)
	assert_file_exists(path)
	if not FileAccess.file_exists(path):
		return {}
	return JSON.parse_string(FileAccess.get_file_as_string(path))
