extends GutHookScript
## GUT's pre-run hook (.gutconfig.json pre_run_script): the unit suite runs under the `top` view.
## n9 made combo the boot default; a test that wants a tilt asks for it by id (ViewMode.of or
## ViewMode.select).
## 09 CH-04: after this setup it takes a TestStateGuard baseline; after every script it prints one
## `LEAK: <script> <what>` line per piece of shared state the script left changed, then restores the
## baseline (phase 2), so the next script starts clean. tools/tests/run_unit.mjs fails the run on a
## leaking script that tools/tests/leak_allow.json does not list.

var _baseline: TestStateGuard
var _script: String = ""


func run() -> void:
	ViewMode.select("top")
	# The original combat, art and replay fixtures measure the pre-night rules.
	# Scenario runs use the shipped defaults. Explicit night arguments always win.
	NightUmbrella.comparison = true
	LaunchArgs.parse()
	var mode: String = OS.get_environment("GTAI_CONTROLS")
	if mode in ["wheel", "legacy"]:
		_restore_controls(mode)
		# Some fixtures reparse the OS command line in after_each(), dropping the override.
		var runner: GutMain = gut
		@warning_ignore("return_value_discarded")
		runner.end_test.connect(_restore_controls.bind(mode))
	_no_keys_yet()
	_watch_leaks()


## n45: the game puts its keys into the InputMap at boot (LaunchArgs). A test starts without them,
## as it always did, and its own session installs them; test_first_word.gd holds the boot.
func _no_keys_yet() -> void:
	for row: Dictionary in PlayerActions.shipped().rows:
		var id: StringName = StringName(str(row["id"]))
		if InputMap.has_action(id):
			InputMap.erase_action(id)


func _watch_leaks() -> void:
	var runner: GutMain = gut
	_baseline = TestStateGuard.snapshot(runner.get_tree())
	@warning_ignore("return_value_discarded")
	runner.start_script.connect(_on_start_script)
	@warning_ignore("return_value_discarded")
	runner.end_script.connect(_on_end_script)


func _on_start_script(collected: Object) -> void:
	var path: String = str(collected.get("path"))
	var inner: String = str(collected.get("inner_class_name"))
	_script = path if inner.is_empty() else "%s.%s" % [path, inner]


func _on_end_script() -> void:
	var runner: GutMain = gut
	var now: TestStateGuard = TestStateGuard.snapshot(runner.get_tree())
	for leak: String in _baseline.diff(now):
		printerr("LEAK: %s %s" % [_script, leak.trim_prefix("LEAK ")])
	_baseline.restore(runner.get_tree())  # phase 2: the next script sees the baseline


func _restore_controls(mode: String) -> void:
	if LaunchArgs.value("--controls") != mode:
		var args: PackedStringArray = LaunchArgs.unknown()
		for flag: String in LaunchArgs.known():
			if LaunchArgs.has(flag) and flag != "--controls":
				@warning_ignore("return_value_discarded")
				args.append(flag + "=" + LaunchArgs.value(flag))
		@warning_ignore("return_value_discarded")
		args.append("--controls=" + mode)
		LaunchArgs.parse(args)
