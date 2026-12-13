extends GutTest
## Which sheet cell the general is drawn in (KrumpGeneral.row, n37 art): the fence poses follow
## the fight, the walk sheet his feet.

var _fight: BossFight
var _fence: KrumpFence


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"krump")
	_fight = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), Vector2.ZERO)
	_fight.brain = BossBrain.new(_fight, RngRegistry.new(3).stream(&"t"))
	_fight.start(spec.phases.size() - 1)
	_fence = (_fight.moves as KrumpMoves).fence


func _row(id: StringName, state: BossFight.State, t: int) -> int:
	_fight.attack = _fight.spec.attacks[id]
	_fight.state = state
	_fight.t = t
	return KrumpGeneral.row(_fight, _fence, 3.0, false)


func test_the_sheets_are_five_facings_by_four_rows() -> void:
	var walk: Texture2D = load(KrumpGeneral.WALK) as Texture2D
	var fence: Texture2D = load(KrumpGeneral.FENCE) as Texture2D
	assert_eq(walk.get_size(), Vector2(770, 768))
	assert_eq(fence.get_size(), Vector2(1540, 768), "cells twice as wide: the lunge is not shrunk")


func test_he_walks_when_his_feet_step_and_stands_en_garde_near_rivet() -> void:
	_fight.attack = null
	_fight.state = BossFight.State.IDLE
	assert_eq(
		KrumpGeneral.row(_fight, _fence, 3.0, true), KrumpGeneral.NO_ROW, "stepping: the walk sheet"
	)
	assert_eq(KrumpGeneral.row(_fight, _fence, 3.0, false), KrumpGeneral.Row.GUARD)
	assert_eq(KrumpGeneral.row(_fight, _fence, 9.0, false), KrumpGeneral.NO_ROW, "far off: at ease")


func test_a_cut_is_told_with_the_sabre_raised_and_thrown_as_the_cut() -> void:
	assert_eq(_row(&"sabre_cut", BossFight.State.WINDUP, 5), KrumpGeneral.Row.WIND_CUT)
	assert_eq(_row(&"sabre_lunge", BossFight.State.WINDUP, 5), KrumpGeneral.Row.WIND_LUNGE)
	assert_eq(_row(&"sidearm", BossFight.State.WINDUP, 5), KrumpGeneral.Row.AIM)
	assert_eq(_row(&"sabre_cut", BossFight.State.ACTIVE, 1), KrumpGeneral.Row.CUT)
	assert_eq(
		_row(&"sabre_cut", BossFight.State.RECOVER, 3), KrumpGeneral.Row.CUT, "the follow-through"
	)
	assert_eq(_row(&"sabre_cut", BossFight.State.RECOVER, 15), KrumpGeneral.Row.GUARD)


func test_the_lunge_is_the_lunge_and_he_holds_it() -> void:
	assert_eq(_row(&"sabre_lunge", BossFight.State.ACTIVE, 2), KrumpGeneral.Row.LUNGE)
	assert_eq(
		_row(&"sabre_lunge", BossFight.State.RECOVER, 14),
		KrumpGeneral.Row.LUNGE,
		"extended: the punish window"
	)
	assert_eq(_row(&"sabre_lunge", BossFight.State.RECOVER, 15), KrumpGeneral.Row.GUARD)


func test_the_pistol_is_fired_from_the_guard_and_the_parry_wins() -> void:
	assert_eq(_row(&"sidearm", BossFight.State.ACTIVE, 1), KrumpGeneral.Row.GUARD)
	_fight.body.facing = Vector2.RIGHT
	_fight.brain.feed(_fight, _fight.body.pos + Vector2(2.0, 0))
	assert_true(_fence.parry(_fight, _fight.brain.seen))
	assert_eq(_row(&"sabre_cut", BossFight.State.ACTIVE, 1), KrumpGeneral.Row.PARRY)


