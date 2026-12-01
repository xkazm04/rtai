extends GutTest
## MotionPolicy (UX-05): the setting alone turns reduced motion on (no flag), and no file in boot,
## core or features reads the flag itself outside MotionPolicy and LaunchArgs.

const ALLOWED: Array[String] = [
	"res://features/player/motion_policy.gd",
	"res://boot/launch_args.gd",
	"res://boot/quest1_game.gd",
]


func after_each() -> void:
	SettingsStore.shared().override(&"reduced_motion", false)


func test_the_setting_alone_reduces_motion() -> void:
	if LaunchArgs.has("--reduced-motion"):
		pass_test("the run has the flag")
		return
	SettingsStore.shared().override(&"reduced_motion", false)
	assert_false(MotionPolicy.reduced())
	SettingsStore.shared().override(&"reduced_motion", true)
	assert_true(MotionPolicy.reduced())


func test_no_flag_only_reads_outside_the_policy() -> void:
	var hits: Array[String] = []
	for root: String in ["res://boot", "res://core", "res://features"]:
		_scan(root, hits)
	assert_eq(hits, [] as Array[String], "read MotionPolicy.reduced() instead")


func _scan(dir: String, hits: Array[String]) -> void:
	for sub: String in DirAccess.get_directories_at(dir):
		_scan(dir.path_join(sub), hits)
	for f: String in DirAccess.get_files_at(dir):
		var path: String = dir.path_join(f)
		if not f.ends_with(".gd") or ALLOWED.has(path):
			continue
		if FileAccess.get_file_as_string(path).contains('"--reduced-motion"'):
			hits.append(path)
