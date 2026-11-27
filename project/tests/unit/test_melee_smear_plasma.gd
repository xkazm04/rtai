extends GutTest
## n32 melee 02h: under --plasma-wide the plasma sword's smear (tint PLASMA_AMBER) keeps the whole
## cut up to PLASMA_MAX_SPAN and stands PLASMA_LINGER frames after it; flag off (or another tint)
## keeps KEEP, MAX_SPAN and LINGER.

var _was: bool = MeleeHit.plasma_wide


func after_each() -> void:
	MeleeHit.plasma_wide = _was


func _cut(wide: bool, weapon: StringName, degs: Array[float]) -> MeleeSmearView:
	MeleeHit.plasma_wide = wide
	var v: MeleeSmearView = MeleeSmearView.new()
	add_child_autofree(v)
	v._n7 = 0
	v.tint = MeleeSmearView.tint_of(weapon)
	for d: float in degs:
		v.feed(Vector2.ZERO, deg_to_rad(d), 40.0, true)
	return v


func _sweep() -> Array[float]:
	var out: Array[float] = []
	for i: int in 11:
		out.append(-101.0 + 20.2 * i)  # the wide cut, -101 to +101
	return out


func _span(v: MeleeSmearView) -> float:
	var fan: PackedFloat32Array = v.fan()
	return rad_to_deg(absf(fan[-1] - fan[0]))


func test_flag_on_plasma_keeps_the_whole_202_degree_cut() -> void:
	var v: MeleeSmearView = _cut(true, &"plasma_sword", _sweep())
	assert_true(v.plasma())
	assert_eq(v.steps(), 11, "every angle of the cut kept")
	assert_almost_eq(_span(v), 202.0, 0.01)
	assert_almost_eq(MeleeSmearView.PLASMA_MAX_SPAN, deg_to_rad(210.0), 0.0001)


func test_flag_on_plasma_stands_through_the_linger_then_wipes() -> void:
	var v: MeleeSmearView = _cut(true, &"plasma_sword", _sweep())
	for f: int in MeleeSmearView.PLASMA_LINGER:
		v.feed(Vector2.ZERO, 0.0, 40.0, false)
		assert_eq(v.steps(), 11, "whole at frame %d" % f)
	assert_gt(v.fade(), 0.6, "still strong at the linger's end")
	for f: int in MeleeSmearView.PLASMA_WIPE + 1:
		v.feed(Vector2.ZERO, 0.0, 40.0, false)
	assert_eq(v.steps(), 0, "wiped after PLASMA_WIPE")


func test_flag_off_and_other_blades_keep_the_old_fan() -> void:
	for c: Array in [[false, &"plasma_sword"], [true, &"katana"], [true, &"electro_baton"]]:
		var wide: bool = c[0]
		var weapon: StringName = c[1]
		var v: MeleeSmearView = _cut(wide, weapon, _sweep())
		assert_false(v.plasma(), str(c))
		assert_eq(v.steps(), MeleeSmearView.KEEP, str(c))
		assert_almost_eq(_span(v), 60.6, 0.01, str(c))
	assert_eq(MeleeSmearView.KEEP, 4)
	assert_eq(MeleeSmearView.LINGER, 4)
	assert_almost_eq(MeleeSmearView.MAX_SPAN, deg_to_rad(150.0), 0.0001)
