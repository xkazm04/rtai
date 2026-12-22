extends GutTest
## n44 seen: Rivet's figure printed once more over whatever covers him.

var _was: ViewMode


func before_each() -> void:
	_was = ViewMode._shared
	ViewMode._shared = ViewMode.of("tilt70")
	RivetSeen.forced = 1
	LaunchArgs.parse(PackedStringArray(["--halves-n43=on"]))


func after_each() -> void:
	ViewMode._shared = _was
	RivetSeen.forced = -1
	CardKeyline.forced = -1
	LaunchArgs.parse()


## A drawn Rivet at octant `o` moving at `speed` px/s, in a claw strike when `strikes`.
func _rig(o: int, speed: float, strikes: bool) -> CutRig:
	var rig: CutRig = add_child_autofree(CutRig.new())
	rig.plan = RivetPlan.build()
	rig.position = Vector2(300.0, 200.0)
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
	if strikes:
		rig.clips.strike(rig, 0.05, 0.1, 0.2, BodyPlan.L)
		rig.clips.strike_t = 0.1
	RivetFrames.step(rig)
	return rig


func _seen() -> RivetSeen:
	var seen: RivetSeen = RivetSeen.new()
	seen._layer = self
	seen.set_process(false)
	add_child_autofree(seen)
	return seen


func _same(twin: Sprite2D, from: Sprite2D, what: String) -> void:
	assert_true(twin.visible, what)
	assert_eq(twin.texture, from.texture, what)
	assert_eq(twin.frame, from.frame, what)
	assert_eq(twin.flip_h, from.flip_h, what)
	assert_true(twin.global_transform.is_equal_approx(from.global_transform), what)


func test_the_print_lies_on_his_card_in_every_facing() -> void:
	var seen: RivetSeen = _seen()
	for o: int in 8:
		var rig: CutRig = _rig(o, 0.0, false)
		seen.follow(rig)
		_same(seen._twins[1], rig.head_card, "octant %d" % o)
		assert_false(seen._twins[0].visible, "no running legs while he stands")
		assert_false(seen._twins[2].visible, "no guard pose")
		assert_eq(seen._twins[1].material, seen.paint)


func test_an_action_on_the_run_prints_both_halves() -> void:
	var seen: RivetSeen = _seen()
	var rig: CutRig = _rig(1, 200.0, true)
	seen.follow(rig)
	_same(seen._twins[1], rig.head_card, "the strike")
	_same(seen._twins[0], rig.head_card.get_node(RivetHalves.LEGS) as Sprite2D, "his legs")
	for i: int in 2:
		assert_true(RivetHalfSheet.on(seen._twins[i]), "the print is cut as he is")


func test_a_faded_or_hidden_rivet_is_not_printed() -> void:
	var seen: RivetSeen = _seen()
	var rig: CutRig = _rig(2, 0.0, false)
	rig.head_card.self_modulate.a = 0.4
	seen.follow(rig)
	assert_almost_eq(seen._twins[1].self_modulate.a, 0.4, 0.001, "it fades with him")
	rig.hide()
	seen.follow(rig)
	assert_false(seen._twins[1].visible, "in a car, in a ghost's body")
	rig.show()
	seen.follow(null)
	assert_false(seen._twins[1].visible)


func test_a_crouch_or_a_vault_moves_the_print_too() -> void:
	var seen: RivetSeen = _seen()
	var rig: CutRig = _rig(0, 0.0, false)
	MotionRigPose.place(rig, Transform2D(0.0, Vector2(1.0, 0.5), 0.0, Vector2(0.0, -20.0)))
	seen.follow(rig)
	var feet: Vector2 = seen._twins[1].global_transform * Vector2.ZERO
	var card: Vector2 = rig.head_card.global_position
	assert_almost_eq(feet.x, card.x, 0.01)
	assert_almost_eq(feet.y, 200.0 + (card.y - 200.0) * 0.5 - 20.0, 0.01)


func test_a_hit_flash_keeps_its_own_material() -> void:
	var seen: RivetSeen = _seen()
	var rig: CutRig = _rig(0, 0.0, false)
	rig.head_card.material = CastFarCard.tint_of(true)
	seen.follow(rig)
	assert_eq(seen._twins[1].material, rig.head_card.material)
	assert_almost_eq(seen._twins[1].self_modulate.a, RivetSeen.FILL, 0.001)


func test_the_man_he_holds_is_not_printed_over() -> void:
	var seen: RivetSeen = _seen()
	var rig: CutRig = _rig(0, 0.0, false)
	var stands: String = str(rig.head_card.get_meta(RivetFrames.ON))
	rig.head_card.set_meta(RivetFrames.ON, "p70/" + RivetClawSheet.GRAB)
	seen.follow(rig)
	assert_false(seen._twins[1].visible, "the print rests through the hold")
	rig.head_card.set_meta(RivetFrames.ON, stands)
	rig.t_alive += 3.0 * SimClock.TICK_DT
	seen.follow(rig)
	assert_between(seen._twins[1].self_modulate.a, 0.2, 0.4, "and comes back softly")
	rig.t_alive += 20.0 * SimClock.TICK_DT
	seen.follow(rig)
	assert_almost_eq(seen._twins[1].self_modulate.a, 1.0, 0.001)


func test_it_is_attached_only_under_the_flag_and_a_tilt() -> void:
	var layer: CanvasLayer = add_child_autofree(CanvasLayer.new())
	RivetSeen.forced = 0
	RivetSeen.attach(layer)
	assert_eq(layer.get_child_count(), 0, "off")
	RivetSeen.forced = 1
	ViewMode._shared = ViewMode.of("top")
	RivetSeen.attach(layer)
	assert_eq(layer.get_child_count(), 0, "straight down nobody stands behind anybody")
	ViewMode._shared = ViewMode.of("combo")
	RivetSeen.attach(layer)
	assert_eq(layer.get_child_count(), 1)
	assert_eq((layer.get_child(0) as RivetSeen).z_index, RenderLayers.z(RivetSeen.BAND))


func test_only_a_drawn_rivet_prints_through() -> void:
	var rig: CutRig = _rig(0, 0.0, false)
	assert_true(RivetSeen.shows_through(rig))
	assert_false(RivetSeen.shows_through(null))
	RivetSeen.forced = 0
	assert_false(RivetSeen.shows_through(rig))