## n39 bossart (--boss-poses): the backhand cut has its own wind-up and swing, a broken stance
## reels (the acts sheet); off, the n38 rows.
func test_poses_on_the_backhand_cut_winds_over_the_other_shoulder() -> void:
	BossPoseFlag.forced = 1
	assert_eq(_row(&"sabre_back", BossFight.State.WINDUP, 3), KrumpGeneral.Row.WIND_BACK)
	assert_eq(_row(&"sabre_back", BossFight.State.ACTIVE, 1), KrumpGeneral.Row.CUT_BACK)
	var held: int = KrumpGeneral.HOLD_TICKS
	assert_eq(_row(&"sabre_back", BossFight.State.RECOVER, held), KrumpGeneral.Row.CUT_BACK)
	assert_eq(_row(&"sabre_cut", BossFight.State.WINDUP, 3), KrumpGeneral.Row.WIND_CUT)
	assert_eq(_row(&"sabre_cut", BossFight.State.DOWN, 3), KrumpGeneral.Row.REEL)
	BossPoseFlag.forced = 0
	assert_eq(_row(&"sabre_back", BossFight.State.WINDUP, 3), KrumpGeneral.Row.WIND_CUT)
	assert_ne(_row(&"sabre_cut", BossFight.State.DOWN, 3), KrumpGeneral.Row.REEL)
	BossPoseFlag.forced = -1


func test_the_acts_sheet_is_five_facings_by_three_rows() -> void:
	var acts: Texture2D = load(KrumpGeneral.ACTS) as Texture2D
	assert_not_null(acts, KrumpGeneral.ACTS)
	assert_eq(acts.get_width() / KrumpGeneral.COLS, 420, "wider cells: the wide cut stays centred")
	assert_eq(acts.get_height() / 3, 192)
	assert_eq(KrumpGeneral.FIRST_REEL - KrumpGeneral.FIRST_ACT, 3)


## n39 round 2: what the duel does to him has cells of its own (the reels sheet).
func test_struck_kneeling_and_covering_up_have_their_own_rows() -> void:
	BossPoseFlag.forced = 1
	var reels: Texture2D = load(KrumpGeneral.REELS) as Texture2D
	assert_not_null(reels, KrumpGeneral.REELS)
	assert_eq(reels.get_width() / KrumpGeneral.COLS, 420, "the acts sheet's cells")
	assert_eq(reels.get_height() / 3, 192)
	assert_eq(KrumpGeneral.Row.size() - KrumpGeneral.FIRST_REEL, 3)
	var knock: int = KrumpGeneral.KNOCK_TICKS
	assert_eq(_row(&"sabre_cut", BossFight.State.DOWN, knock - 1), KrumpGeneral.Row.REEL)
	assert_eq(_row(&"sabre_cut", BossFight.State.DOWN, knock), KrumpGeneral.Row.KNEEL, "then down")
	_fight.body.hurt_tick = _fight.now()
	assert_eq(
		_row(&"sabre_cut", BossFight.State.DOWN, knock), KrumpGeneral.Row.STRUCK, "the counter"
	)
	BossPoseFlag.forced = 0
	assert_lt(_row(&"sabre_cut", BossFight.State.DOWN, knock), KrumpGeneral.FIRST_ACT, "off: n38")
	BossPoseFlag.forced = -1


## Round 4: a perfect answer that still holds him open keeps him reeling as long as the duel's
## reel lasts, the counter's fold wins over it, and his next tell is never hidden under it.
func test_an_opened_general_reels_until_the_duel_lets_him_go() -> void:
	BossPoseFlag.forced = 1
	var cfg: BossDefenceTable.Row = BossDefenceTable.shipped().rows.get(_fight.spec.id)
	_fight.brain.defence = BossDefence.new(cfg, _fight.body.id)
	_fight.brain.defence.riposte = true
	_fight.brain.defence.earned = _fight.now() - 3 * BossHurt.PARRY_TICKS
	@warning_ignore("return_value_discarded")
	_row(&"sabre_cut", BossFight.State.RECOVER, 40)
	var guard: int = KrumpGeneral.Row.GUARD
	assert_eq(KrumpGeneral.hurt_row(_fight, null, guard), KrumpGeneral.Row.REEL, "past 0.6 s")
	var struck: int = KrumpGeneral.Row.STRUCK
	assert_eq(KrumpGeneral.hurt_row(_fight, null, struck), struck, "the counter wins")
	_fight.state = BossFight.State.WINDUP
	assert_eq(KrumpGeneral.hurt_row(_fight, null, guard), guard, "his tell stands")
	_fight.state = BossFight.State.RECOVER
	_fight.brain.defence.riposte = false
	assert_eq(KrumpGeneral.hurt_row(_fight, null, guard), guard, "let go: his own pose")
	assert_true(KrumpGeneral.RIM_ROWS.has(KrumpGeneral.Row.REEL), "the reel is rimmed in ink")
	BossPoseFlag.forced = -1
