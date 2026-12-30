extends GutTest
## --stumble-n45: the boot that carries a shoved man stays on its spot, and the drawing ends by
## itself.

const SIZE: Vector2 = Vector2(0.23, 0.24)
const PPM: float = SimConst.PX_PER_M


## Where the drawn boot is on the ground: the shoe the transform is built on.
func _sole(s: StreetStumble, xf: Transform2D) -> Vector2:
	return xf * s._mark


func test_a_boot_on_the_ground_does_not_move() -> void:
	var s: StreetStumble = StreetStumble.start(Vector2.RIGHT, Vector2.LEFT, 0)
	var at: Vector2 = Vector2(100.0, 50.0)
	var beat: int = -1
	var boot: Vector2 = Vector2.INF
	var seen: Array[int] = []
	for tick: int in 60:
		if tick < 6:
			at.x += 0.1 * PPM
			s.push(tick)
		var xf: Transform2D = s.place(at, SIZE, tick)
		if s.over:
			break
		if s.beat == beat and s._since != tick:
			assert_almost_eq(_sole(s, xf).distance_to(boot), 0.0, 0.01, "tick %d" % tick)
		if s.beat not in seen:
			seen.append(s.beat)
		beat = s.beat
		boot = _sole(s, xf)
	assert_true(s.over, "he is on his feet again within a second")
	assert_eq(seen.size(), 4, "all four drawings were shown")


func test_the_body_stays_near_the_man() -> void:
	var s: StreetStumble = StreetStumble.start(Vector2.DOWN, Vector2.UP, 0)
	var at: Vector2 = Vector2.ZERO
	for tick: int in 40:
		at.y += 0.12 * PPM if tick < 7 else 0.0
		@warning_ignore("return_value_discarded")
		s.place(at, SIZE, tick)
		if s.over:
			break
		var root: Vector2 = s.shoe - s._mark * SIZE
		var most: float = StreetStumble.REACH_M + StreetStumble.KEEP_M
		assert_lt(root.distance_to(at) / PPM, most, "tick %d" % tick)


func test_the_catch_sinks_and_sways_over_a_still_boot() -> void:
	var s: StreetStumble = StreetStumble.start(Vector2.RIGHT, Vector2.LEFT, 0)
	var heads: Array[Vector2] = []
	var boots: Array[Vector2] = []
	for tick: int in 40:
		var xf: Transform2D = s.place(Vector2.ZERO, SIZE, tick)
		if s.beat == StreetStumble.Beat.CATCH and not s.over:
			heads.append(xf * StreetStumbleMarks.CROWN[s.index()])
			boots.append(_sole(s, xf))
	assert_eq(heads.size(), StreetStumble.HOLD[StreetStumble.Beat.CATCH])
	var middle: Vector2 = heads[heads.size() >> 1]
	assert_gt(middle.y - heads[0].y, 1.0, "his cap sinks as the knees give")
	assert_lt(middle.x, heads[0].x, "his shoulders swing back from the way he was shoved")
	for boot: Vector2 in boots:
		assert_almost_eq(boot.distance_to(boots[0]), 0.0, 0.01)


func test_he_faces_the_shove_but_turns_no_further_than_a_quarter() -> void:
	var front: Vector2 = StreetStumble.turned(Vector2.RIGHT, Vector2.LEFT)
	assert_almost_eq(front.angle_to(Vector2.LEFT), 0.0, 0.001, "shoved from the front: no turn")
	var behind: Vector2 = StreetStumble.turned(Vector2.RIGHT, Vector2.RIGHT)
	assert_almost_eq(absf(behind.angle_to(Vector2.RIGHT)), StreetStumble.TURN, 0.001)


func test_every_drawing_is_registered() -> void:
	var cells: int = StreetStumble.HOLD.size() * RigHeadCard.FRAMES
	assert_eq(StreetStumbleMarks.BOOTS.size(), cells)
	assert_eq(StreetStumbleMarks.CROWN.size(), cells)
	for crown: Vector2 in StreetStumbleMarks.CROWN:
		assert_lt(crown.y, -80.0, "the cap is above the boots")
	assert_true(ResourceLoader.exists(StreetWalkerCards.DIR + StumbleView.SHEET))


func test_the_flag_is_off_by_default() -> void:
	assert_false(LaunchArgs.on(StumbleView.FLAG))


func test_the_note_of_a_shove_is_not_in_the_state() -> void:
	var a: SolidBodies = SolidBodies.new()
	var b: SolidBodies = SolidBodies.new()
	b.note(Fighter.make(Fighter.Kind.GUARD, 7, Vector2.RIGHT, 1.0), Vector2.ZERO)
	assert_eq(b.shoved[7], Vector2.RIGHT)
	var out_a: StreamPeerBuffer = StreamPeerBuffer.new()
	var out_b: StreamPeerBuffer = StreamPeerBuffer.new()
	a.write_state(out_a)
	b.write_state(out_b)
	assert_eq(out_a.data_array, out_b.data_array)
