extends GutTest
## n43 weight: limbs travel from one drawing to the next. The strike's drawing is up on the
## strike's own tick with next to nothing left to travel, a wind-up is home before it can be
## misread, a held frame adds nothing, and with the flag off the bodies are not touched.

const BLOWS: String = "res://features/bosses/king/art/p55/king_bust_blows.png"
const SUIT: String = "res://features/bosses/krump/art/krump_suit_acts.png"


func after_each() -> void:
	WeightFlag.forced = -1


func _at(path: String, cell: Vector2i, mirrored: bool = false) -> PoseDrawing:
	var wide: float = PoseMarks.of(path).cell.x
	var k: float = -0.4 if mirrored else 0.4
	var place: Transform2D = Transform2D(0.0, Vector2(k, 0.4), 0.0, Vector2(-0.5 * k * wide, 0.0))
	return PoseDrawing.make(load(path) as Texture2D, cell, place)


func _left(c: PoseCarry) -> float:
	var worst: float = 0.0
	for v: Vector2 in c.offsets():
		worst = maxf(worst, v.length())
	return worst


func _gap(a: PoseDrawing, b: PoseDrawing) -> float:
	var worst: float = 0.0
	var from: PackedVector2Array = a.rest()
	var to: PackedVector2Array = b.rest()
	for i: int in from.size():
		worst = maxf(worst, from[i].distance_to(to[i]))
	return worst


func test_every_marked_sheet_exists_and_every_cell_has_its_marks() -> void:
	var paths: PackedStringArray = PoseMarks.paths()
	assert_gt(paths.size(), 20, "the bosses' and the machines' sheets are marked")
	for path: String in paths:
		var m: PoseMarks = PoseMarks.of(path)
		var tex: Texture2D = load(path) as Texture2D
		assert_eq(tex.get_size(), m.cell * Vector2(m.cols, m.lines), path)
		for y: int in m.lines:
			for x: int in m.cols:
				var at: Vector2i = Vector2i(x, y)
				assert_true(m.has(at), "%s has cell %s" % [path, at])
				assert_eq(m.points(at).size(), m.pace.size(), "%s %s" % [path, at])
		for i: int in m.pairs:
			assert_lt(i, m.pace.size(), path)


func test_a_mesh_at_rest_is_the_drawing_itself() -> void:
	var m: PoseMarks = PoseMarks.of(BLOWS)
	var cell: Vector2i = Vector2i(2, 0)
	assert_false(m.mesh(cell).bend(m.points(cell)), "nothing folds")
	var corners: PackedVector2Array = m.mesh(cell).corners()
	var box: Rect2 = m.box(cell)
	var worst: float = 0.0
	for j: int in PoseMesh.NY + 1:
		for i: int in PoseMesh.NX + 1:
			var at: Vector2 = Vector2(float(i) / PoseMesh.NX, float(j) / PoseMesh.NY)
			var home: Vector2 = box.position + box.size * at
			worst = maxf(worst, corners[j * (PoseMesh.NX + 1) + i].distance_to(home))
	assert_lt(worst, 0.05, "marks at home leave every corner at home")


func test_the_new_drawing_starts_where_the_limbs_were() -> void:
	var c: PoseCarry = PoseCarry.new(&"suit")
	var a: PoseDrawing = _at(SUIT, Vector2i(0, 0))
	var b: PoseDrawing = _at(SUIT, Vector2i(0, 1))
	c.follow(a, PoseBeat.Kind.REST, 0)
	assert_false(c.live(), "nothing to carry on the first drawing")
	c.follow(b, PoseBeat.Kind.TELL, 0)
	assert_true(c.live())
	assert_almost_eq(_left(c), _gap(a, b), 0.01, "every limb is still where it was")
	c.follow(b, PoseBeat.Kind.TELL, 1)
	assert_lt(_left(c), _gap(a, b), "and sets off")


func test_a_blow_lands_on_its_own_tick() -> void:
	var c: PoseCarry = PoseCarry.new(&"suit")
	var a: PoseDrawing = _at(SUIT, Vector2i(0, 0))
	var b: PoseDrawing = _at(SUIT, Vector2i(0, 1))
	c.follow(a, PoseBeat.Kind.REST, 0)
	for i: int in PoseBeat.SET_OUT:
		c.follow(a, PoseBeat.Kind.TELL, 1, b)
	assert_true(c.shows(a), "the strike's drawing waits for the strike")
	assert_gt(_left(c), 0.2 * _gap(a, b), "the limbs have set out")
	c.follow(b, PoseBeat.Kind.STRIKE, 1)
	assert_true(c.shows(b), "his strike is drawn on the tick it lands")
	assert_lt(_left(c), PoseBeat.LAND_K * _gap(a, b) * 1.6 + 6.0, "and is all but there")


func test_a_tell_is_read_within_its_first_ticks() -> void:
	for body: StringName in PoseBeat.MASS:
		var c: PoseCarry = PoseCarry.new(body)
		var a: PoseDrawing = _at(SUIT, Vector2i(0, 1))
		var b: PoseDrawing = _at(SUIT, Vector2i(0, 0))
		c.follow(a, PoseBeat.Kind.REST, 0)
		c.follow(b, PoseBeat.Kind.TELL, 0)
		for i: int in PoseBeat.LINGER[PoseBeat.Kind.TELL] + 1:
			c.follow(b, PoseBeat.Kind.TELL, 1)
		assert_true(c.shows(b), "%s: the wind-up's own drawing is up" % body)
		for i: int in 8:
			c.follow(b, PoseBeat.Kind.TELL, 1)
		assert_lt(_left(c), 0.1 * _gap(a, b), "%s: and home in twelve ticks" % body)


