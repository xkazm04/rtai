extends GutTest
## The scene doctor's torn rule: Rivet's two drawn halves, read as they are drawn. Together they
## are one man; with air between them for more than a moment he is torn.

var _was: ViewMode


func before_each() -> void:
	_was = ViewMode._shared
	ViewMode._shared = ViewMode.of("tilt70")
	LaunchArgs.parse(PackedStringArray(["--halves-n43=on"]))


func after_each() -> void:
	ViewMode._shared = _was
	LaunchArgs.parse()


## A drawn Rivet in a claw hit on the run.
func _running_claw() -> CutRig:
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
	rig.face_to = 0.0
	rig.vel_in = Vector2(200.0, 0.0)
	rig.speed_now = 200.0
	rig.clips.strike(rig, 0.05, 0.1, 0.2, BodyPlan.L)
	rig.clips.strike_t = 0.1
	RivetFrames.step(rig)
	return rig


func _read(rig: CutRig) -> DoctorThing:
	var t: DoctorThing = DoctorThing.person("rivet", "rivet", Vector2.ZERO)
	DoctorTorn.read(t, rig)
	return t


func test_halves_that_are_joined_are_one_man_and_halves_pulled_apart_are_not() -> void:
	var rig: CutRig = _running_claw()
	var whole: DoctorThing = _read(rig)
	assert_eq(whole.parts, 2, "the claw on the run is drawn in two halves")
	assert_lte(whole.gap_px, DoctorTorn.TORN_PX)
	var legs: Sprite2D = rig.head_card.get_node(RivetHalves.LEGS)
	legs.global_position.y += 120.0
	assert_gt(_read(rig).gap_px, 40.0)


func test_a_tear_is_one_finding_once_it_lasts() -> void:
	var findings: DoctorFindings = DoctorFindings.new()
	var torn: DoctorTorn = DoctorTorn.new(findings)
	var rig: DoctorThing = DoctorThing.person("rivet", "rivet", Vector2.ZERO)
	rig.parts = 2
	var s: DoctorSample = DoctorSample.new()
	s.seen = Rect2(-20.0, -11.0, 40.0, 22.0)
	s.people = [rig]
	for tick: int in range(0, 60, 2):
		s.tick = tick
		rig.gap_px = 30.0 if tick == 10 or tick >= 30 else 0.0  # one sample, then a tear
		torn.check(s)
	assert_eq(findings.all.size(), 1)
	assert_eq(findings.all[0].tick, 30 + DoctorTorn.HOLD_TICKS)
	assert_string_contains(findings.all[0].what, "30 px of air")
	assert_eq(findings.looks[&"torn"], 30)


func test_shapes_that_cross_without_a_corner_inside_are_together() -> void:
	var flat: PackedVector2Array = [Vector2(-10, -1), Vector2(10, -1), Vector2(0, 1)]
	var tall: PackedVector2Array = [Vector2(-1, -10), Vector2(1, -10), Vector2(0, 10)]
	assert_eq(DoctorTorn.apart(flat, tall, 0.1), 0.0)
	var far: PackedVector2Array = [Vector2(-1, 11), Vector2(1, 11), Vector2(0, 20)]
	assert_almost_eq(DoctorTorn.apart(flat, far, 0.1), 10.0, 0.6)
