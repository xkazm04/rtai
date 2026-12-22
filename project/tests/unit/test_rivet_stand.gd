extends GutTest
## n44 stand (`--stand-n44`): the repainted stand, and one metal and one size for the bare Rivet.

const ARTS: Array[String] = ["p70", "p55"]
const VIEWS: Array[String] = ["tilt70", "tilt"]

var _was: ViewMode


func before_each() -> void:
	_was = ViewMode._shared
	_flags("on")


func after_each() -> void:
	ViewMode._shared = _was
	LaunchArgs.parse()


func _flags(on: String) -> void:
	LaunchArgs.parse(PackedStringArray(["--rivet-feel=on", "--halves-n43=on", "--stand-n44=" + on]))


## A drawn, bare Rivet facing octant `o`, moving at `speed` px/s; `strike` seconds into a jab.
func _rig(o: int, speed: float, strike: float = -1.0) -> CutRig:
	var rig: CutRig = add_child_autofree(CutRig.new())
	rig.plan = RivetPlan.build()
	for n: StringName in [&"head", &"body"]:
		var node: Node2D = Node2D.new()
		rig.add_child(node)
		rig.set(n, node)
	var card: Sprite2D = Sprite2D.new()
	card.centered = false
	rig.head.add_child(card)
	rig.head_card = card
	rig.set_meta(RivetBeats.META, RivetBeats.new())
	rig.face_to = o * PI * 0.25
	rig.vel_in = Vector2.from_angle(rig.face_to) * speed
	rig.speed_now = speed
	rig.t_alive = 10.0
	RivetFrames.step(rig)
	if strike >= 0.0:
		rig.clips.strike(rig, 0.05, 0.1, 0.2, BodyPlan.L)
		rig.clips.strike_t = strike
		RivetFrames.step(rig)
	return rig


func _on(rig: CutRig) -> String:
	return str(rig.head_card.get_meta(RivetFrames.ON))


func _rgb(c: Color) -> Color:
	return Color(c.r, c.g, c.b)


func test_the_repainted_strip_stands_in_the_shipped_cells() -> void:
	for art: String in ARTS:
		var path: String = RivetStand.base(art)
		assert_string_contains(path, "/stand/")
		var now: Texture2D = load(path)
		var was: Texture2D = load(RivetStrips.DIR + art + "/" + RivetStrips.BASE)
		assert_eq(now.get_size(), was.get_size(), art)
		assert_eq(RivetRes.of(path), RivetWalk.RES, art)
		assert_eq(RivetStrips.cells_of(path, false), RivetFrames.BASE_CELLS, art)
		assert_eq(RivetStrips.foot_px(path), RivetFrames.PAD_PX, art)
		assert_has(Array(RivetStripWarm.paths(art, [])), path, "loaded before he needs it")


func test_off_is_the_shipped_stand_in_its_own_colours() -> void:
	_flags("off")
	for i: int in ARTS.size():
		ViewMode._shared = ViewMode.of(VIEWS[i])
		var rig: CutRig = _rig(2, 0.0)
		assert_eq(_on(rig), RivetStrips.DIR + ARTS[i] + "/" + RivetStrips.BASE)
		assert_eq(_rgb(rig.head_card.self_modulate), Color.WHITE)
		assert_eq(RivetLevel.size(RivetStrips.DIR + ARTS[i] + "/rivet_guard.png", 0), 1.0)


## Standing, walking and striking from a stand: each sheet takes its measured gain.
func test_every_bare_card_is_brought_to_one_metal() -> void:
	for view: String in VIEWS:
		ViewMode._shared = ViewMode.of(view)
		for o: int in 8:
			for rig: CutRig in [_rig(o, 0.0), _rig(o, 200.0), _rig(o, 0.0, 0.1)]:
				var card: Sprite2D = rig.head_card
				var want: Color = RivetLevel.gain(_on(rig), card.frame, Color.BLACK)
				assert_ne(want, Color.BLACK, "%s is measured" % _on(rig))
				assert_true(_rgb(card.self_modulate).is_equal_approx(want), _on(rig))


