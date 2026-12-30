extends GutTest
## n45 same-size: his helmet is one width on every sheet of a fight, his boots stay on the ground,
## the muzzle on the gun, and a dodge's run is not drawn for a man who has stopped.

const GUNS: Array[StringName] = [
	&"",
	&"pistol",
	&"gloria",
	&"machine_pistol",
	&"assault-rifle",
	&"hand_cannon",
	&"plasma_rifle",
	&"gatling",
	&"flamethrower",
	&"rocket_launcher",
	&"electro_baton",
	&"plasma_sword",
	&"katana",
	&"chainsaw",
]
const NEAR: float = 0.041

var _saved: PackedStringArray
var _was: ViewMode


func before_each() -> void:
	_saved = TestStateGuard.launch_args()
	_was = ViewMode._shared
	_flag("on")


func after_each() -> void:
	LaunchArgs.parse(_saved)
	ViewMode._shared = _was


func _flag(arm: String) -> void:
	LaunchArgs.parse(["--n44=on", "--armed-body-n45=on", "--same-size-n45=" + arm])


func _rig(gun: StringName, o: int, mps: float) -> CutRig:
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
	rig.face_to = o * PI * 0.25
	rig.gun_out = gun != &""
	rig.set_meta(RivetFrames.WEAPON, gun)
	rig.t_alive = 1.0
	rig.speed_now = mps * CharacterRigs.PX_PER_M
	rig.vel_in = Vector2.from_angle(rig.face_to) * rig.speed_now
	RivetFrames.step(rig)
	return rig


## His helmet on screen in widths of his bare run's: the card's scale times what the tables say the
## sheet is painted at. A grid without a row is within the tool's own 4 %.
func _helmet(rig: CutRig) -> float:
	var card: Sprite2D = rig.head_card
	var path: String = RivetSameSize.path_of(card)
	var row: RivetSameSize.Sheet = RivetSameSize.sheet(path)
	var painted: float = row.size * row.own_of(card.frame) if row != null else 1.0
	if row == null and RivetWalk.cols_of(path) == 0:
		painted = RivetLevel.size(path, card.frame, RivetHips.size(path, card.frame))
	var s: float = RivetFrames.scale_of(ViewMode.shared().art)
	return card.global_scale.x * painted * RivetWalk.res_of(card) / s


func test_every_weapon_stands_walks_and_runs_at_one_size() -> void:
	for view: String in ["tilt70", "tilt"]:
		ViewMode._shared = ViewMode.of(view)
		for gun: StringName in GUNS:
			for mps: float in [0.0, 1.6, 6.0]:
				for o: int in 8:
					var at: String = "%s %s facing %d at %.1f m/s" % [view, gun, o, mps]
					assert_almost_eq(_helmet(_rig(gun, o, mps)), 1.0, NEAR, at)


func test_a_blow_is_struck_at_that_size() -> void:
	for view: String in ["tilt70", "tilt"]:
		ViewMode._shared = ViewMode.of(view)
		for gun: StringName in [&"", &"electro_baton", &"plasma_sword", &"katana", &"chainsaw"]:
			for o: int in 8:
				var rig: CutRig = _rig(gun, o, 0.0)
				rig.clips.strike(rig, 0.05, 0.1, 0.2, BodyPlan.L)
				rig.clips.strike_t = 0.1
				RivetFrames.step(rig)
				var at: String = "%s %s facing %d" % [view, gun, o]
				assert_almost_eq(_helmet(rig), 1.0, NEAR, at)


func test_off_nothing_is_sized_or_pressed() -> void:
	_flag("off")
	ViewMode._shared = ViewMode.of("tilt")
	var card: Sprite2D = _rig(&"plasma_sword", 0, 0.0).head_card
	assert_almost_eq(RivetFit.of_card(card), RivetFit.of("p55"), 0.0001)
	assert_false(card.has_meta(RivetPress.META))
	assert_eq(RivetPress.moved(card, Vector2(3.0, -90.0)), Vector2(3.0, -90.0))


