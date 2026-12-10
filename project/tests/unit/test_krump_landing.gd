extends GutTest
## Where the general lands when he ejects (KrumpLanding, n37): behind the suit on open floor,
## round the suit when a wall, a crate or the floor's edge is behind it.

var _moves: KrumpMoves
var _body: Fighter
var _walls: ArenaWalls
var _floor: Rect2 = Rect2(-20, -20, 40, 40)
var _table: KrumpTable = KrumpTable.shipped()


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"krump")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), Vector2.ZERO)
	f.body.facing = Vector2.DOWN
	f.start(spec.phases.size() - 1)  # he ejects: 3.4 m behind the suit, at (0, -3.4)
	_moves = f.moves as KrumpMoves
	_body = f.body
	_walls = ArenaWalls.new()
	_walls.boxes.append_array(_moves.solids())


func _pick() -> Vector2:
	return KrumpLanding.pick(_moves, _body, _walls, _floor)


func test_open_floor_behind_the_suit_is_kept() -> void:
	assert_almost_eq(_body.pos, Vector2(0, -_table.eject_m), Vector2(0.001, 0.001))
	assert_eq(_pick(), _body.pos, "the wreck's own box does not count")


func test_a_wall_between_him_and_the_suit_sends_him_round() -> void:
	_walls.boxes.append(Rect2(-6, -2.6, 12, 0.6))  # the parade wall, just behind the suit
	var at: Vector2 = _pick()
	assert_gt(at.y, -2.0, "on the suit's side of the wall")
	assert_almost_eq(at.distance_to(_moves.wreck_at), _table.eject_m, 0.001)
	assert_false(_walls.blocks(at, at.move_toward(_moves.wreck_at, 1.5)))


func test_a_crate_on_the_spot_sends_him_to_the_next_one() -> void:
	_walls.boxes.append(Rect2(-0.5, -3.9, 1.0, 1.0))
	var at: Vector2 = _pick()
	assert_ne(at, _body.pos)
	assert_almost_eq(
		at, _moves.wreck_at + Vector2(0, -3.4).rotated(TAU * 0.125), Vector2(0.01, 0.01)
	)


func test_the_floors_edge_is_not_a_landing_spot() -> void:
	_floor = Rect2(-20, -4.5, 40, 30)  # the edge 1.1 m behind him
	assert_gt(_pick().y, -4.5 + KrumpLanding.EDGE_M - 0.001)
