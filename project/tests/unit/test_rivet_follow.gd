extends GutTest
## n33 fight 04h: the drawing follows the sim. A blade's drawn strike cell eases to the guard by
## its last cut tick + 7 (follow-through FOLLOW_KEEP = 6 ticks), whatever the clip's own hold does.

const DT: float = SimClock.TICK_DT
## Swing rows (data/tables/melee_weapons.json single_swing): windup, active, recovery ticks.
const SWINGS: Dictionary[StringName, Vector3] = {
	&"electro_baton": Vector3(4, 3, 14),
	&"plasma_sword": Vector3(8, 6, 19),
	&"chainsaw": Vector3(12, 4, 18),
}


func after_each() -> void:
	RivetWindup.follow = true
	MeleeHit.plasma_wide = false


func _rig(ph: Vector3, clip: int) -> CutRig:
	var rig: CutRig = autofree(CutRig.new())
	rig.clips.strike_ph = ph * DT
	rig.clips.strike_t = clip * DT
	rig.clips.strike_hold = RivetWindup.HOLD_TICKS * DT
	return rig


func test_last_cut_tick_rounds_fractional_and_exact_recovery_endpoints() -> void:
	# The baton's 14 recovery ticks contribute 1.68 ticks after wind-up and active.
	assert_eq(RivetWindup.last_cut_tick(_rig(SWINGS[&"electro_baton"], 0)), 10)
	# With 25 recovery ticks the window ends exactly at tick 10, so the last cut is 11.
	assert_eq(RivetWindup.last_cut_tick(_rig(Vector3(4, 3, 25), 0)), 11)


func test_baton_returns_to_guard_at_the_half_tick_before_tick_seventeen() -> void:
	var rig: CutRig = _rig(SWINGS[&"electro_baton"], 16)
	assert_false(RivetWindup.past_follow(rig))
	rig.clips.strike_t = 16.5 * DT
	assert_true(RivetWindup.past_follow(rig))
	rig.clips.strike_t = 17 * DT
	assert_true(RivetWindup.past_follow(rig))


func test_every_blade_is_back_in_guard_by_its_last_cut_plus_seven() -> void:
	for weapon: StringName in SWINGS:
		var ph: Vector3 = SWINGS[weapon]
		var last: int = RivetWindup.last_cut_tick(_rig(ph, 0))
		var end: int = int(ph.x + ph.y + ph.z) + RivetWindup.HOLD_TICKS
		assert_gt(last, int(ph.x), "%s: the cut is past the wind-up" % weapon)
		for clip: int in range(0, end + 1):
			var rig: CutRig = _rig(ph, clip)
			assert_eq(RivetWindup.past_follow(rig), clip >= last + 7, "%s at %d" % [weapon, clip])
			assert_eq(
				RivetStrips.fire_latched(rig), clip < last + 7, "%s latch %d" % [weapon, clip]
			)


func test_the_clip_and_the_next_swing_are_untouched() -> void:
	var rig: CutRig = _rig(SWINGS[&"electro_baton"], 18)
	assert_true(RivetWindup.past_follow(rig))
	assert_true(RivetWindup.struck(rig), "struck keeps the clip's hold")
	rig.clips.strike_t = -1.0
	assert_false(RivetWindup.past_follow(rig), "no strike")
	RivetWindup.follow = false
	rig.clips.strike_t = 18 * DT
	assert_false(RivetWindup.past_follow(rig), "the flag off is the before")


func test_the_plasma_sword_wide_blade_ends_with_the_follow_through() -> void:
	MeleeHit.plasma_wide = true
	var ph: Vector3 = SWINGS[&"plasma_sword"]
	var last: int = RivetWindup.last_cut_tick(_rig(ph, 0))
	assert_true(RivetSwipe.plasma_held(_rig(ph, last), &"plasma_sword"), "at the last cut")
	assert_true(RivetSwipe.plasma_held(_rig(ph, last + 6), &"plasma_sword"), "kept 6 ticks")
	assert_false(RivetSwipe.plasma_held(_rig(ph, last + 7), &"plasma_sword"), "guard by +7")