func test_a_long_legged_stand_is_pressed_under_the_neck_only() -> void:
	ViewMode._shared = ViewMode.of("tilt")
	var card: Sprite2D = _rig(&"pistol", 0, 0.0).head_card
	var k: Vector2 = RivetPress._cell(card)
	assert_lt(k.x, 1.0, "his stand is taller than his walk")
	assert_eq(RivetPress.moved(card, Vector2.ZERO), Vector2.ZERO, "his boots stay")
	var chin: Vector2 = RivetPress.moved(card, Vector2(0.0, k.y))
	var crown: Vector2 = RivetPress.moved(card, Vector2(0.0, k.y - 50.0))
	assert_almost_eq(chin.y - crown.y, 50.0, 0.001, "his helmet keeps its shape")
	assert_almost_eq(chin.y, k.y * k.x, 0.001)


func test_the_muzzle_goes_with_the_pressed_gun() -> void:
	ViewMode._shared = ViewMode.of("tilt")
	var rig: CutRig = _rig(&"pistol", 0, 0.0)
	rig.set_meta(RivetFrames.FIRE, true)
	RivetFrames.step(rig)
	var card: Sprite2D = rig.head_card
	var path: String = RivetSameSize.path_of(card)
	var at: Vector2 = RivetMuzzle.point(path, card.frame) * RivetRes.of(path)
	assert_gt(at.x, 0.0, "a measured muzzle")
	RivetMuzzle.publish(rig)
	var want: Vector2 = RivetPress.moved(card, card.offset + at)
	assert_ne(want, card.offset + at)
	var seen: Vector2 = card.get_global_transform_with_canvas() * want
	assert_almost_eq(HeldMuzzle._canvas_px, seen, Vector2.ONE * 0.01)


func test_the_table_has_a_factor_for_every_standing_cell() -> void:
	ViewMode._shared = ViewMode.of("tilt")
	for gun: StringName in GUNS:
		for o: int in 8:
			var card: Sprite2D = _rig(gun, o, 0.0).head_card
			var row: RivetSameSize.Sheet = RivetSameSize.sheet(RivetSameSize.path_of(card))
			assert_not_null(row, "%s facing %d" % [gun, o])
			assert_eq(row.press.size(), row.neck.size())
			if not row.press.is_empty():
				assert_gt(row.press.size(), card.frame, "%s facing %d" % [gun, o])


func test_the_run_after_a_dodge_ends_when_he_stops() -> void:
	ViewMode._shared = ViewMode.of("tilt70")
	var walk: String = RivetStrips.DIR + "p70/" + RivetWalk.STRIP
	for arm: String in ["on", "off"]:
		_flag(arm)
		var rig: CutRig = _rig(&"", 0, 3.0)
		rig.set_meta(RivetDodge.OUT, [rig.t_alive, 0.1] as Array[float])
		assert_true(RivetWalk.is_run(RivetDodge._stride(rig, walk)), "he drives off: " + arm)
		_tick(rig, 0.5)
		var run: bool = RivetWalk.is_run(RivetDodge._stride(rig, walk))
		assert_eq(run, arm == "off", "he stopped: " + arm)


func test_a_dodge_he_drives_off_from_keeps_its_run() -> void:
	ViewMode._shared = ViewMode.of("tilt70")
	var walk: String = RivetStrips.DIR + "p70/" + RivetWalk.STRIP
	var rig: CutRig = _rig(&"", 0, 0.1)
	@warning_ignore("return_value_discarded")
	RivetSameSize.pace(rig)
	rig.set_meta(RivetDodge.OUT, [rig.t_alive, 0.1] as Array[float])
	for mps: float in [0.4, 0.9, 1.4]:
		_tick(rig, mps)
		for again: int in 2:  # a pose drawn twice in a tick
			assert_true(RivetWalk.is_run(RivetDodge._stride(rig, walk)), "%.1f m/s" % mps)


func _tick(rig: CutRig, mps: float) -> void:
	rig.t_alive += SimClock.TICK_DT
	rig.speed_now = mps * CharacterRigs.PX_PER_M
