extends GutTest
## n45 wanted-sign: the free-roam paper with the wanted signs (HudWanted): there only while he is
## wanted, one nod a change, thin only after a while unseen, and nowhere but in free roam.


func _run(w: HudWanted, level: int, seen: bool, ticks: int) -> void:
	for i: int in ticks:
		w.step(level, seen, 1)


func _sign() -> HudWanted:
	var w: HudWanted = HudWanted.new()
	autofree(w)
	return w


func test_nothing_while_nobody_wants_him() -> void:
	var w: HudWanted = _sign()
	_run(w, 0, false, 600)
	assert_false(w.shown())
	assert_false(w.nodding())


func test_it_comes_with_the_level_and_goes_when_it_is_over() -> void:
	var w: HudWanted = _sign()
	_run(w, 1, true, int(HudWanted.IN_TICKS))
	assert_almost_eq(w.presence, 1.0, 0.001)
	_run(w, 0, false, HudWanted.OVER_TICKS - 1)
	assert_almost_eq(w.presence, 1.0, 0.001, "the empty signs are seen before it leaves")
	_run(w, 0, false, int(HudWanted.OUT_TICKS) + 2)
	assert_false(w.shown())


func test_one_nod_for_each_change() -> void:
	var w: HudWanted = _sign()
	_run(w, 1, true, 100)
	assert_false(w.nodding())
	assert_eq(w.sway(), Vector3.ZERO)
	_run(w, 3, true, 6)
	assert_true(w.nodding())
	assert_gt(w.sway().y, 0.0)
	assert_eq(w.changed, 2)
	assert_gt(w.pip_k(2), 1.0)
	assert_eq(w.pip_k(0), 1.0)
	_run(w, 3, true, HudWanted.NOD_TICKS)
	assert_false(w.nodding(), "once, not again and again")
	_run(w, 2, false, 1)
	assert_eq(w.changed, 2, "the sign that went")


func test_reduced_motion_does_not_nod() -> void:
	var w: HudWanted = _sign()
	w.still = true
	_run(w, 1, true, 20)
	_run(w, 2, true, 6)
	assert_eq(w.sway(), Vector3.ZERO)
	assert_eq(w.pip_k(1), 1.0)


func test_thin_only_after_a_while_unseen_and_solid_at_a_change() -> void:
	var w: HudWanted = _sign()
	_run(w, 2, true, 100)
	for i: int in 20:  # out of sight and in again: it does not flicker
		_run(w, 2, false, HudWanted.UNSEEN_TICKS - 1)
		assert_eq(w.thin, 1.0)
		_run(w, 2, true, 1)
	_run(w, 2, false, HudWanted.UNSEEN_TICKS + int(HudWanted.THIN_WAY_TICKS))
	assert_almost_eq(w.thin, HudWanted.THIN_A, 0.001)
	_run(w, 1, false, int(HudWanted.THIN_WAY_TICKS))
	assert_almost_eq(w.thin, 1.0, 0.001, "the drop is told solid")
	_run(w, 1, false, HudWanted.NOD_TICKS + int(HudWanted.THIN_WAY_TICKS))
	assert_almost_eq(w.thin, HudWanted.THIN_A, 0.001)
	_run(w, 1, true, int(HudWanted.THIN_WAY_TICKS))
	assert_almost_eq(w.thin, 1.0, 0.001)


func test_a_gap_in_a_chase_by_car_is_no_escape() -> void:
	var w: HudWanted = _sign()
	_run(w, 3, true, 100)
	_run(w, 3, false, 270)  # the longest one counted, seed 4
	assert_eq(w.thin, 1.0)
	assert_lt(HudWanted.UNSEEN_TICKS, 600, "thin before the quickest level falls")


func test_a_held_frame_moves_nothing() -> void:
	var w: HudWanted = _sign()
	_run(w, 2, true, 14)
	var before: Vector3 = w.sway()
	for i: int in 30:
		w.step(2, true, 0)
	assert_eq(w.sway(), before)


func test_off_by_default_and_mounted_by_free_roam_alone() -> void:
	var hud: HudView = HudView.new()
	autofree(hud)
	assert_null(HudWanted.mount(hud, 3, false), "the switch is off")
	var callers: PackedStringArray = PackedStringArray()
	for dir: String in ["res://boot", "res://boot/collect_call", "res://boot/collect_call/view"]:
		for file: String in DirAccess.get_files_at(dir):
			var path: String = dir.path_join(file)
			if file.ends_with(".gd") and "HudWanted" in FileAccess.get_file_as_string(path):
				@warning_ignore("return_value_discarded")
				callers.append(file)
	assert_eq(callers, PackedStringArray(["roam_world.gd"]))
