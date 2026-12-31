extends GutTest
## n45 roof-driver: at the wheel Rivet sits in his car. His figure is hidden by the seat and stays
## hidden, his second print rests with it, and one Rivet gets out, not two.

const ID: int = 7

var _was: ViewMode


func before_each() -> void:
	_was = ViewMode._shared
	ViewMode._shared = ViewMode.of("tilt70")
	RivetSeen.forced = 1


func after_each() -> void:
	ViewMode._shared = _was
	RivetSeen.forced = -1


func _rivet_rig(host: Node) -> CutRig:
	var rig: CutRig = CutRig.new()
	host.add_child(rig)
	rig.plan = RivetPlan.build()
	for n: StringName in [&"head", &"body"]:
		var node: Node2D = Node2D.new()
		rig.add_child(node)
		rig.set(n, node)
	rig.head_card = Sprite2D.new()
	rig.head_card.centered = false
	rig.head.add_child(rig.head_card)
	RivetFrames.step(rig)
	return rig


func test_the_ghost_view_does_not_show_him_again_at_the_wheel() -> void:
	var layer: CanvasLayer = add_child_autofree(CanvasLayer.new())
	var rigs: CharacterRigs = CharacterRigs.new()
	layer.add_child(rigs)
	var rig: CutRig = _rivet_rig(rigs)
	rigs._by_actor[ID] = rig
	var ghosts: GhostFormView = GhostFormView.new()
	ghosts.set_process(false)
	ghosts.rigs = rigs
	ghosts.pilot = null
	layer.add_child(ghosts)
	var rivet: Fighter = Fighter.new()
	rivet.id = ID
	for seated: bool in [false, true, false]:
		rivet.set_meta(ArenaCarSeat.SEATED, seated)
		ArenaCarSeat.show_rivet(rigs, rivet)
		ghosts._hide_rivet(false, ID)
		assert_eq(rig.visible, not seated, "seated %s" % seated)
	ghosts._hide_rivet(true, ID)
	assert_false(rig.visible, "a ghost's body stands in for him")
	rigs._by_actor.clear()


func test_the_print_rests_while_he_walks_through_the_car_door() -> void:
	var layer: CanvasLayer = add_child_autofree(CanvasLayer.new())
	var seen: RivetSeen = RivetSeen.new()
	seen._layer = layer
	seen.set_process(false)
	layer.add_child(seen)
	var rig: CutRig = _rivet_rig(layer)
	var door: VehicleDoorView = VehicleDoorView.new()
	layer.set_meta(VehicleDoorView.META, door)
	seen.follow(rig)
	assert_true(seen._twins[1].visible, "on foot")
	door._car = VehicleBody.new(1, VehicleProfile.new(), Vector2.ZERO, Vector2.RIGHT)
	seen.follow(rig)
	assert_false(seen._twins[1].visible, "the car covers him")
	door._car = null
	rig.t_alive += RivetSeen.BACK_TICKS * SimClock.TICK_DT
	seen.follow(rig)
	assert_almost_eq(seen._twins[1].self_modulate.a, 1.0, 0.001, "out again")