func test_the_springs_settle_and_let_the_sprite_be() -> void:
	for kind: PoseBeat.Kind in PoseBeat.PULL:
		var c: PoseCarry = PoseCarry.new(&"suit")
		c.follow(_at(SUIT, Vector2i(1, 0)), PoseBeat.Kind.REST, 0)
		var b: PoseDrawing = _at(SUIT, Vector2i(1, 2))
		c.follow(b, kind, 0)
		for i: int in 90:
			c.follow(b, kind, 1)
		assert_false(c.live(), "beat %d comes to rest" % kind)


func test_a_held_frame_adds_nothing() -> void:
	var c: PoseCarry = PoseCarry.new(&"king")
	c.follow(_at(BLOWS, Vector2i(2, 0)), PoseBeat.Kind.REST, 0)
	var b: PoseDrawing = _at(BLOWS, Vector2i(2, 3))
	c.follow(b, PoseBeat.Kind.TELL, 1)
	var was: PackedVector2Array = c.offsets()
	for i: int in 5:
		c.follow(b, PoseBeat.Kind.TELL, 0)
	assert_eq(c.offsets(), was, "a hit-stop holds the limbs too")


func test_a_parry_goes_past_and_comes_back() -> void:
	var c: PoseCarry = PoseCarry.new(&"king")
	var a: PoseDrawing = _at(BLOWS, Vector2i(2, 1))
	var b: PoseDrawing = _at(BLOWS, Vector2i(2, 4))
	c.follow(a, PoseBeat.Kind.REST, 0)
	c.follow(b, PoseBeat.Kind.HURT, 0)
	var from: PackedVector2Array = c.offsets()
	var past: bool = false
	for i: int in 24:
		c.follow(b, PoseBeat.Kind.HURT, 1)
		var now: PackedVector2Array = c.offsets()
		for k: int in now.size():
			past = past or (from[k].length() > 20.0 and now[k].dot(from[k]) < -20.0)
	assert_true(past, "his weight carries him through the pose")


func test_a_mirrored_turn_does_not_cross_his_arms() -> void:
	var c: PoseCarry = PoseCarry.new(&"suit")
	var a: PoseDrawing = _at(SUIT, Vector2i(0, 1))
	var b: PoseDrawing = _at(SUIT, Vector2i(0, 1), true)
	c.follow(a, PoseBeat.Kind.REST, 0)
	c.follow(b, PoseBeat.Kind.REST, 0)
	assert_lt(_left(c), 0.7 * _gap(a, b), "the hand on that side is carried, not swapped across")


func test_the_flag_off_leaves_the_bodies_alone() -> void:
	WeightFlag.forced = 0
	assert_null(KrumpWeight.make(&"suit", null, ""), "Krump draws himself")
	var spec: BossSpec = BossSpec.shipped(&"torque")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2.ZERO)
	var card: TorqueCard = TorqueCard.new()
	autofree(card)
	card.weight.follow(card, f)
	assert_eq(card.draw.get_connections().size(), 0, "nothing listens to Torque's card")


func test_no_change_of_drawing_ever_folds_the_paper() -> void:
	for path: String in [BLOWS, SUIT]:
		var m: PoseMarks = PoseMarks.of(path)
		for x: int in m.cols:
			for y: int in m.lines * m.lines:
				var from: Vector2i = Vector2i(x, y % m.lines)
				var rest: PackedVector2Array = m.points(from)
				var to: PackedVector2Array = m.points(Vector2i(x, y / m.lines))
				var mesh: PoseMesh = m.mesh(from)
				PoseSettle.bend(mesh, rest, to, PoseSettle.Leash.new(m, from))
				assert_false(mesh.folded(), "%s %s towards row %d" % [path, from, y / m.lines])


func test_a_turned_body_is_turned_not_squeezed() -> void:
	var from: PackedVector2Array = PoseMarks.of(SUIT).points(Vector2i(0, 0))
	var turn: Transform2D = Transform2D(0.9, Vector2(40.0, -20.0))
	var fit: Transform2D = PoseSettle.fit(from, turn * from)
	assert_almost_eq(fit.get_rotation(), 0.9, 0.01)
	assert_almost_eq((fit * from[0]).distance_to(turn * from[0]), 0.0, 1.0)


func test_a_steel_door_hardly_bends() -> void:
	var door: PoseMarks = PoseMarks.of(
		"res://features/characters/art/view/p70/shield_robot_attack.png"
	)
	var thug: PoseMarks = PoseMarks.of(
		"res://features/characters/art/view/p70/robot_thug_attack.png"
	)
	var at: Vector2i = Vector2i(1, 0)
	assert_lt(PoseSettle.Leash.new(door, at).of(2), 3.0, "px of the door's cell")
	assert_gt(PoseSettle.Leash.new(thug, at).of(2), 20.0, "an arm is free")