## On running legs each half carries the metal in its own tint, so the card itself stays white.
func test_a_half_is_not_levelled_twice() -> void:
	ViewMode._shared = ViewMode.of("tilt")
	var rig: CutRig = _rig(7, 200.0, 0.1)
	assert_true(RivetHalves.split(rig))
	assert_eq(_rgb(rig.head_card.self_modulate), Color.WHITE)
	var upper: RivetHalfSheet = rig.head_card.get_meta(RivetHalfSheet.META)
	var whole: Color = RivetLevel.gain(_on(rig), rig.head_card.frame, Color.BLACK)
	assert_true(upper._tint.is_equal_approx(whole), "the level the strike has when he stands")


## The stand is packed at his running size at both pitches, the boss pitch's strip factor included.
func test_he_stands_at_his_running_size() -> void:
	for i: int in ARTS.size():
		ViewMode._shared = ViewMode.of(VIEWS[i])
		var path: String = RivetStand.base(ARTS[i])
		assert_almost_eq(RivetHips.starts(path, 0) * RivetFit.of(ARTS[i]), 1.0, 0.002)


## The graded run is only another texture: strip, cut, stride and level keep the shipped path.
func test_the_graded_run_is_the_same_grid() -> void:
	var run: String = RivetStrips.DIR + RivetStand.RUN
	_flags("off")
	assert_eq(RivetStand.sheet(run), run)
	_flags("on")
	var street: String = run.replace("p55", "p70")
	assert_eq(RivetStand.sheet(street), street)
	var graded: String = RivetStand.sheet(run)
	assert_ne(graded, run)
	var shipped: Texture2D = load(run)
	var drawn: Texture2D = load(graded)
	assert_eq(drawn.get_size(), shipped.get_size())


## Crossed arms once read as a wider helmet, and he shrank by a fifth in every block.
func test_he_keeps_his_size_in_a_block_and_a_hit() -> void:
	_flags("on")
	for art: String in ["p55", "p70"]:
		for sheet: String in ["rivet_guard.png", "rivet_beat.png"]:
			var path: String = RivetStrips.DIR + art + "/" + sheet
			var first: float = RivetLevel.size(path, 0)
			assert_between(first, 0.95, 1.15, path)
			for frame: int in 20:
				assert_eq(RivetLevel.size(path, frame), first, "%s %d" % [path, frame])


## Up-left at the boss pitch the strike's body turns about the collar; his running legs do not.
func test_the_bent_strike_turns_over_legs_that_stay() -> void:
	ViewMode._shared = ViewMode.of("tilt")
	var legs: Array[Transform2D] = []
	for on: String in ["off", "on"]:
		_flags(on)
		var rig: CutRig = _rig(5, 200.0, 0.1)
		assert_true(RivetHalves.split(rig))
		var turned: bool = absf(rig.head_card.global_rotation) > 0.1
		assert_eq(turned, on == "on", on)
		var low: Sprite2D = rig.head_card.get_node(RivetHalves.LEGS)
		legs.append(low.global_transform)
	assert_almost_eq(legs[0].origin, legs[1].origin, Vector2(0.01, 0.01))
	assert_almost_eq(legs[0].get_rotation(), legs[1].get_rotation(), 0.0001)


## Every armed sheet has its factor to the bare stand's metal: one a facing on a walk or run grid,
## one for all the cells of a strip, so he does not flicker when he fires. Off, nothing changes.
func test_the_armed_sheets_take_the_bare_metal() -> void:
	var dir: String = RivetStrips.DIR + "p55/rivet_"
	var strip: String = dir + "eq_pistol.png"
	_flags("off")
	assert_eq(RivetLevel.gain(strip, 0), Color.WHITE)
	assert_false(RivetLevel.knows(strip))
	_flags("on")
	for file: String in ["eq_pistol", "eq_pistol_left", "eq_pistol_diag", "reload_pistol"]:
		assert_true(RivetLevel.knows(dir + file + ".png"), file)
	assert_eq(RivetLevel.gain(strip, 0), RivetLevel.gain(strip, 6), "the fire cell")
	var run: String = dir + "run8_eq_pistol.png"
	assert_eq(RivetLevel.gain(run, 8), RivetLevel.gain(run, 15), "one facing")
	assert_ne(RivetLevel.gain(run, 0), RivetLevel.gain(run, 8), "two facings")
