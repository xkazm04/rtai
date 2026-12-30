extends GutTest
## --body-jumps-n45 (BodyPath, FallMiddles): a falling body is carried from one drawing to the next,
## lands where the last one lays it, and stays put when its sprites change hands.

const SHEET: String = "res://features/characters/art/view/p70/cop_riot_between_fall.png"
const ACTOR: int = 7
const KNEES: int = 12
const CHEST_DOWN: int = 17
const JUMP_PX: float = 0.4 * SimConst.PX_PER_M

var _rigs: CharacterRigs
var _path: BodyPath
var _rig: CutRig


func before_each() -> void:
	_rigs = CharacterRigs.new()
	add_child_autofree(_rigs)
	_path = BodyPath.new()
	_path._rigs = _rigs
	autofree(_path)
	_rig = CutRig.new()
	_rigs.add_child(_rig)
	_rig.actor_id = ACTOR
	_rig.dead = true
	var card: Sprite2D = Sprite2D.new()
	card.texture = load(SHEET)
	card.centered = false
	card.hframes = RigHeadCard.FRAMES
	card.vframes = StreetFallBetween.FRAMES
	card.offset = -card.texture.get_size() / Vector2(card.hframes, card.vframes) * 0.5
	card.scale = Vector2(0.27, 0.27)
	card.frame = KNEES
	_rig.add_child(card)
	_rig.head_card = card
	_rigs._by_actor[ACTOR] = _rig
	_put(Vector2(100.0, 100.0))


func _put(at: Vector2) -> void:
	_rigs.feed.count = 0
	@warning_ignore("return_value_discarded")
	_rigs.feed.put(0, ACTOR, BodyPlan.Kind.COP, at, Vector2.ZERO)
	_rigs.feed.flags[0] = RigFeed.Flag.DEAD
	_rig.position = at


## One frame of the game: the shift off, the rig's new drawing, the shift on. Where he is seen.
func _frame(cell: int) -> Vector2:
	_path.lift()
	_rig.head_card.frame = cell
	_path.follow(1)
	return FallMiddles.shipped().of(_rig.head_card)


func test_the_drawings_do_jump_and_he_does_not() -> void:
	var card: Sprite2D = _rig.head_card
	var knees: Vector2 = FallMiddles.shipped().of(card)
	card.frame = CHEST_DOWN
	var home: Vector2 = FallMiddles.shipped().of(card)
	assert_gt(knees.distance_to(home), 1.2 * SimConst.PX_PER_M, "the fault, in the art")
	var seen: Vector2 = _frame(KNEES)
	assert_eq(seen, knees, "nothing is shifted before a jump")
	for i: int in 40:
		var next: Vector2 = _frame(CHEST_DOWN)
		assert_lt(next.distance_to(seen), JUMP_PX)
		seen = next
	assert_almost_eq(seen, home, Vector2(0.01, 0.01), "and he lies where he is drawn to land")
	assert_eq(_path.off_of(ACTOR), Vector2.ZERO)


func test_the_card_is_on_its_own_place_while_the_game_poses_it() -> void:
	var own: Vector2 = _rig.head_card.global_position
	assert_eq(_frame(KNEES), FallMiddles.shipped().of(_rig.head_card))
	assert_eq(_frame(CHEST_DOWN), FallMiddles.shipped().of(_rig.head_card))
	assert_ne(_rig.head_card.global_position, own)
	_path.lift()
	assert_almost_eq(_rig.head_card.global_position, own, Vector2(0.001, 0.001))


func test_a_blow_that_throws_him_is_not_held_back() -> void:
	var from: Vector2 = _frame(KNEES)
	_path.lift()
	_put(Vector2(109.0, 100.0))
	_path.follow(1)
	assert_almost_eq(
		FallMiddles.shipped().of(_rig.head_card), from + Vector2(9.0, 0.0), Vector2(0.01, 0.01)
	)


func test_a_body_left_lying_stays_where_it_was_seen() -> void:
	var seen: Vector2 = _frame(CHEST_DOWN)
	_path.lift()
	var left: Sprite2D = Sprite2D.new()
	left.texture = _rig.head_card.texture
	left.hframes = RigHeadCard.FRAMES
	left.vframes = StreetFallBetween.FRAMES
	left.frame = CHEST_DOWN
	left.scale = _rig.head_card.scale
	left.position = Vector2(123.0, 100.0)  # the slide added a second time
	_rigs.rest.add_child(left)
	add_child_autofree(_rigs.rest)
	_rigs.rest._kept[ACTOR] = [left]
	_rigs._by_actor.clear()
	_path.follow(1)
	assert_almost_eq(FallMiddles.shipped().of(left), seen, Vector2(0.01, 0.01))


func test_every_drawn_fall_is_in_the_table() -> void:
	for grid: String in StreetFallBetween.GRIDS.values():
		assert_true(FallMiddles.shipped()._cells.has(grid.get_basename()), grid)


func test_off_adds_nothing() -> void:
	var before: int = _rigs.get_child_count()
	BodyPath.attach(_rigs)
	assert_eq(_rigs.get_child_count(), before)
