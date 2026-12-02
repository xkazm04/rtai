extends GutTest
## HintLayer (UX-09): a done hint is saved to hints_done (a second run shows none), resetting
## hints_done brings them back, hints_enabled off shows nothing, and the plate text names the
## bound keys.

var _guard: TestStateGuard = null

var _store: SettingsStore = null


func before_all() -> void:
	_guard = TestStateGuard.snapshot()


func after_all() -> void:
	_guard.restore()  # the shipped InputMap these tests install (09 CH-04)


func before_each() -> void:
	_store = SettingsStore.open("", "")
	PlayerActions.shipped().install()


func _layer() -> HintLayer:
	var layer: HintLayer = HintLayer.new()
	layer.store = _store
	add_child_autofree(layer)
	return layer


func test_done_hints_are_saved_and_a_second_run_shows_none() -> void:
	var a: HintLayer = _layer()
	assert_eq(a.step({"t_s": 0.0, "presses": {}}), "move_aim_fire")
	for id: String in ["move_aim_fire", "dash", "guard", "reload"]:
		var row: Dictionary = a.rules._row(id)
		var rule: Dictionary = row["done"]
		var presses: Dictionary = {}
		for act: Variant in rule.get("actions", []):
			presses[act] = 99
		assert_ne(a.step({"t_s": 1.0, "presses": presses}), id, "%s done" % id)
		a.rules._presses_at = {}
	var saved: Array = _store.value(&"hints_done")
	assert_gte(saved.size(), 3)
	var b: HintLayer = _layer()
	for id: Variant in saved:
		assert_does_not_have([b.step({"t_s": 0.0, "presses": {}})], str(id))
	_store.reset(&"hints_done")
	var c: HintLayer = _layer()
	assert_eq(c.step({"t_s": 0.0, "presses": {}}), "move_aim_fire", "reset brings them back")


func test_disabled_hides_the_plate() -> void:
	_store.set_value(&"hints_enabled", false)
	var layer: HintLayer = _layer()
	layer._process(0.0)
	assert_false(layer.plate.visible)


func test_plate_names_the_keys() -> void:
	var layer: HintLayer = _layer()
	layer._process(0.0)
	assert_true(layer.plate.visible)
	assert_string_contains(layer.label.text, "[LMB]")
