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


## n39 bossart (--boss-poses): the charge, the cross and a spent blow have cells of their own.
func test_poses_on_the_charge_braces_and_the_cross_hammers() -> void:
	BossPoseFlag.forced = 1
	var tells: int = KrumpSuitSheet.Sheet.TELLS
	var w: BossFight.State = BossFight.State.WINDUP
	assert_eq(_in(&"shield_charge", w), Vector2i(tells, KrumpSuitSheet.Tell.BRACE))
	assert_eq(_in(&"fist_cross", w), Vector2i(tells, KrumpSuitSheet.Tell.HAMMER))
	var coil: Vector2i = Vector2i(KrumpSuitSheet.Sheet.HURT, KrumpSuitSheet.Hurt.COIL)
	assert_eq(_in(&"fist_jab", w), coil, "the jab keeps the cocked fist")
	var r: BossFight.State = BossFight.State.RECOVER
	var punch: Vector2i = Vector2i(KrumpSuitSheet.Sheet.MOVES, KrumpSuitSheet.Move.PUNCH)
	assert_eq(_in(&"fist_jab", r, KrumpSuitSheet.HOLD_TICKS), punch, "the arm still out")
	var spent: Vector2i = Vector2i(tells, KrumpSuitSheet.Tell.SPENT)
	assert_eq(_in(&"fist_jab", r, KrumpSuitSheet.HOLD_TICKS + 1), spent, "then stuck: the opening")
	assert_eq(_in(&"shield_charge", r, KrumpSuitSheet.HOLD_TICKS + 1), spent)
	assert_eq(_in(&"stomp", r, KrumpSuitSheet.HOLD_TICKS + 1).x, KrumpSuitSheet.Sheet.WALK)
	BossPoseFlag.forced = -1


func test_poses_on_the_stomp_and_the_charge_strike_and_the_airstrike_points() -> void:
	BossPoseFlag.forced = 1
	var acts: int = KrumpSuitSheet.Sheet.ACTS
	var a: BossFight.State = BossFight.State.ACTIVE
	assert_eq(_in(&"stomp", a), Vector2i(acts, KrumpSuitSheet.Act.STOMP_DOWN), "the foot is down")
	assert_eq(_in(&"shield_charge", a), Vector2i(acts, KrumpSuitSheet.Act.CHARGE))
	var point: Vector2i = Vector2i(acts, KrumpSuitSheet.Act.POINT)
	assert_eq(_in(&"airstrike", BossFight.State.WINDUP), point, "not the megaphone's bellow")
	var bellow: Vector2i = Vector2i(KrumpSuitSheet.Sheet.MOVES, KrumpSuitSheet.Move.BELLOW)
	assert_eq(_in(&"megaphone", BossFight.State.WINDUP), bellow)
	var tex: Texture2D = load(KrumpSuitSheet.ACTS) as Texture2D
	assert_not_null(tex, KrumpSuitSheet.ACTS)
	assert_eq(tex.get_width() / 5, 576)
	assert_eq(tex.get_height() / 3, 288)
	BossPoseFlag.forced = -1


func test_poses_off_the_n38_cells_stand() -> void:
	BossPoseFlag.forced = 0
	var coil: Vector2i = Vector2i(KrumpSuitSheet.Sheet.HURT, KrumpSuitSheet.Hurt.COIL)
	assert_eq(_in(&"shield_charge", BossFight.State.WINDUP), coil)
	assert_eq(_in(&"fist_cross", BossFight.State.WINDUP), coil)
	var after: Vector2i = _in(&"fist_jab", BossFight.State.RECOVER, KrumpSuitSheet.HOLD_TICKS + 1)
	assert_eq(after.x, KrumpSuitSheet.Sheet.WALK)
	assert_eq(_in(&"stomp", BossFight.State.ACTIVE).x, KrumpSuitSheet.Sheet.WALK)
	var bellow: Vector2i = Vector2i(KrumpSuitSheet.Sheet.MOVES, KrumpSuitSheet.Move.BELLOW)
	assert_eq(_in(&"airstrike", BossFight.State.WINDUP), bellow)
	BossPoseFlag.forced = -1


func test_a_parried_suit_staggers_and_the_tells_sheet_is_three_rows() -> void:
	var stagger: Vector2i = Vector2i(KrumpSuitSheet.Sheet.HURT, KrumpSuitSheet.Hurt.STAGGER)
	assert_eq(KrumpSuitSheet.cell(_fight, 2, true), stagger)
	var tex: Texture2D = load(KrumpSuitSheet.TELLS) as Texture2D
	assert_not_null(tex, KrumpSuitSheet.TELLS)
	assert_eq(tex.get_width() / 5, 576)
	assert_eq(tex.get_height() / 3, 288)


func test_rivets_defence_has_its_own_cells_on_the_reels_sheet() -> void:
	BossPoseFlag.forced = 1
	var reels: Texture2D = load(KrumpSuitSheet.REELS) as Texture2D
	assert_not_null(reels, KrumpSuitSheet.REELS)
	assert_eq(reels.get_width() / 5, 576, "wide cells, as the tells")
	assert_eq(reels.get_height() / 3, 288)
	var sheet: int = KrumpSuitSheet.Sheet.REELS
	_fight.brain = BossBrain.new(_fight, RngRegistry.new(5).stream(&"brain"))
	var cfg: BossDefenceTable.Row = BossDefenceTable.shipped().rows.get(_fight.spec.id)
	_fight.brain.defence = BossDefence.new(cfg, _fight.body.id)
	var d: BossDefence = _fight.brain.defence
	d.earned = _fight.now()
	var thrown: Vector2i = _in(&"fist_jab", BossFight.State.RECOVER)
	assert_eq(
		thrown, Vector2i(sheet, KrumpSuitSheet.Reel.RECOIL), "a perfect parry throws him back"
	)
	d.earned = _fight.now() - 3
	_fight.body.hurt_tick = _fight.now()
	var struck: Vector2i = KrumpSuitSheet.cell(_fight, 2)
	assert_eq(struck, Vector2i(sheet, KrumpSuitSheet.Reel.STRUCK), "the counter-strike folds him")
	BossPoseFlag.forced = 0
	assert_ne(KrumpSuitSheet.cell(_fight, 2).x, sheet, "flag off: the n38 cells")
	BossPoseFlag.forced = -1


func test_he_covers_up_when_a_hit_glances_off_his_brace_between_blows() -> void:
	BossPoseFlag.forced = 1
	_fight.brain = BossBrain.new(_fight, RngRegistry.new(5).stream(&"brain"))
	var cfg: BossDefenceTable.Row = BossDefenceTable.shipped().rows.get(_fight.spec.id)
	_fight.brain.defence = BossDefence.new(cfg, _fight.body.id)
	var d: BossDefence = _fight.brain.defence
	var guard: Vector2i = Vector2i(KrumpSuitSheet.Sheet.REELS, KrumpSuitSheet.Reel.GUARD)
	assert_ne(KrumpSuitSheet.cell(_fight, 2), guard, "not braced: he walks")
	d.braced = true
	d.glanced = _fight.now()
	assert_eq(KrumpSuitSheet.cell(_fight, 2), guard, "the hit glanced off: covered up")
	assert_ne(_in(&"stomp", BossFight.State.WINDUP), guard, "a tell is never hidden by the guard")
	_fight.state = BossFight.State.IDLE
	d.glanced = _fight.now() - KrumpSuitSheet.GUARD_TICKS
	assert_ne(KrumpSuitSheet.cell(_fight, 2), guard, "and he opens up again")
	BossPoseFlag.forced = -1
