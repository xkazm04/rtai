extends GutTest
## n33 04c: a round snaps Rivet's drawn figure back along the barrel in every facing, harder for
## a heavier gun, about his boot line, and back to rest on its rest tick (12 to 18)
## (RivetLean.push_m, snap_card). The tip of n17 (RivetLean.rad) is test_rivet_lean's.

const H_M: float = 1.65


func after_each() -> void:
	RivetLean.snap = true
	RivetLean.kick = true


func _rig(weapon: StringName, o: int) -> CutRig:
	var rig: CutRig = autofree(CutRig.new())
	rig.gun_out = true
	rig.set_meta(RivetFrames.WEAPON, String(weapon))
	rig.face_to = o * PI * 0.25
	return rig


func _shot(rig: CutRig) -> Vector2:
	rig.clips.shoot(1.0)
	rig.clips.sample(rig, SimClock.TICK_DT)
	return RivetLean.push_m(rig)


func test_every_facing_pushes_back_along_the_barrel() -> void:
	for o: int in 8:
		var push: Vector2 = _shot(_rig(&"pistol", o))
		var aim: Vector2 = Vector2.from_angle(o * PI * 0.25)
		assert_almost_eq(push.length(), RivetLean.snap_of(&"pistol").x, 1e-4, "full at %d" % o)
		assert_almost_eq(push.normalized().dot(aim), -1.0, 1e-4, "opposite the aim at %d" % o)
	assert_lt(_shot(_rig(&"pistol", 2)).y, -0.1, "facing 90: pushed up the screen")
	assert_gt(_shot(_rig(&"pistol", 6)).y, 0.1, "facing 270: pushed down the screen")


func test_a_heavier_gun_kicks_harder() -> void:
	var pistol: float = _shot(_rig(&"pistol", 0)).length()
	var cannon: float = _shot(_rig(&"hand_cannon", 0)).length()
	var rocket: float = _shot(_rig(&"rocket_launcher", 6)).length()
	var gatling: float = _shot(_rig(&"gatling", 0)).length()
	assert_gt(cannon, pistol * 1.5, "the hand cannon over the pistol")
	assert_gt(rocket, pistol * 1.5, "the rocket over the pistol")
	assert_lt(gatling, pistol * 0.6, "a gatling round is a shudder")
	assert_almost_eq(RivetLean.snap_of(&"hand_cannon").x, 0.55, 1e-4, "the hand cannon pin")
	assert_almost_eq(RivetLean.snap_of(&"pistol").x, 0.30, 1e-4, "the pistol pin")
	assert_eq(RivetLean.snap_of(&"ray_gun"), RivetLean.SNAP_DEFAULT, "a gun the table lacks")


func test_it_holds_then_eases_to_rest_by_its_rest_tick() -> void:
	var rig: CutRig = _rig(&"hand_cannon", 4)
	var last: float = _shot(rig).length()
	var hold: int = int(RivetLean.snap_of(&"hand_cannon").y)
	var rest: int = int(RivetLean.snap_of(&"hand_cannon").z)
	for t: int in range(1, rest + 1):
		rig.clips.sample(rig, SimClock.TICK_DT)
		var now: float = RivetLean.push_m(rig).length()
		if t <= hold:
			assert_almost_eq(now, last, 1e-4, "held at %d" % t)
		assert_true(now <= last + 1e-5, "never grows back at %d" % t)
		last = now
	assert_eq(RivetLean.push_m(rig), Vector2.ZERO, "at rest by the rest tick")


func test_a_new_round_restarts_the_snap() -> void:
	var rig: CutRig = _rig(&"gatling", 0)
	var first: float = _shot(rig).length()
	for i: int in 2:
		rig.clips.sample(rig, SimClock.TICK_DT)
		@warning_ignore("return_value_discarded")
		RivetLean.push_m(rig)
	assert_lt(RivetLean.push_m(rig).length(), first * 0.5, "eased off before the next round")
	assert_almost_eq(_shot(rig).length(), first, 1e-4, "the next round snaps again")


func test_the_boots_stay_and_the_gun_moves() -> void:
	for o: int in [0, 2, 4, 6]:
		var rig: CutRig = _rig(&"hand_cannon", o)
		@warning_ignore("return_value_discarded")
		_shot(rig)
		var card: Sprite2D = add_child_autofree(Sprite2D.new())
		card.global_scale = Vector2(0.48, 0.48)
		var rest: Transform2D = card.get_global_transform()
		RivetLean.snap_card(rig, card, H_M)
		var now: Transform2D = card.get_global_transform()
		for x: float in [-30.0, 0.0, 30.0]:
			var foot: Vector2 = now * Vector2(x, 0.0) - rest * Vector2(x, 0.0)
			assert_lt(foot.length(), 0.01, "boot line planted at %d" % o)
		var gun: Vector2 = Vector2(0.0, -RivetLean.SNAP_REF * H_M * 32.0 / 0.48)
		var moved: Vector2 = now * gun - rest * gun
		var want: Vector2 = RivetLean.push_m(rig) * 32.0
		assert_almost_eq(moved.x, want.x, 0.05, "the gun's push x at %d" % o)
		assert_almost_eq(moved.y, want.y, 0.05, "the gun's push y at %d" % o)


func test_off_a_throw_or_a_strike_draws_no_snap() -> void:
	var rig: CutRig = _rig(&"pistol", 0)
	@warning_ignore("return_value_discarded")
	_shot(rig)
	RivetLean.snap = false
	assert_eq(RivetLean.push_m(rig), Vector2.ZERO, "snap off = the before")
	RivetLean.snap = true
	RivetLean.kick = false
	assert_eq(RivetLean.push_m(rig), Vector2.ZERO, "--rivet-kick=off = no kick at all")
	RivetLean.kick = true
	rig.clips.strike_t = 0.05
	assert_eq(RivetLean.push_m(rig), Vector2.ZERO, "a strike leans, it does not kick")
	var throw: CutRig = _rig(&"molotov", 0)
	throw.clips.shoot(-1.6)
	assert_eq(RivetLean.push_m(throw), Vector2.ZERO, "a throw swings forward instead")


func test_the_kick_eases_out_before_the_clock_ends_not_pops() -> void:
	for gun: StringName in [&"pistol", &"hand_cannon"]:
		var rig: CutRig = _rig(gun, 0)
		var peak: float = _shot(rig).length()
		var last: float = peak
		var tick: int = 0
		while rig.clips.recoil > 0.0:
			tick += 1
			rig.clips.sample(rig, SimClock.TICK_DT)
			var now: float = RivetLean.push_m(rig).length()
			assert_true(now <= last + 1e-5, "%s never rises at %d" % [gun, tick])
			if rig.clips.recoil > 0.0:
				last = now
		assert_lt(last, peak * 0.05, "%s is eased out on the last live tick" % gun)
