extends GutTest
## HudVitals (UX-13): the fraction, the tail that holds then drains, hidden with the setting off,
## never shown headless, and CombatOverlays mounts it once.


func _vitals(hp: float, max_hp: float, on: bool) -> HudVitals:
	var rivet: Fighter = Fighter.new()
	rivet.max_hp = max_hp
	rivet.hp = hp
	var v: HudVitals = HudVitals.new()
	v.rivet_of = func() -> Fighter: return rivet
	v.store = SettingsStore.open("", "")
	v.store.set_value(&"hud_vitals", on)
	return autofree(v)


func test_fraction() -> void:
	assert_almost_eq(_vitals(25.0, 100.0, true).fraction(), 0.25, 0.0001)


func test_tail_holds_then_drains() -> void:
	var v: HudVitals = _vitals(100.0, 100.0, true)
	v.advance(0.1)
	v._rivet().hp = 40.0
	v.advance(0.1)
	assert_almost_eq(v.tail, 1.0, 0.0001, "holds after the drop")
	for i: int in 30:
		v.advance(0.1)
	assert_almost_eq(v.tail, 0.4, 0.0001, "drained to the hp")


func test_hidden_with_the_setting_off_and_headless() -> void:
	assert_false(_vitals(50.0, 100.0, false).shown())
	var v: HudVitals = _vitals(50.0, 100.0, true)
	assert_true(v.shown())
	add_child(v)
	v._process(0.0)
	assert_false(v.visible, "never drawn headless")
	remove_child(v)
