extends GutTest
## The suit's drawn pose is its tell (KrumpSuitSheet, n38 gap 1): each blow has its own body.

var _fight: BossFight


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"krump")
	_fight = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), Vector2.ZERO)
	_fight.start(1)


func _in(id: StringName, state: BossFight.State, t: int = 1) -> Vector2i:
	_fight.begin(_fight.spec.attacks[id], Vector2(3, 0))
	_fight.state = state
	_fight.t = t
	return KrumpSuitSheet.cell(_fight, 2)


func test_the_sheets_load_with_their_layout() -> void:
	for path: String in [KrumpSuitSheet.WALK, KrumpSuitSheet.MOVES, KrumpSuitSheet.HURT]:
		var tex: Texture2D = load(path) as Texture2D
		assert_not_null(tex, path)
	var moves: Texture2D = load(KrumpSuitSheet.MOVES) as Texture2D
	assert_eq(moves.get_width() / 5, 576, "attack cells are twice as wide as a walk cell")
	assert_eq((load(KrumpSuitSheet.WALK) as Texture2D).get_height() / 4, 288)


func test_walking_between_blows() -> void:
	assert_eq(KrumpSuitSheet.cell(_fight, 3), Vector2i(KrumpSuitSheet.Sheet.WALK, 3))


func test_each_tell_has_its_own_body() -> void:
	var moves: int = KrumpSuitSheet.Sheet.MOVES
	var hurt: int = KrumpSuitSheet.Sheet.HURT
	var w: BossFight.State = BossFight.State.WINDUP
	assert_eq(_in(&"stomp", w), Vector2i(moves, KrumpSuitSheet.Move.STOMP), "the raised foot")
	assert_eq(_in(&"fist_jab", w), Vector2i(hurt, KrumpSuitSheet.Hurt.COIL), "the cocked fist")
	assert_eq(_in(&"megaphone", w), Vector2i(moves, KrumpSuitSheet.Move.BELLOW))
	var shout: Vector2i = Vector2i(moves, KrumpSuitSheet.Move.BELLOW)
	assert_eq(_in(&"airstrike", w), shout, "he shouts the strike in")
	var arm: Vector2i = Vector2i(moves, KrumpSuitSheet.Move.SWEEP)
	assert_eq(_in(&"backhand", w), arm, "the arm flung wide: not the jab's fist")
	var brace: Vector2i = Vector2i(hurt, KrumpSuitSheet.Hurt.COIL)
	assert_eq(_in(&"shield_charge", w), brace, "braced, weight back, before the jets")


func test_the_blow_and_its_opening() -> void:
	var moves: int = KrumpSuitSheet.Sheet.MOVES
	var a: BossFight.State = BossFight.State.ACTIVE
	assert_eq(_in(&"fist_cross", a), Vector2i(moves, KrumpSuitSheet.Move.PUNCH))
	assert_eq(_in(&"backhand", a), Vector2i(moves, KrumpSuitSheet.Move.SWEEP))
	var r: BossFight.State = BossFight.State.RECOVER
	assert_eq(_in(&"fist_jab", r, 4), Vector2i(moves, KrumpSuitSheet.Move.PUNCH), "arm still out")
	assert_eq(_in(&"fist_jab", r, 30), Vector2i(KrumpSuitSheet.Sheet.WALK, 2), "home again")


func test_a_broken_stance_staggers() -> void:
	_fight.state = BossFight.State.DOWN
	var stagger: Vector2i = Vector2i(KrumpSuitSheet.Sheet.HURT, KrumpSuitSheet.Hurt.STAGGER)
	assert_eq(KrumpSuitSheet.cell(_fight, 0), stagger)
