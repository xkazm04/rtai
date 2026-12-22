extends GutTest
## n43 street: a startled walker on a whole-figure card keeps his size and stands on his own
## shadow; with the flag off, and in every other reaction, HumanReact draws what it drew.

const AT: Vector2 = Vector2(97.0, 51.0)
const SIZE: float = 0.4


func after_each() -> void:
	LaunchArgs.parse()


## The card's transform after one post() at the bottom of the crouch.
func _posted(kind: StringName, flag: String) -> Transform2D:
	LaunchArgs.parse(["--street-n43=" + flag])
	var rig: CutRig = autofree(CutRig.new())
	rig.body = Node2D.new()
	rig.add_child(rig.body)
	rig.head = Node2D.new()
	rig.body.add_child(rig.head)
	rig.head_card = Sprite2D.new()
	rig.head.add_child(rig.head_card)
	rig.head_card.set_meta(StreetWalkerCards.ON, "a strip")
	rig.position = AT
	rig.head_card.global_transform = Transform2D(0.0, Vector2.ONE * SIZE, 0.0, AT + Vector2(9, 0))
	rig.react = HumanReact.new()
	rig.react.kind = kind
	rig.react.off = Vector2(40.0, 0.0)
	rig.react.scl = Vector2.ONE * 0.72
	rig.react.head_s = 0.86
	rig.react.head_off = Vector2(30.0, 0.0)
	rig.react.post(rig)
	return rig.head_card.global_transform


func test_a_startled_walker_keeps_his_size_on_his_own_spot() -> void:
	for kind: StringName in StreetCower.KINDS:
		var card: Transform2D = _posted(kind, "on")
		assert_almost_eq(card.origin, AT, Vector2.ONE * 0.01, "%s: on his shadow" % kind)
		assert_almost_eq(card.get_scale().x, SIZE, 0.001, "%s: no smaller" % kind)
		var low: float = SIZE * (1.0 - StreetCower.DUCK)
		assert_almost_eq(card.get_scale().y, low, 0.001, "%s: a duck" % kind)


func test_flag_off_and_other_reactions_are_as_before() -> void:
	var off: Transform2D = _posted(&"cower", "off")
	assert_almost_eq(off.get_scale().x, SIZE * 0.72 * 0.86, 0.001, "main: shrunk twice")
	assert_eq(_posted(&"stumble", "on"), _posted(&"stumble", "off"))
