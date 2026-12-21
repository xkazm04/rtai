extends GutTest
## n43 halves: an action cell keeps its upper body and the stride he is in draws the legs.

const P70: String = "res://features/characters/art/view/p70/"
const STRIKE: String = P70 + "rivet_strike.png"

var _was: ViewMode


func before_each() -> void:
	_was = ViewMode._shared
	ViewMode._shared = ViewMode.of("tilt70")
	LaunchArgs.parse(PackedStringArray(["--halves-n43=on"]))


func after_each() -> void:
	ViewMode._shared = _was
	LaunchArgs.parse()


## A drawn Rivet at octant `o` striking `t` seconds into a claw hit, moving at `speed` px/s.
func _rig(o: int, speed: float, t: float = 0.1) -> CutRig:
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
	rig.vel_in = Vector2.from_angle(rig.face_to) * speed
	rig.speed_now = speed
	rig.clips.strike(rig, 0.05, 0.1, 0.2, BodyPlan.L)
	rig.clips.strike_t = t
	RivetFrames.step(rig)
	return rig


func test_every_cut_cell_draws() -> void:
	for half: String in [RivetHips.LEGS, RivetHips.UPPER]:
		var seen: int = 0
		for frame: int in 64:
			var sheet: String = (
				P70 + ("rivet_run8.png" if half == RivetHips.LEGS else "rivet_strike.png")
			)
			var cut: RivetHips.Cut = RivetHips.cut(half, sheet, frame)
			if cut == null:
				continue
			seen += 1
			assert_gt(cut.triangles.size(), 20, "%s %d" % [half, frame])
			assert_eq(cut.triangles.size() % 3, 0)
		assert_eq(seen, 64 if half == RivetHips.LEGS else 24, half)


func test_a_running_claw_keeps_his_legs() -> void:
	for o: int in 8:
		var rig: CutRig = _rig(o, 200.0)
		assert_eq(str(rig.head_card.get_meta(RivetFrames.ON)), STRIKE)
		assert_true(RivetHalves.split(rig), "octant %d" % o)
		var legs: Sprite2D = rig.head_card.get_node(RivetHalves.LEGS)
		assert_true(legs.visible)
		assert_eq(legs.texture.resource_path, P70 + "rivet_run8.png")
