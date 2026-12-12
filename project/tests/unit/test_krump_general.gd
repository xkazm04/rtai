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
