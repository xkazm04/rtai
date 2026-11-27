extends GutTest
## n33 fight 04b: the shipped katana cut (katana_cut, a lunge) draws its wind-up cell from the
## press, the thrust from one tick before the sim's contact, then steps back through the recovery
## cell, the wind-up cell and the facing's guard cell, never one cell held over MAX_HOLD ticks.

const DT: float = SimClock.TICK_DT
## The view's clip on the press tick (ticks): pack_hit's late start plus the frame's own step
## (evidence/n33-fight/04-moves/phase_ticks.json: clip_t 0.05 s at tick 0).
const PRESS_CLIP: int = 3
const MAX_HOLD: int = 10
const EQ: String = RivetStrips.DIR + "p70/rivet_eq_katana.png"


func after_each() -> void:
	RivetThrust._hits.clear()
	RivetThrust.enabled = true
	RivetThrust.recover = true
	RivetThrust.staged = true


func _cut() -> MeleeHit:
	var t: MeleeTable = MeleeTable.weapon(&"katana")
	assert_true(t.single_swing, "the shipped katana swings katana_cut")
	return t.hits[0]


func _ph(h: MeleeHit) -> Vector3:
	return Vector3(h.windup, h.active, h.recovery) * DT


func _rig(clip: int, ph: Vector3, o: int = 0) -> CutRig:
	var rig: CutRig = autofree(CutRig.new())
	rig.face_to = o * PI * 0.25
	rig.clips.strike_ph = ph
	rig.clips.strike_t = clip * DT
	rig.clips.strike_hold = RivetWindup.HOLD_TICKS * DT
	return rig


func _path(clip: int, ph: Vector3, o: int = 0) -> String:
	var path: String = EQ if o != 4 else RivetStrips.DIR + "p70/rivet_eq_katana_left.png"
	return RivetThrust.path_or(_rig(clip, ph, o), "p70", &"katana", path)


func test_tick_0_draws_the_wind_up_and_the_sim_contact_the_cut() -> void:
	var h: MeleeHit = _cut()
	assert_gt(RivetThrust.lunge_ticks(&"katana", _ph(h)), 0, "katana_cut lunges")
	var windup: String = EQ.trim_suffix(".png") + RivetWindup.FILE
	var cut: String = EQ.trim_suffix(".png") + RivetThrust.FILE
	var contact: int = h.windup + PRESS_CLIP - 1  # combo.lands(): tick_in == windup
	assert_eq(_path(PRESS_CLIP, _ph(h)), windup, "the press: the blade cocked")
	assert_eq(_path(contact - 2, _ph(h)), windup, "two ticks before contact: still cocked")
	assert_eq(_path(contact - 1, _ph(h)), cut, "the cut one tick before the sim's contact")
	assert_eq(_path(contact, _ph(h)), cut, "the sim's contact: the cut")
	var left: String = RivetStrips.DIR + "p70/rivet_eq_katana" + RivetWindup.LEFT_FILE
	assert_eq(_path(PRESS_CLIP, _ph(h), 4), left, "turned left: the drawn left wind-up")


func test_the_recovery_steps_back_and_holds_no_cell_over_ten_ticks() -> void:
	var h: MeleeHit = _cut()
	var ph: Vector3 = _ph(h)
	var seen: Array[int] = []
	var run: int = 0
	var longest: int = 0
	for clip: int in range(h.windup + h.active, h.length() + RivetWindup.HOLD_TICKS + 1):
		var st: int = RivetThrust.stage(_rig(clip, ph), &"katana")
		run = run + 1 if not seen.is_empty() and seen[-1] == st else 1
		longest = maxi(longest, run)
		if seen.is_empty() or seen[-1] != st:
			seen.append(st)
	var want: Array[int] = [
		RivetThrust.Stage.RECOVER, RivetThrust.Stage.REWIND, RivetThrust.Stage.GUARD
	]
	assert_eq(seen, want, "follow-through, wind-up, guard")
	assert_lte(longest, MAX_HOLD, "no held cell")
	var end: int = h.length() + RivetWindup.HOLD_TICKS
	assert_eq(RivetThrust.stage(_rig(end, ph, 4), &"katana"), RivetThrust.Stage.REWIND, "left")


func test_the_settle_poses_the_facings_guard_cell_from_two_thirds_in() -> void:
	var h: MeleeHit = _cut()
	var rig: CutRig = _rig(h.length() + RivetWindup.HOLD_TICKS, _ph(h))
	rig.gun_out = true
	rig.set_meta(RivetFrames.WEAPON, "katana")
	var card: Sprite2D = autoqfree(Sprite2D.new())
	card.texture = load(EQ) as Texture2D
	card.hframes = RivetFrames.EQ_CELLS
	card.flip_h = true
	card.centered = false
	card.offset = Vector2(-card.texture.get_width() / 16.0, 0.0)  # RivetFrames._set_strip's
	card.set_meta(RivetFrames.ON, EQ)
	assert_eq(RivetThrust.path_or(rig, "p70", &"katana", EQ), EQ, "the equipped strip")
	assert_true(RivetThrust.settles(rig, card))
	RivetThrust.settle(rig, card, 1.0, 100.0)
	assert_eq(card.frame, RivetFrames.EQ_OCT[0], "the guard the clip's end shows")
	assert_false(card.flip_h)
	assert_eq(card.global_position, rig.global_position, "on his ground point")
	var first: int = h.windup + h.active + ceili((h.recovery + RivetWindup.HOLD_TICKS) * 2.0 / 3.0)
	rig.clips.strike_t = first * DT
	assert_true(RivetThrust.settles(rig, card), "the guard from two thirds into the recovery")
	rig.clips.strike_t = (first - 1) * DT
	assert_false(RivetThrust.settles(rig, card), "the re-chamber before it")
	rig.clips.strike_t = h.windup * DT
	assert_false(RivetThrust.settles(rig, card), "the wind-up: not the settle")


func test_staged_off_is_the_before() -> void:
	var h: MeleeHit = _cut()
	RivetThrust.staged = false
	var cut: String = EQ.trim_suffix(".png") + RivetThrust.FILE
	assert_eq(_path(PRESS_CLIP, _ph(h)), cut, "before: the thrust at the press")


func test_a_lunge_with_no_drawn_thrust_keeps_its_strips() -> void:
	var saw: MeleeHit = MeleeTable.weapon(&"chainsaw").hits[0]
	var ph: Vector3 = _ph(saw)
	var eq: String = RivetStrips.DIR + "p70/rivet_eq_chainsaw.png"
	var rig: CutRig = _rig(saw.length(), ph)
	rig.gun_out = true
	rig.set_meta(RivetFrames.WEAPON, "chainsaw")
	assert_eq(RivetThrust.path_or(rig, "p70", &"chainsaw", eq), eq, "its strike cell")
	var card: Sprite2D = autoqfree(Sprite2D.new())
	card.set_meta(RivetFrames.ON, eq)
	assert_false(RivetThrust.settles(rig, card), "no guard settle")
