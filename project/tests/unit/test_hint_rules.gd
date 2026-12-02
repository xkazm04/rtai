extends GutTest
## HintRules (UX-09): rule timelines over snapshots. One plate at a time, priority order, done by
## presses or by time, triggers, never over a subtitle, a done id never returns, quest mode off.


func _rules() -> HintRules:
	return HintRules.shipped()


func _snap(t: float, presses: Dictionary = {}, extra: Dictionary = {}) -> Dictionary:
	var s: Dictionary = {"t_s": t, "presses": presses, "weapons": 1, "hp_frac": 1.0}
	s.merge(extra, true)
	return s


func test_table_loads() -> void:
	assert_eq(_rules().rows.size(), 11)


func test_first_hint_is_the_highest_priority_start_hint() -> void:
	assert_eq(_rules().step(_snap(0.0)), "move_aim_fire")


func test_presses_retire_a_hint_and_the_next_shows() -> void:
	var r: HintRules = _rules()
	assert_eq(r.step(_snap(0.0)), "move_aim_fire")
	assert_eq(r.step(_snap(1.0, {"fire": 2})), "move_aim_fire", "2 of 3 shots")
	assert_eq(r.step(_snap(2.0, {"fire": 3})), "dash")
	assert_has(r.done, "move_aim_fire")


func test_presses_before_the_hint_showed_do_not_count() -> void:
	var r: HintRules = _rules()
	r.done.append("move_aim_fire")
	assert_eq(r.step(_snap(0.0, {"dash": 5})), "dash")
	assert_eq(r.step(_snap(1.0, {"dash": 5})), "dash")
	assert_eq(r.step(_snap(2.0, {"dash": 6})), "guard")


func test_weapon_pickup_triggers_the_switch_hint_over_lower_ones() -> void:
	var r: HintRules = _rules()
	r.done.append_array(["move_aim_fire", "dash"])
	assert_eq(r.step(_snap(0.0)), "guard")
	assert_eq(r.step(_snap(1.0, {"guard": 1}, {"weapons": 2})), "weapon_switch")


func test_ghost_ready_triggers_the_deploy_hint() -> void:
	var r: HintRules = _rules()
	r.done.append_array(["move_aim_fire", "dash", "guard", "reload"])
	assert_eq(r.step(_snap(0.0)), "")
	assert_eq(r.step(_snap(1.0, {}, {"ghost_ready": true})), "ghost_deploy")
	assert_eq(r.step(_snap(2.0, {"ghost_deploy_4": 1}, {"ghost_ready": true})), "")


func test_timed_hint_retires_after_its_seconds() -> void:
	var r: HintRules = _rules()
	r.done.append_array(["move_aim_fire", "dash", "guard", "reload"])
	assert_eq(r.step(_snap(10.0, {}, {"hp_frac": 0.2})), "low_health")
	assert_eq(r.step(_snap(14.9, {}, {"hp_frac": 0.2})), "low_health")
	assert_eq(r.step(_snap(15.0, {}, {"hp_frac": 0.2})), "")


func test_guard_broken_trigger() -> void:
	var r: HintRules = _rules()
	r.done.append_array(["move_aim_fire", "dash", "guard", "reload"])
	assert_eq(r.step(_snap(0.0, {}, {"guard_broken": true})), "guard_broken")


func test_never_over_a_subtitle_but_the_hint_waits() -> void:
	var r: HintRules = _rules()
	assert_eq(r.step(_snap(0.0, {}, {"subtitle": true})), "")
	assert_eq(r.current, "move_aim_fire")
	assert_eq(r.step(_snap(1.0)), "move_aim_fire")


func test_one_plate_at_a_time() -> void:
	var r: HintRules = _rules()
	assert_eq(r.step(_snap(0.0)), "move_aim_fire")
	assert_eq(r.step(_snap(1.0, {}, {"ghost_ready": true, "hp_frac": 0.1})), "move_aim_fire")


func test_a_done_profile_shows_nothing() -> void:
	var r: HintRules = _rules()
	for row: Dictionary in r.rows:
		r.done.append(str(row["id"]))
	assert_eq(r.step(_snap(0.0, {}, {"ghost_ready": true, "hp_frac": 0.1})), "")


func test_quest_mode_shows_no_test_hints() -> void:
	var r: HintRules = _rules()
	r.mode = "quest"
	assert_eq(r.step(_snap(0.0)), "")


func test_hp_at_the_threshold_does_not_trigger() -> void:
	var r: HintRules = _rules()
	assert_false(r.triggered("hp_below", _snap(0.0, {}, {"hp_frac": HintRules.HP_LOW})))
	assert_true(r.triggered("hp_below", _snap(0.0, {}, {"hp_frac": HintRules.HP_LOW - 0.01})))


func test_car_hints_from_07s_hooks() -> void:
	var r: HintRules = _rules()
	r.done.append_array(["move_aim_fire", "dash", "guard", "reload"])
	assert_eq(r.step(_snap(0.0, {}, {"car_near": true})), "car_enter")
	assert_eq(r.step(_snap(1.0, {"car": 1}, {"car_burning": true})), "car_exit", "fire beats all")
	assert_eq(r.step(_snap(2.0, {"car": 2})), "")
	assert_eq(r.step(_snap(3.0, {}, {"driveby_refused": true})), "driveby_refused")
