extends GutTest
## n33 fight 02a (the owner's "melee weapons are visible smashing through enemies and nothing
## happened"): RivetSwipeView's crescent, the swing drawn in the octants whose cell shows no blade
## (RivetSwipe.BLADE_DRAWN 0), reaches the hit's reach plus the body radius the sweep tests
## (MeleeSweep.crosses), for every weapon Rivet holds. One number per weapon, not per facing.

## The swing row's reach with the sweep (sweep_reach_m where set) plus the 0.45 m body.
const DRAWN_M: Dictionary[StringName, float] = {
	&"claw": 1.85, &"chainsaw": 2.1, &"electro_baton": 2.65, &"katana": 2.7, &"plasma_sword": 2.65
}


func after_each() -> void:
	MeleeSweep.on = MeleeHit.default_sweep()
	MeleeHit.plasma_wide = false
	RivetSwipe.enabled = true


func _swing(id: StringName) -> MeleeHit:
	var t: MeleeTable = MeleeTable.shipped() if id == MeleeTable.CLAW else MeleeTable.weapon(id)
	assert_true(t.errors.is_empty(), "%s loads" % id)
	return t.hits[0]


func test_the_body_is_the_hurt_radius_the_sweep_adds() -> void:
	var f: Fighter = Fighter.new()
	assert_almost_eq(RivetSwipeView.BODY_M, f.radius_m, 0.0001)


func test_the_crescent_is_the_hit_reach_plus_the_body_for_every_weapon() -> void:
	MeleeSweep.on = true
	for id: StringName in DRAWN_M:
		var h: MeleeHit = _swing(id)
		var r: float = RivetSwipeView.radius_m(h.reach_m)
		assert_almost_eq(r, h.reach_m + RivetSwipeView.BODY_M, 0.0001, "%s: reach + body" % id)
		assert_almost_eq(r, DRAWN_M[id], 0.0001, "%s: the drawn radius" % id)


func test_sweep_off_keeps_the_before_clamp() -> void:
	MeleeSweep.on = false
	assert_almost_eq(RivetSwipeView.radius_m(2.25), RivetSwipeView.REACH_MAX_M, 0.0001)
	assert_almost_eq(RivetSwipeView.radius_m(0.5), RivetSwipeView.ARM_MIN_M, 0.0001)


## n33 fight 02b: one blade on screen, the reach drawn as its sweep, not a second blade.
func _strike_rig(weapon: StringName) -> CutRig:
	var rig: CutRig = add_child_autofree(CutRig.new())
	rig.plan = RivetPlan.build()
	var card: Sprite2D = Sprite2D.new()
	rig.add_child(card)
	rig.head_card = card
	card.set_meta(RivetFrames.ON, "x.png")
	rig.gun_out = true
	rig.set_meta(RivetFrames.WEAPON, weapon)
	rig.clips.strike_t = 0.05
	rig.clips.strike_ph = Vector3(0.1, 0.05, 0.1)
	return rig


func test_the_band_reaches_the_radius_and_starts_at_the_blade_tip() -> void:
	var px: float = SimConst.PX_PER_M
	var r: float = 2.7 * px
	var band: PackedVector2Array = RivetSwipeView.smear_band(Vector2.ZERO, r, -0.6, 0.4)
	var n: int = RivetSwipeView.STEPS + 1
	assert_eq(band.size(), n * 2)
	for s: int in n:
		assert_almost_eq(band[s].length(), r, 0.01, "outer %d at the reach" % s)
		assert_lt(band[n + s].length(), r - 0.5, "inner %d inside the reach" % s)
	assert_almost_eq(band[n - 1].angle(), 0.4, 0.0001, "the outer edge ends on the lead")
	assert_almost_eq(band[n].length(), RivetSwipeView.IN_M * px, 0.01, "the lead's inner edge")
	var tail_w: float = r - band[2 * n - 1].length()
	assert_almost_eq(tail_w, RivetSwipeView.MIN_BAND_M * px, 0.01, "thin at the trailing end")
	assert_almost_eq(band[2 * n - 1].angle(), -0.6, 0.0001)


func test_the_band_stays_a_band_when_the_reach_is_short() -> void:
	var px: float = SimConst.PX_PER_M
	var band: PackedVector2Array = RivetSwipeView.smear_band(Vector2.ZERO, 1.1 * px, 0.0, 1.0)
	var n: int = RivetSwipeView.STEPS + 1
	assert_almost_eq(band[n].length(), (1.1 - RivetSwipeView.MIN_BAND_M) * px, 0.01)


func test_the_smear_draws_in_every_facing_of_a_strike() -> void:
	for w: StringName in [&"katana", &"chainsaw", &"electro_baton", &"plasma_sword", &""]:
		for o: int in 8:
			assert_true(RivetSwipeView.smears(_strike_rig(w), o), "%s %d" % [w, o])
	var idle: CutRig = _strike_rig(&"katana")
	idle.clips.strike_t = -1.0
	assert_false(RivetSwipeView.smears(idle, 0), "no strike, no smear")


func test_plasma_wide_keeps_its_own_fan() -> void:
	MeleeHit.plasma_wide = true
	for o: int in 8:
		var rig: CutRig = _strike_rig(&"plasma_sword")
		assert_eq(RivetSwipeView.smears(rig, o), RivetSwipe.needs_arc(rig, o), "plasma %d" % o)
	assert_true(RivetSwipeView.smears(_strike_rig(&"katana"), 0))
	MeleeHit.plasma_wide = false
	RivetSwipe.enabled = false
	assert_false(RivetSwipeView.smears(_strike_rig(&"katana"), 1), "--rivet-swipe=off: none")
	RivetSwipe.enabled = true
