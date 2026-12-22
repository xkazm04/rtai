extends GutTest
## n43 halves: an action is drawn at the size of the strip he started it from (RivetSize).

const STAND: float = 0.0
const RUN: float = 200.0

var _was: ViewMode


func before_each() -> void:
	_was = ViewMode._shared
	LaunchArgs.parse(PackedStringArray(["--rivet-feel=on", "--halves-n43=on"]))


func after_each() -> void:
	LaunchArgs.parse()
	ViewMode._shared = _was


func _rig(o: int, speed: float) -> CutRig:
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
	_go(rig, speed)
	RivetFrames.step(rig)
	return rig


func _go(rig: CutRig, speed: float) -> void:
	rig.vel_in = Vector2.from_angle(rig.face_to) * speed
	rig.speed_now = speed
	rig.t_alive += 1.0  # past the ticks a stop still counts as a walk (RivetWalk.moving)


func _strike(rig: CutRig) -> void:
	rig.clips.strike(rig, 0.05, 0.1, 0.2, BodyPlan.L)
	rig.clips.strike_t = 0.1
	RivetFrames.step(rig)


## The helmet's width on screen, in widths of the run's own at figure scale 1: the scale the card is
## drawn at times how much larger than the run its sheet is painted.
func _helmet(rig: CutRig, o: int) -> float:
	var card: Sprite2D = rig.head_card
	var path: String = str(card.get_meta(RivetFrames.ON))
	var painted: float = RivetHips.starts(path, o)
	if painted <= 0.0:
		painted = RivetHips.size(path, card.frame)
	return card.global_scale.x * painted * RivetWalk.res_of(card)


func _each(check: Callable) -> void:
	for view: String in ["tilt70", "tilt"]:
		ViewMode._shared = ViewMode.of(view)
		for o: int in 8:
			check.call(o, "%s facing %d" % [view, o])


func test_a_strike_keeps_the_size_he_stood_or_ran_at() -> void:
	_each(
		func(o: int, at: String) -> void:
			for speed: float in [STAND, RUN]:
				var rig: CutRig = _rig(o, speed)
				var was: float = _helmet(rig, o)
				_strike(rig)
				assert_string_contains(str(rig.head_card.get_meta(RivetFrames.ON)), "strike")
				assert_almost_eq(_helmet(rig, o) / was, 1.0, 0.002, "%s at %d" % [at, speed])
				RivetFrames.step(rig)
				assert_almost_eq(_helmet(rig, o) / was, 1.0, 0.002, "and does not creep")
	)


## Starting or stopping to walk in the middle of a blow changes his legs, not his size.
func test_his_size_holds_when_he_starts_or_stops_mid_strike() -> void:
	_each(
		func(o: int, at: String) -> void:
			for speeds: Vector2 in [Vector2(STAND, RUN), Vector2(RUN, STAND)]:
				var rig: CutRig = _rig(o, speeds.x)
				_strike(rig)
				var was: float = rig.head_card.global_scale.x
				_go(rig, speeds.y)
				RivetFrames.step(rig)
				assert_almost_eq(rig.head_card.global_scale.x, was, 0.0001, at)
				assert_eq(RivetHalves.split(rig), speeds.y > 0.0, at)
				rig.clips.strike_t = -1.0
				RivetFrames.step(rig)
				_strike(rig)
				var next: CutRig = _rig(o, speeds.y)
				_strike(next)
				var now: float = next.head_card.global_scale.x
				assert_almost_eq(rig.head_card.global_scale.x, now, 0.0001, "the next blow: " + at)
	)


## His own stand and run are drawn as on main; without the flag so is the strike.
func test_only_an_action_is_sized() -> void:
	for view: String in ["tilt70", "tilt"]:
		ViewMode._shared = ViewMode.of(view)
		for speed: float in [STAND, RUN]:
			var sizes: PackedFloat32Array = []
			for on: String in ["on", "off"]:
				LaunchArgs.parse(PackedStringArray(["--rivet-feel=on", "--halves-n43=" + on]))
				@warning_ignore("return_value_discarded")
				sizes.append(_rig(4, speed).head_card.global_scale.x)
			assert_eq(sizes[0], sizes[1], view)
