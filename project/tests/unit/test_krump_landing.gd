extends GutTest
## Where the general lands when he ejects (KrumpLanding, n37): behind the suit on open floor,
## round the suit when a wall, a crate or the floor's edge is behind it.

var _moves: KrumpMoves
var _body: Fighter
var _walls: ArenaWalls
var _floor: Rect2 = Rect2(-20, -20, 40, 40)
var _table: KrumpTable = KrumpTable.shipped()
var _rivet: Vector2 = Vector2(0, -8)


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"krump")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), Vector2.ZERO)
	f.body.facing = Vector2.UP
	f.start(spec.phases.size() - 1)  # he ejects: 3.4 m behind the suit, at (0, 3.4)
	_moves = f.moves as KrumpMoves
	_body = f.body
	_walls = ArenaWalls.new()
	_walls.boxes.append_array(_moves.solids())


func _pick() -> Vector2:
	return KrumpLanding.pick(_moves, _body, _walls, _floor, _rivet)


func test_open_floor_behind_the_suit_is_kept_unless_the_suits_picture_hides_it() -> void:
	assert_almost_eq(_body.pos, Vector2(0, _table.eject_m), Vector2(0.001, 0.001))
	assert_eq(_pick(), _body.pos, "the wreck's own box does not count")
	var up: Vector2 = _moves.wreck_at + Vector2(0, -_table.eject_m)  # a suit facing the camera
	assert_true(
		KrumpLanding.hidden(up, _moves.wreck_at), "up the screen, inside the suit's picture"
	)
	_body.pos = up
	var at: Vector2 = _pick()
	assert_false(KrumpLanding.hidden(at, _moves.wreck_at))
	assert_almost_eq(at.distance_to(_moves.wreck_at), _table.eject_m, 0.001, "beside it instead")


func test_a_wall_between_him_and_the_suit_sends_him_round() -> void:
	_walls.boxes.append(Rect2(-6, 2.0, 12, 0.6))  # the parade wall, just behind the suit
	var at: Vector2 = _pick()
	assert_lt(at.y, 2.0, "on the suit's side of the wall")
	assert_almost_eq(at.distance_to(_moves.wreck_at), _table.eject_m, 0.001)
	assert_false(_walls.blocks(at, at.move_toward(_moves.wreck_at, 1.5)))


func test_a_crate_on_the_spot_sends_him_to_the_next_one() -> void:
	_walls.boxes.append(Rect2(-0.5, 2.9, 1.0, 1.0))
	var at: Vector2 = _pick()
	assert_ne(at, _body.pos)
	assert_almost_eq(
		at, _moves.wreck_at + Vector2(0, 3.4).rotated(TAU * 0.125), Vector2(0.01, 0.01)
	)


func test_the_floors_edge_is_not_a_landing_spot() -> void:
	_floor = Rect2(-20, -25.5, 40, 30)  # the edge 1.1 m behind him
	assert_lt(_pick().y, 4.5 - KrumpLanding.EDGE_M + 0.001)
	assert_eq(KrumpLanding.EDGE_M, 1.2)


func test_a_pocket_behind_the_wall_is_not_a_landing_spot_even_for_a_suit_in_the_wall() -> void:
	# the parade wall runs through the suit itself: behind it is open floor nobody can reach
	_walls.boxes.append(Rect2(-12, -0.2, 24, 1.2))
	var at: Vector2 = _pick()
	assert_lt(at.y, -0.2, "Rivet's side of the wall")
	assert_false(_walls.blocks(at, _rivet) and _walls.blocks(at, _floor.get_center()))


func test_with_no_open_spot_he_lands_past_rivet() -> void:
	_floor = Rect2(-20, -36.0, 40, 30)  # the suit stands off the floor: nothing round it is on it
	var at: Vector2 = _pick()
	assert_almost_eq(at, Vector2(0, -8.0 - KrumpLanding.PAST_RIVET_M), Vector2(0.01, 0.01))
	assert_eq(_walls.push_out(at, _body.radius_m), at, "in no box, the wreck's included")


func test_a_fast_step_does_not_cross_a_wall_and_a_walk_is_left_alone() -> void:
	_walls.boxes.append(Rect2(-12, 4.0, 24, 1.2))
	var from: Vector2 = Vector2(0, 3.5)
	assert_eq(KrumpLanding.stopped(_walls, from, Vector2(0, 4.0)), from, "a lunge's 0.5 m step")
	assert_eq(KrumpLanding.stopped(_walls, from, Vector2(0, 3.62)), Vector2(0, 3.62), "a walk")
	assert_eq(
		KrumpLanding.stopped(_walls, from, Vector2(0.5, 3.5)), Vector2(0.5, 3.5), "open floor"
	)
	assert_eq(
		KrumpLanding.stopped(_walls, Vector2.INF, Vector2(0, 9)), Vector2(0, 9), "the first tick"
	)
